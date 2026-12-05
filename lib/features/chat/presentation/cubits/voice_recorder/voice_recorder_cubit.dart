import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/core/helpers/permission_helper.dart';
import 'package:vchat/core/services/audio_recorder_service.dart';
import 'package:vchat/core/utils/enums/app_permission_status_enum.dart';
import 'package:vchat/features/chat/presentation/cubits/voice_recorder/voice_recorder_states.dart';

class VoiceRecorderCubit extends Cubit<VoiceRecorderState> {
  VoiceRecorderCubit({required AudioRecorderService service})
    : _service = service,
      super(const VoiceRecorderIdle());

  /// Recordings shorter than this are discarded, like an accidental tap.
  static const _minDuration = Duration(seconds: 1);

  final AudioRecorderService _service;
  Timer? _timer;
  StreamSubscription<double>? _amplitudeSub;

  /// When the current recording started; null when none is in progress.
  DateTime? _startedAt;

  Future<void> start() async {
    if (state is VoiceRecorderRecording) return;

    final permission = await PermissionHelper.requestMicrophonePermission();

    if (isClosed) return;

    switch (permission) {
      case AppPermissionStatus.granted:
        break;
      case AppPermissionStatus.denied:
      case AppPermissionStatus.restricted:
        return;
      case AppPermissionStatus.blocked:
        emit(const VoiceRecorderPermissionBlocked());
        return;
    }

    final result = await _service.start();

    if (isClosed) {
      await _service.cancel();
      return;
    }

    result.fold(_emitFailure, (_) {
      emit(
        const VoiceRecorderRecording(
          elapsed: Duration.zero,
          isLocked: false,
          amplitude: -160.0,
        ),
      );
      final startedAt = DateTime.now();
      _startedAt = startedAt;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final current = state;
        if (current is! VoiceRecorderRecording) return;
        emit(current.copyWith(elapsed: DateTime.now().difference(startedAt)));
      });

      _amplitudeSub = _service
          .amplitudeStream(const Duration(milliseconds: 100))
          .listen((value) {
            final current = state;
            if (current is! VoiceRecorderRecording) return;
            emit(current.copyWith(amplitude: value));
          });
    });
  }

  /// Keeps recording after the finger lifts, until [finish] or [cancel].
  void lock() {
    final current = state;
    if (current is! VoiceRecorderRecording || current.isLocked) return;
    emit(current.copyWith(isLocked: true));
  }

  /// Stops recording and throws the audio away.
  Future<void> cancel() async {
    if (state is! VoiceRecorderRecording || _startedAt == null) return;
    _startedAt = null;
    _stopTicking();

    await _service.cancel();

    if (isClosed) return;
    emit(const VoiceRecorderIdle());
  }

  /// Stops recording and emits [VoiceRecorderFinished], unless it was
  /// shorter than [_minDuration].
  Future<void> finish() async {
    final startedAt = _startedAt;
    if (state is! VoiceRecorderRecording || startedAt == null) return;
    // Cleared first, so a second tap on send while stop() runs is ignored.
    _startedAt = null;
    _stopTicking();

    final duration = DateTime.now().difference(startedAt);

    if (duration < _minDuration) {
      await _service.cancel();
      if (isClosed) return;
      emit(const VoiceRecorderIdle());
      return;
    }

    final result = await _service.stop();

    if (isClosed) return;

    result.fold(_emitFailure, (path) {
      emit(VoiceRecorderFinished(path: path, duration: duration));
      emit(const VoiceRecorderIdle());
    });
  }

  /// Failure and Finished are one-off events: listeners react once, then
  /// the recorder is ready again.
  void _emitFailure(Failure failure) {
    emit(VoiceRecorderFailure(failure));
    emit(const VoiceRecorderIdle());
  }

  void _stopTicking() {
    _timer?.cancel();
    _amplitudeSub?.cancel();

    _timer = null;
    _amplitudeSub = null;
  }

  @override
  Future<void> close() async {
    _stopTicking();
    if (state is VoiceRecorderRecording) await _service.cancel();
    return super.close();
  }
}
