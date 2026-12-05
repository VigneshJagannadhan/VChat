import 'package:vchat/core/exceptions/failure.dart';

sealed class VoiceRecorderState {
  const VoiceRecorderState();
}

class VoiceRecorderIdle extends VoiceRecorderState {
  const VoiceRecorderIdle();
}

/// Recording is in progress. Emitted again on every timer tick and
/// amplitude update.
class VoiceRecorderRecording extends VoiceRecorderState {
  const VoiceRecorderRecording({
    required this.elapsed,
    required this.isLocked,
    required this.amplitude,
  });

  /// Time shown on the recording timer.
  final Duration elapsed;

  /// Whether the user slid up to lock, so releasing no longer sends.
  final bool isLocked;

  /// Input level in dBFS: about -160 for silence, up to 0 at the loudest.
  final double amplitude;

  VoiceRecorderRecording copyWith({
    Duration? elapsed,
    bool? isLocked,
    double? amplitude,
  }) {
    return VoiceRecorderRecording(
      elapsed: elapsed ?? this.elapsed,
      isLocked: isLocked ?? this.isLocked,
      amplitude: amplitude ?? this.amplitude,
    );
  }
}

/// Microphone access is blocked. Asking again won't show the system dialog,
/// so the UI should send the user to Settings.
class VoiceRecorderPermissionBlocked extends VoiceRecorderState {
  const VoiceRecorderPermissionBlocked();
}

/// A recording long enough to send. The widget hands it to
/// `ChatDetailCubit`.
class VoiceRecorderFinished extends VoiceRecorderState {
  const VoiceRecorderFinished({required this.path, required this.duration});

  /// The audio file on disk.
  final String path;

  /// The real recorded length, not the timer's last tick.
  final Duration duration;
}

class VoiceRecorderFailure extends VoiceRecorderState {
  const VoiceRecorderFailure(this.failure);

  final Failure failure;
}
