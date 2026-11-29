import 'dart:developer';
import 'package:flutter/widgets.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';

/// Disconnects the socket in the background and reconnects on resume.
///
/// Started once in `main()` for the whole app, whether the session comes
/// from login or from storage. Reconnecting while logged out is a no-op:
/// [SocketService.connect] aborts without a stored user.
class AppLifecycleHelper with WidgetsBindingObserver {
  AppLifecycleHelper();

  void start() {
    log("AppLifecycleHelper: Started observing lifecycle changes");
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      log("AppLifecycleHelper: App resumed, connecting to socket");
      locator<SocketService>().connect();
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      log("AppLifecycleHelper: App paused/inactive, disconnecting from socket");
      locator<SocketService>().disconnect();
    }
  }
}
