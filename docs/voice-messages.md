# Voice Messages - Progress and Remaining Work

Last updated: 2026-12-05.

Goal: WhatsApp-style voice messages. Hold the mic button to record, slide left to cancel, slide up to lock, release to send. The other user sees a playable voice bubble.

Status: **Phase 3 of 8, partly done.** The app can record audio to a file, but nothing in the UI uses it yet. Long-pressing the mic button does nothing.

## How this feature is being built

The feature is a learning exercise. The developer writes the code, and Claude acts as guide and reviewer: it explains each step and what to watch for, then reviews ("check X") and points out mistakes. Claude writes code only when asked. Claude's memory of this work does not carry over to a new machine, so this file is the record.

## Done

### Phase 1 - Platform setup (committed)

- Packages in `pubspec.yaml`: `record`, `path_provider`, `just_audio`, `permission_handler`.
- Android: `RECORD_AUDIO` permission in `AndroidManifest.xml`.
- iOS: `NSMicrophoneUsageDescription` in `Info.plist`.
- iOS: `ios/Podfile` `post_install` adds `PERMISSION_MICROPHONE=1` to `GCC_PREPROCESSOR_DEFINITIONS`. `permission_handler` compiles each permission only when its macro is set, because Apple rejects binaries that reference permission APIs without a usage string. Without this macro, the microphone permission always reports denied on iOS. Run `pod install` after changing the Podfile.
- `lib/core/helpers/permission_helper.dart`: maps `PermissionStatus` to `AppPermissionStatus` (`granted`, `denied`, `blocked`, `restricted`) with an exhaustive switch. Always uses the result of `request()`, not `.status`.
- `lib/core/utils/enums/` holds one enum per file (`app_permission_status_enum.dart`, `message_status_enum.dart`).
- `lib/features/chat/presentation/widgets/record_voice_button.dart`: the round mic button. It takes only `onLongPress` for now.
- `analysis_options.yaml` pins `formatter: page_width: 80`.

### Phase 2 - Recording service (committed)

- `lib/core/services/audio_recorder_service.dart` wraps `record`'s `AudioRecorder`:
  - `start()` returns `Either<Failure, void>`. It refuses to start while already recording. It records AAC mono, 48 kbps, 44.1 kHz, to `<temp dir>/voice_<ms>.m4a`.
  - `stop()` returns `Either<Failure, String>` with the file path.
  - `cancel()` stops and deletes the file. It never throws.
  - `amplitudeStream(interval)` returns the input level in dBFS: about -160 for silence, up to 0 at the loudest.
  - `dispose()`.
- Registered in `lib/core/di/locator.dart` as a lazy singleton, disposed with the locator.
- New client-only error code `ApiErrorCode.recordingFailed`, with English and Spanish text (`errorRecordingFailed`).

**Device check (2026-12-04):**

| Platform | Result |
|---|---|
| Real Android device | Works. Recorded 3 seconds and heard it played back. The double-start guard also works. |
| iOS simulator | The file was the right length and format, but silent: `afinfo` showed 524 audio bytes. This is a simulator or Mac microphone setup issue, not a code bug. |
| Real iPhone | **Not tested yet.** Test before release. |

To check whether a recorded file contains sound on a Mac, run `afinfo <path>`. Real speech shows thousands of audio bytes. Silence shows hundreds, with packets of 4 bytes or less.

### Phase 3 - Recorder cubit (in progress, committed with this file)

Folder: `lib/features/chat/presentation/cubits/voice_recorder/`.

`voice_recorder_states.dart`, a sealed `VoiceRecorderState`:

| State | Fields | Meaning |
|---|---|---|
| `VoiceRecorderIdle` | none | Not recording. |
| `VoiceRecorderRecording` | `elapsed`, `isLocked`, `amplitude` (dBFS), `copyWith` | Recording. Emitted again on every timer tick and amplitude update. |
| `VoiceRecorderPermissionBlocked` | none | The mic is blocked. Asking again shows no dialog, so the UI should offer "Open Settings". |
| `VoiceRecorderFinished` | `path`, `duration` | A recording long enough to send. A one-time event: the cubit emits `Idle` right after it. |
| `VoiceRecorderFailure` | `failure` | `start()` or `stop()` failed. Also a one-time event, followed by `Idle`. |

`voice_recorder_cubit.dart`:

- `start()`: requests permission. `denied` and `restricted` do nothing, and `blocked` emits `PermissionBlocked`. On success it emits `Recording`, starts a 1-second `Timer.periodic` for `elapsed`, and listens to the amplitude stream every 100 ms. It checks `isClosed` after every await, and cancels the recorder if the cubit closed while `_service.start()` ran.
- `lock()`: sets `isLocked`.
- `cancel()`: stops the timer and subscription, deletes the recording, emits `Idle`.
- `finish()`: takes the real duration from `_startedAt` (not `elapsed`, which lags by up to a second). Under 1 second, it discards the recording. Otherwise it stops and emits `Finished`, then `Idle`.
- `close()`: stops the timer and subscription, and cancels the recorder if a recording is in progress, so the mic never stays on.
- `_startedAt` doubles as the "recording in progress" marker. `finish()` and `cancel()` clear it before their first await, so a double tap on send is ignored.

## Remaining work

### Phase 3 - Finish the cubit

1. **Fix the release-during-permission-dialog bug.** On the first press, the permission dialog appears and the user lifts their finger to answer it. `finish()` is called, sees no recording, and returns. Then `start()` continues and records with nobody holding the button. Two quick presses can also both pass the `state is VoiceRecorderRecording` guard while the dialog is up. Fix:
   - Add `bool _isStarting`. `start()` returns early if it is already set, sets it, and clears it in a `try/finally`.
   - Add `bool _abortStart`. `finish()` and `cancel()` set it, and return, when called while `_isStarting` is set.
   - After `_service.start()` succeeds, if `_abortStart` is set: cancel the service, reset the flag, and return without emitting `Recording`.
   - Result: the first press only asks for permission, which is how WhatsApp behaves.
2. **Register the cubit in `locator.dart`** with `registerFactory`, a new one per chat screen. Provide it with `BlocProvider` in the chat detail screen.
3. **Unit tests** in `test/features/chat/presentation/cubits/`. `PermissionHelper` is all static, so a test cannot fake the permission result. Decide between:
   - (recommended) turning it into an injectable `PermissionService` class, registered in the locator and passed to the cubit, or
   - injecting a `Future<AppPermissionStatus> Function()` into the cubit.
   Test these: blocked, denied, start failure, finish under 1 second, finish success (`Finished` then `Idle`), cancel, lock, double finish, close while recording, and release during the permission dialog. Inject a fake `AudioRecorderService`.

### Phase 4 - Gesture on the mic button

- Wrap the button in a `Listener` (never `GestureDetector`, which is a project rule) for `onPointerMove` and `onPointerUp` around the existing long press.
- Give the button `onStart`, `onDrag(Offset)`, `onRelease` and `onCancel` callbacks instead of `onLongPress`.
- Slide left past about -100 px (dx) calls `cancel()`. Slide up past about -80 px (dy) calls `lock()`. Releasing while unlocked calls `finish()`. Releasing while locked does nothing.
- Add haptic feedback on start, lock and cancel.
- **Keep the same button widget mounted while recording.** If the composer swaps it for another widget, the pointer is lost mid-gesture.

### Phase 5 - Recording UI in the composer

- While `Recording`, replace the text field area with: a red dot, the timer (`elapsed` as m:ss), "< Slide to cancel" (it fades as the finger moves left), and a lock hint above the button.
- Locked mode: show a delete button (`cancel()`) and a send button (`finish()`).
- A waveform or level indicator from `amplitude`. Map dBFS (-160 to 0) to 0-1, for example by clamping at about -60.
- `PermissionBlocked`: a snackbar or dialog with an "Open Settings" action (`PermissionHelper.openAppSettingsPage()`).
- `Failure`: show `failureMessage(...)` from `api_error_l10n_extensions.dart`.
- New strings in `app_en.arb` and `app_es.arb`, then run `flutter gen-l10n`.
- Accessibility: screen reader users cannot hold and slide easily. Add a tap-to-start, tap-to-send fallback, and semantics labels.
- Consider restoring the `AnimatedSwitcher` between the send and mic buttons in `chat_view_bottom_nav.dart` (it was removed).

### Phase 6 - Backend (`VChat-backend`)

- `src/models/Chat.ts`: `MessageSchema` already allows type `'audio'`, but has no media fields. Add `mediaUrl` and `duration` (ms).
- Add an upload route, for example `POST /uploads`. `multer` is installed but unused. Pick a storage option: Firebase Storage (the app already uses Firebase) or local disk. Local disk does not survive redeploys on most hosts.
- Accept type, `mediaUrl` and `duration` in the message send and socket payloads. Send a push notification with "Voice message" as the body.
- Add new error codes to the backend error list and to `ApiErrorCode` in the app.

### Phase 7 - App data layer and sending

- Message model and entity: `MessageType` (text or audio), `mediaUrl`, `durationMs`, plus an entity-only `localPath` for a message that is still uploading.
- Upload with Dio `FormData` in the remote data source.
- `ChatDetailCubit.sendVoiceMessage(path, duration)`: show an optimistic pending bubble at once, upload, then send. On failure, keep the bubble with retry, the same as text messages.
- Wire it in the composer: a `BlocListener<VoiceRecorderCubit>` on `Finished` calls `sendVoiceMessage`.
- Delete the temp file after a successful upload.
- Hive cache: add the new fields to the cached message model.

### Phase 8 - Playback and polish

- One shared `just_audio` player service, so only one voice message plays at a time.
- Voice bubble: play/pause, progress or waveform, and duration.
- Chat list preview: "Voice message" with a mic icon instead of empty text.
- Edge cases: cancel recording when the app goes to the background or the user leaves the chat; handle interruptions such as phone calls; on iOS, set the audio session so playback after recording uses the loudspeaker, not the earpiece.

## Open decisions

- Delete `requestCameraPermission`, `requestLocationPermission` and `requestGalleryPermission` from `PermissionHelper`. On iOS they always fail: there is no Podfile macro and no plist string for them. Add them back when a feature needs them.
- Static `PermissionHelper` vs an injectable `PermissionService` (see Phase 3, step 3).
- Restore the `AnimatedSwitcher` in the composer.
- The VS Code user setting `"dart.lineLength": 150` conflicts with the repo's 80. Remove it on the new machine so saving a file doesn't reformat it.

## Known nits

- `AudioRecorderService.stop()`: the message for a null path could say "stop() called while not recording.", and the local `path` in `_newFilePath()` should be called `dir`.
