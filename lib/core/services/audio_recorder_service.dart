import 'dart:developer';

import 'package:fpdart/fpdart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:vchat/core/exceptions/api_error_code.dart';
import 'package:vchat/core/exceptions/failure.dart';

class AudioRecorderService {
  AudioRecorderService({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  static const _config = RecordConfig(
    encoder: AudioEncoder.aacLc,
    bitRate: 48000,
    sampleRate: 44100,
    numChannels: 1,
  );

  /// Starts recording to a new temp file.
  Future<Either<Failure, void>> start() async {
    try {
      if (await _recorder.isRecording()) {
        return const Left(
          Failure(
            code: ApiErrorCode.recordingFailed,
            debugMessage: 'Recording is already in progress.',
          ),
        );
      }

      final path = await _newFilePath();

      await _recorder.start(_config, path: path);
      return const Right(null);
    } catch (e) {
      return Left(
        Failure(code: ApiErrorCode.recordingFailed, debugMessage: e.toString()),
      );
    }
  }

  /// Stops recording and returns the file path.
  Future<Either<Failure, String>> stop() async {
    try {
      final path = await _recorder.stop();
      if (path == null) {
        return const Left(
          Failure(
            code: ApiErrorCode.recordingFailed,
            debugMessage: 'Recording stopped but no file was created.',
          ),
        );
      }
      return Right(path);
    } catch (e) {
      return Left(
        Failure(code: ApiErrorCode.recordingFailed, debugMessage: e.toString()),
      );
    }
  }

  /// Stops recording and deletes the file. Never throws.
  Future<void> cancel() async {
    try {
      await _recorder.cancel();
    } catch (e) {
      log('AudioRecorderService.cancel failed: $e');
    }
  }

  /// Loudness in dBFS (about -160 = silence, 0 = loudest).
  Stream<double> amplitudeStream(Duration interval) {
    return _recorder.onAmplitudeChanged(interval).map((amp) => amp.current);
  }

  Future<void> dispose() => _recorder.dispose();

  Future<String> _newFilePath() async {
    final path = await getTemporaryDirectory();
    final filePath =
        '${path.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    return filePath;
  }
}
