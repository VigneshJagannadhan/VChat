# Known Bugs

Found on 2026-11-16 while investigating "home screen loads indefinitely / new chat list shows my own account".

| # | Title | Area | Severity | Status |
|---|-------|------|----------|--------|
| 1 | Previous account's session is used after logout and re-login | App - Auth | High | In PR #5 |
| 2 | Empty chat list looks like an endless loader | App - UI | Medium | In PR #5 |
| 3 | FCM token is never registered on login or register | App - Auth / Push | High | Open |
| 4 | Previous user's screen state survives logout | App - State | Medium | Fixed in `bug/session-leaks-after-logout` |
| 5 | Splash chat preload overwrites itself | App - Chat | Medium | Open |
| 6 | Chat list request can hang forever on the server | Backend - Chat | High | Open |
| 7 | Expired or invalid session does not log the user out | App - Auth | High | Fixed in `feat/logout-on-session-expiry` |
| 8 | FCM token save and remove always report success | App - Push | Medium | Open |
| 9 | Malformed success response escapes error handling | App - Data | Medium | Open |
| 10 | Passwords are written to device logs in release builds | App - Security | High | Fixed in `bug/release-logs-leak-credentials` |
| 11 | Template widget test always fails | App - Tests | Low | Fixed in `chore/project-cleanup` |
| 12 | Socket stays connected after logout on a cold start | App - Realtime | High | Fixed in `bug/session-leaks-after-logout` |
| 13 | Device keeps receiving pushes after the session expires | Backend - Push | Medium | Open |
| 14 | Failed screen's error briefly shows before session-expiry logout | App - UI | Low | Open |
| 15 | Access token is saved as the refresh token | App - Auth | Low | Open |
| 16 | A sync that finishes after logout writes the previous user's data to the cache | App - Data | Medium | Open |
| 17 | Socket identifies the user by id only, with no token | Backend - Realtime | High | Open |
| 18 | Logged-out users skip the version check | App - Update | Medium | Open |
| 19 | Passwords are trimmed before they are sent | App - Auth | Medium | Open |
| 20 | Form validation messages are not localized | App - l10n | Low | Open |
| 21 | Leftover `print` on the register screen | App - Code quality | Low | Fixed in `chore/remove-debug-print` |
| 22 | Starting a chat does not validate the other user | Backend - Chat | Medium | Open |
| 23 | "User already exists" does not say which field clashed | Backend - Auth | Low | Open |
| 24 | A chat the user can no longer access stays in the chat list | App - Chat | Low | Open |
| 25 | Profile background sync clears the inline name error | App - Profile | Low | Open |
| 26 | `pubspec.yaml` lists a missing `assets/images/` folder | App - Build | Low | Fixed in `chore/assets-and-gitignore` |

Items 7-11 found on 2026-11-28 while adding backend error code handling (`feat/api-error-codes`).

Items 12-15 found on 2026-11-28 while adding session expiry logout (`feat/logout-on-session-expiry`).

Items 16-17 found on 2026-11-29 while fixing #4 and #12 (`bug/session-leaks-after-logout`).

Items 18-25 found on 2026-11-29 while moving form errors inline (`feat/inline-api-errors`).

Item 26 found on 2026-11-30 while renaming the package (`chore/project-cleanup`).

---

## 1. Previous account's session is used after logout and re-login

**Type:** Bug | **Severity:** High | **Status:** In PR #5

**Description**
After logging out and logging in (or registering) as a different account in the same app session, every API request is still made as the previous account. The backend returns the old account's data.

**Symptoms**
- The "Start new chat" user list shows the current user's own account.
- The chat list shows the previous account's chats.

**Steps to Reproduce**
1. Register or log in as account A.
2. Log out from the profile screen. Do not restart the app.
3. Register or log in as account B.
4. Tap **+** on the home screen. Account B appears in the user list.

**Root Cause**
`SecureTokenProvider` (`lib/shared/others/providers/token_provider.dart`) keeps the access token in memory. `updateToken()` and `clear()` existed but were never called. Logout wiped secure storage but not the in-memory copy, so `TokenInterceptor` kept sending account A's token.

**Fix Applied**
- Added `updateToken` and `clear` to the `TokenProvider` interface.
- `AuthCubit._saveToken` now calls `tokenProvider.updateToken(...)` after saving the access token.
- `AuthCubit.logout` now calls `tokenProvider.clear()`.
- `TokenProvider` is injected into `AuthCubit` (`lib/core/di/cubits.dart`).

**Acceptance Criteria**
- After logging out of A and logging in as B (no restart), the user list excludes B and the chat list shows only B's chats.

---

## 2. Empty chat list looks like an endless loader

**Type:** Bug | **Severity:** Medium | **Status:** In PR #5

**Description**
When a user has no chats, the home screen looks like it is loading forever.

**Steps to Reproduce**
1. Log in with an account that has no chats.
2. Home shows a loading animation with "No Chats" under it.

**Root Cause**
`EmptyListWidget` (`lib/shared/presentation/widgets/custom_empty_list_widget.dart`) used `AppConstants.lottieLoading`, the same animation as `CustomLoaderWidget`.

**Fix Applied**
Replaced the animation with a static chat icon. This also affects the empty chat detail screen, which uses the same widget.

**Acceptance Criteria**
- The empty state shows no loading animation. The loader is only shown while data is actually loading.

---

## 3. FCM token is never registered on login or register

**Type:** Bug | **Severity:** High | **Status:** Open

**Description**
Push notifications are not tied to the logged-in user after login or register.

**Root Cause**
In `AuthCubit._saveToken` (`lib/features/auth/presentation/cubits/auth/auth_cubit.dart`), `saveToken(token: fcmToken)` runs **before** `storageService.saveAccessToken(...)`. The FCM request goes out without an auth header and fails with 401. That failure also emits `AuthFailure` during a successful login.

Before fix #1, after a re-login this request went out with the previous account's token, so the device was registered under the wrong user.

**Steps to Reproduce**
1. Log in or register.
2. Check the network logs: `user/fcm-token` returns 401.
3. Send a message to this user from another account. No push notification arrives.

**Suggested Fix**
Save the access token and call `tokenProvider.updateToken(...)` first, then register the FCM token.

**Acceptance Criteria**
- `user/fcm-token` returns 200 on login and on register.
- No `AuthFailure` is emitted during a successful login.

---

## 4. Previous user's screen state survives logout

**Type:** Bug | **Severity:** Medium | **Status:** Fixed in `bug/session-leaks-after-logout`

**Description**
`ChatCubit`, `UserListCubit` and `ChatDetailCubit` are provided at app level and are never reset on logout. Their `reset()` methods exist but nothing calls them. The next user can briefly see the previous user's chat list, user list or messages before new data loads.

**Root Cause**
`AuthCubit.logout` clears storage and Hive but not cubit state.

**Suggested Fix**
Call `reset()` on every user-scoped cubit during logout. Long term, move login and logout into a single session manager that owns token, socket, storage and cubit resets.

**Fix Applied**
User-scoped cubits (`ChatCubit`, `ChatDetailCubit`, `UserListCubit`, `UserCubit`) use the `SessionScoped` mixin. `SessionEndListener` resets them all on `LoggedOut`, before navigating to login. Each cubit drops results from requests started before the reset, so a late response can't bring the previous user's data back. The cache side of this is #16.

**Acceptance Criteria**
- After logout and login as another account, no data from the previous account is visible at any point.

---

## 5. Splash chat preload overwrites itself

**Type:** Bug | **Severity:** Medium | **Status:** Open

**Description**
On launch, the splash screen preloads every chat's messages at the same time into a single `ChatDetailCubit`. Each response overwrites the previous one, so the cubit ends up holding whichever chat answered last. It also delays reaching the home screen and sends one request per chat at startup.

This is an N+1 pattern: one chat list request, then one detail request per chat, all fired at once. The splash screen waits for all of them, so launch time grows with the number of chats. Since `feat/server-wakeup-notice` the server is woken before this burst, so the requests no longer time out on a cold start, but they still hold up the splash screen.

**Root Cause**
`SplashView.fetchAllChats` (`lib/shared/presentation/views/splash_view.dart`) runs `getChatDetail` for every chat inside `Future.wait`, and all calls share one cubit instance.

**Suggested Fix**
Preload messages through the repository (`syncChatDetail`) to fill the Hive cache, without going through `ChatDetailCubit`. Do it in the background after navigating to home, not before.

**Acceptance Criteria**
- Splash navigates without waiting for message preloads.
- Opening a chat never briefly shows another chat's messages.

---

## 6. Chat list request can hang forever on the server

**Type:** Bug | **Severity:** High | **Status:** Open | **Repo:** VChat-backend

**Description**
If anything fails while loading the chat list on the server, the request never gets a response. The app then waits for its 15 second timeout, and the retry interceptor tries 3 more times, so the user sees a loader for about a minute before an error.

**Root Cause**
In `fetchChats` (`src/controllers/chatController.ts`), `Chat.find(...).then(...)` is neither awaited nor followed by `.catch`. A rejection skips the surrounding `try/catch`, so no response is sent.

**Suggested Fix**
`await` the query chain inside the existing `try` so failures return a 400/500 response.

**Acceptance Criteria**
- A failing chat list query returns an error response immediately.

---

## 7. Expired or invalid session does not log the user out

**Type:** Bug | **Severity:** High | **Status:** Fixed in `feat/logout-on-session-expiry`

**Description**
When the backend rejects the session (`AUTH_TOKEN_EXPIRED`, `AUTH_TOKEN_INVALID`, `AUTH_TOKEN_MISSING`, `AUTH_USER_NOT_FOUND`), the app shows the error message but keeps the user on the current screen. Every following request fails the same way until the user logs out manually.

**Steps to Reproduce**
1. Log in.
2. Invalidate the token (wait for expiry, or delete the user on the backend).
3. Pull to refresh the chat list. An error shows, and the user stays logged in.

**Root Cause**
`TokenInterceptor` (`lib/core/interceptors/token_interceptor.dart`) only attaches the token. Nothing reacts to session errors.

**Suggested Fix**
One Dio interceptor that detects these codes, runs the existing logout path once, and sends the user to login with the back stack cleared.

**Fix Applied**
`SessionExpiryInterceptor` reports the session as ended once per token (login and register excluded). `AuthCubit` listens through `SessionEvents` and runs the existing `logout`, which now emits `LoggedOut`. One listener in `main.dart` navigates to login with the back stack cleared, for manual logout too. The login screen shows the reason once.

**Acceptance Criteria**
- Any request failing with one of these codes logs the user out once and shows the reason on the login screen.
- Login and register errors are not treated as session expiry.

---

## 8. FCM token save and remove always report success

**Type:** Bug | **Severity:** Medium | **Status:** Open

**Description**
`FcmDataSourceImpl.saveToken` and `removeToken` (`lib/shared/data/data_sources/fcm_data_source.dart`) ignore the `Either` returned by `apiService.post` / `apiService.delete` and always return `Right`. A failed registration is logged nowhere, so push problems are invisible.

**Root Cause**
`ApiService` returns failures as `Left` instead of throwing, so the surrounding `try/catch` never catches them.

**Suggested Fix**
Return `result.map((_) {})` instead of discarding the result.

**Acceptance Criteria**
- A failing `user/fcm-token` request produces a `Left` and the "FCM token registration failed" log.

---

## 9. Malformed success response escapes error handling

**Type:** Bug | **Severity:** Medium | **Status:** Open

**Description**
`AuthDataSourceImpl` (`lib/features/auth/data/data_sources/auth_data_source.dart`) and `UserRemoteDataSourcesImpl` (`lib/features/user/data/data_sources/user_data_source/user_remote_data_source.dart`) parse success bodies with `result.map(Model.fromJson)`. If the body doesn't match the model, `fromJson` throws outside the `Either`, and the cubit can stay stuck in its loading state.

**Suggested Fix**
Use `safeParse` like the chat remote data source does. It returns an `invalidResponse` failure.

**Acceptance Criteria**
- A success response with an unexpected shape shows the "couldn't read the server's response" error instead of an endless loader.

---

## 10. Passwords are written to device logs in release builds

**Type:** Bug | **Severity:** High | **Status:** Fixed in `bug/release-logs-leak-credentials`

**Description**
`ApiService` (`lib/core/services/api_service.dart`) adds `LogInterceptor(requestBody: true, responseBody: true)` unconditionally. In release builds, sign-in and register request bodies (including the password) and every response (including the JWT) are printed to the device log, which other tools on the device can read.

**Fix Applied**
`LogInterceptor` is only added when `kDebugMode` is true. `log()` calls from `dart:developer` were checked and left as is: they only reach an attached debugger, not the device log.

**Acceptance Criteria**
- A release build prints no request or response bodies.

---

## 11. Template widget test always fails

**Type:** Bug | **Severity:** Low | **Status:** Fixed in `chore/project-cleanup`

**Description**
`test/widget_test.dart` is the Flutter template "Counter increments smoke test". The app has no counter, so it fails on `master` and makes `flutter test` red.

**Suggested Fix**
Delete it, or replace it with a real app smoke test.

**Acceptance Criteria**
- `flutter test` passes on `master`.

---

## 12. Socket stays connected after logout on a cold start

**Type:** Bug | **Severity:** High | **Status:** Fixed in `bug/session-leaks-after-logout`

**Description**
If the app starts with a saved session, logging out (manually or because the session expired) leaves the socket connected as the previous user. It keeps receiving that user's realtime events.

**Steps to Reproduce**
1. Log in, then kill and reopen the app (the session is restored from storage).
2. Log out.
3. Send a message to the old account from another device. The socket logs show it arriving.

**Root Cause**
`AuthCubit.logout` disconnects the socket only through `lifecycleHelper?.dispose()`. `lifecycleHelper` is created in `_startSession`, which runs on login or register, not when `main()` restores a saved session and calls `SocketService.connect()`. On a cold start it is null, so nothing disconnects. The app also stops reconnecting on resume in that case, for the same reason.

**Suggested Fix**
Call `socketService.disconnect()` directly in `logout`, and start the lifecycle observer whenever a session exists (login or restored), not only on login.

**Fix Applied**
`AppLifecycleHelper` is started once in `main()` for the whole app (reconnecting is a no-op while logged out). Logout calls the new `SocketService.endSession()` first, which disconnects and forgets joined chat rooms. Previously the next user's connection rejoined the previous user's rooms.

**Acceptance Criteria**
- After logout, no socket connection remains, whether the session started from login or from a restored session.

---

## 13. Device keeps receiving pushes after the session expires

**Type:** Bug | **Severity:** Medium | **Status:** Open | **Repo:** VChat-backend (app change optional)

**Description**
When the backend ends a session (expired or invalid token), the app logs out without removing the device's FCM token on the server, because that request would be rejected with the same token. The device keeps receiving push notifications for the logged-out account until someone logs in on it again.

**Root Cause**
`DELETE user/fcm-token` needs a valid session, so it can't run once the session is rejected. The app skips it in that case (`AuthCubit.logout(reason: ...)`).

**Suggested Fix**
Backend: when a user registers an FCM token, remove that token from every other user, and stop sending to tokens of users whose sessions are rejected. Optional app side: stop showing notifications locally while logged out.

**Acceptance Criteria**
- After a session expires on a device, that device receives no push notifications for the old account.

---

## 14. Failed screen's error briefly shows before session-expiry logout

**Type:** Bug | **Severity:** Low | **Status:** Open

**Description**
When a request fails because the session expired, the screen that made it can briefly show its own error (snackbar or error view) before the app navigates to login. The login screen then clears it and shows the session message once.

**Root Cause**
`SessionExpiryInterceptor` passes the error on, so the calling cubit still emits its failure state while logout runs.

**Suggested Fix**
Have screens ignore failures whose code is in `SessionExpiryInterceptor.sessionEndingCodes`, for example inside `showGeneralSnackbar` and `AppErrorView`.

**Acceptance Criteria**
- On session expiry, the only message the user sees is the one on the login screen.

---

## 15. Access token is saved as the refresh token

**Type:** Bug | **Severity:** Low | **Status:** Open

**Description**
`AuthCubit._startSession` calls `storageService.saveRefreshToken(token: token)` with the access token. The backend has no refresh endpoint and nothing reads this value, so it is a second copy of the access token in storage.

**Suggested Fix**
Remove the call (and the refresh token storage) until the backend supports refresh.

**Acceptance Criteria**
- Only the access token is stored after login.

---

## 16. A sync that finishes after logout writes the previous user's data to the cache

**Type:** Bug | **Severity:** Medium | **Status:** Open

**Description**
If the user logs out while a chat list, chat detail, user list or profile sync is in flight, and the server still answers it successfully, the repository saves that response to Hive after logout already cleared it. The next account to log in on the device briefly sees the previous account's cached data until its own sync finishes.

**Root Cause**
`ChatRepositoryImpl` and `UserRepositoryImpl` save every successful sync to the local cache (`saveChatList`, `saveChatDetail`, `saveUserList`, `saveProfileDetail`) without checking that the session that started the request is still the current one. The cubits drop these late results since #4, but the repositories don't.

**Suggested Fix**
Capture the user id (or a session counter) before the request, and skip the cache write if it changed. Long term, scope repositories to the session (see #4 Fix 1).

**Acceptance Criteria**
- Logging out during a sync and logging in as another account never shows the previous account's chats, users or profile.

---

## 17. Socket identifies the user by id only, with no token

**Type:** Bug | **Severity:** High | **Status:** Open | **Repo:** VChat-backend (and app)

**Description**
`SocketService.connect` (`lib/core/services/socket_service.dart`) connects without any auth and identifies the user by emitting `setup` with the plain user id. Unless the backend verifies identity some other way, any client that knows a user id can receive that user's realtime messages, typing events and read receipts.

**Suggested Fix**
Backend: require the JWT in the socket handshake (`auth: { token }`) and derive the user id from it, ignoring the id in `setup`. App: pass the token with `OptionBuilder().setAuth({'token': ...})` and reconnect when it changes. Needs verifying on the backend first.

**Acceptance Criteria**
- A socket connection without a valid token is rejected, and a user can only join rooms of chats they participate in.

---

## 18. Logged-out users skip the version check

**Type:** Bug | **Severity:** Medium | **Status:** Open

**Description**
The version check (`UpdateCubit.checkForUpdate`) only runs from `ChatListView.initState`, which needs a logged-in user. A user who is logged out, or whose session expired, never sees the update dialog, so a forced update doesn't block them until they log in.

**Steps to Reproduce**
1. Set `forceUpdate: true` with a version newer than the installed app on the backend.
2. Log out, then kill and reopen the app.
3. The login screen shows with no update dialog.

**Root Cause**
The check is tied to the home screen, not to app start.

**Suggested Fix**
Run the check once at app start (splash or app root) and show the dialog from a listener above the navigator. Keep it non-blocking on failure, as it is now.

**Acceptance Criteria**
- A forced update blocks the app on any screen, logged in or not.
- A failed version check (network error, APP_VERSION_NOT_FOUND) never blocks launch.

---

## 19. Passwords are trimmed before they are sent

**Type:** Bug | **Severity:** Medium | **Status:** Open

**Description**
`_AuthViewState._submit` (`lib/features/auth/presentation/views/auth_view.dart`) calls `.trim()` on the password for both login and register. A password with a leading or trailing space is silently saved without it, and the validators check the untrimmed value, so what is validated isn't what is sent.

**Suggested Fix**
Send the password exactly as typed. Only trim the email and name.

**Acceptance Criteria**
- Registering with `" Abcdef1! "` and logging in with the same value works, and logging in with `"Abcdef1!"` fails.

---

## 20. Form validation messages are not localized

**Type:** Bug | **Severity:** Low | **Status:** Open

**Description**
`AppValidators` (`lib/core/constants/app_validators.dart`) returns hardcoded English strings ("Email cannot be empty", "Enter a valid name", ...). Spanish users see English errors under form fields.

**Suggested Fix**
Move the messages to the ARB files and make the validators take `AppLocalizations` (or return an error enum the UI localizes).

**Acceptance Criteria**
- With the app in Spanish, every field validation message is in Spanish.

---

## 21. Leftover `print` on the register screen

**Type:** Bug | **Severity:** Low | **Status:** Fixed in `chore/remove-debug-print`

**Description**
`ProfileImageWidget.onSelected` in `auth_view.dart` prints the picked file path with `print`, which the `avoid_print` lint flags. The picked image is also never used (see the "profile pic never uploaded" item on the roadmap).

**Suggested Fix**
Remove the `print` when the profile picture upload is implemented.

**Acceptance Criteria**
- `flutter analyze` reports no `avoid_print`.

---

## 22. Starting a chat does not validate the other user

**Type:** Bug | **Severity:** Medium | **Status:** Open | **Repo:** VChat-backend

**Description**
`accessChat` (`POST /api/chats`) only checks that `userId` was sent. With the caller's own id, an unknown id, or a malformed id, it creates a chat anyway. CHAT_SELF_MESSAGE and USER_NOT_FOUND are only thrown by `POST /api/chats/send`, which the app doesn't use.

**Suggested Fix**
In `accessChat`, reject an invalid id (VALIDATION_INVALID_ID), the caller's own id (CHAT_SELF_MESSAGE) and an unknown user (USER_NOT_FOUND) before creating the chat. The app already shows these as a snackbar.

**Acceptance Criteria**
- `POST /api/chats` with your own id, an unknown id or a malformed id returns the matching error code and creates no chat.

---

## 23. "User already exists" does not say which field clashed

**Type:** Bug | **Severity:** Low | **Status:** Open | **Repo:** VChat-backend (then app)

**Description**
`registerUser` throws AUTH_USER_ALREADY_EXISTS when either the email or the username is taken. The app shows it under the email field with "email or name" wording, because it can't tell which one.

**Suggested Fix**
Backend: return separate codes (for example AUTH_EMAIL_TAKEN and AUTH_USERNAME_TAKEN). App: show each under its own field.

**Acceptance Criteria**
- Registering with a taken name and a new email shows the error under the name field only.

---

## 24. A chat the user can no longer access stays in the chat list

**Type:** Bug | **Severity:** Low | **Status:** Open

**Description**
When a chat returns CHAT_NOT_PARTICIPANT or CHAT_NOT_FOUND, the chat screen now closes with a message (`feat/inline-api-errors`). The chat stays in the Hive cache and the home list, so tapping it again opens and closes it again.

**Suggested Fix**
On `ChatDetailUnavailable`, remove the chat from the local cache and from `ChatCubit`'s list.

**Acceptance Criteria**
- After a chat is closed as unavailable, it no longer appears in the chat list.

---

## 25. Profile background sync clears the inline name error

**Type:** Bug | **Severity:** Low | **Status:** Open

**Description**
`UserCubit.getUserDetail` emits `UserLoaded` without `nameError` when its server sync finishes. If a save is rejected (username taken) before that sync completes, the error under the name field disappears even though the user hasn't edited it.

**Suggested Fix**
Carry `nameError` over when the sync emits a new `UserLoaded`, unless the name changed.

**Acceptance Criteria**
- A name error stays visible until the user edits the name or saves again.

---

## 26. `pubspec.yaml` lists a missing `assets/images/` folder

**Type:** Bug | **Severity:** Low | **Status:** Fixed in `chore/assets-and-gitignore`

**Description**
`pubspec.yaml` declares `assets/images/` as an asset folder, but the folder doesn't exist in the repo (git doesn't track empty folders). `flutter analyze` reports `asset_directory_does_not_exist`, and a fresh clone may fail to build.

**Suggested Fix**
Remove the `assets/images/` entry until the app has images, or add the folder with a `.gitkeep`.

**Acceptance Criteria**
- `flutter analyze` no longer reports `asset_directory_does_not_exist`.

---

## Notes (not tickets)

- PR #13 (profile save) uses `failure.errorCode == '409'` and `failure.message`, which `feat/api-error-codes` removes. Whichever merges second must switch to `failure.code == ApiErrorCode.userUsernameTaken` and drop `usernameTakenMessage` in favour of `errorUserUsernameTaken`.
- For error codes the app doesn't know yet, the backend's English `message` is shown as a fallback, including to Spanish users. This follows the backend contract.
- The Spanish error messages added in `feat/api-error-codes` should be reviewed by a native speaker.
- `AppUrls.sendMessage` (`chats/send`) is unused. The app sends messages through `chats/:chatId/messages`, so CHAT_SELF_MESSAGE and USER_NOT_FOUND can't reach the app today (see #22).

- `.env` currently points `BASE_URL` to `http://localhost:3000/`. This only works on the iOS simulator. Use `10.0.2.2` for the Android emulator and the Mac's LAN IP for physical devices. Do not commit this change.
