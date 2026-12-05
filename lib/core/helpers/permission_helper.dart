import 'package:permission_handler/permission_handler.dart';
import 'package:vchat/core/utils/enums/app_permission_status_enum.dart';

class PermissionHelper {
  static AppPermissionStatus _map(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited ||
    PermissionStatus.provisional => AppPermissionStatus.granted,
    PermissionStatus.denied => AppPermissionStatus.denied,
    PermissionStatus.permanentlyDenied => AppPermissionStatus.blocked,
    PermissionStatus.restricted => AppPermissionStatus.restricted,
  };

  static Future<AppPermissionStatus> _request(Permission permission) async {
    final status = await permission.request();
    return _map(status);
  }

  /// Camera Permission
  static Future<AppPermissionStatus> requestCameraPermission() async =>
      _request(Permission.camera);

  /// Microphone Permission
  static Future<AppPermissionStatus> requestMicrophonePermission() async =>
      _request(Permission.microphone);

  /// Location Permission (fine location)
  static Future<AppPermissionStatus> requestLocationPermission() async =>
      _request(Permission.locationWhenInUse);

  /// Gallery Permission (IMAGES ONLY)
  static Future<AppPermissionStatus> requestGalleryPermission() async =>
      _request(Permission.photos);

  /// Direct call to open settings if needed
  static Future<bool> openAppSettingsPage() async => await openAppSettings();
}
