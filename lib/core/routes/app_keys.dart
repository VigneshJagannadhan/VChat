import 'package:flutter/material.dart';

/// Navigation from outside the widget tree, e.g. after a session expires.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GlobalKey<ScaffoldMessengerState> snackbarKey =
    GlobalKey<ScaffoldMessengerState>();
