import 'dart:async';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:vignesh_project_01/core/constants/app_urls.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';

class SocketEvents {
  static const String setup = 'setup';
  static const String joinChat = 'join chat';
  static const String leaveChat = 'leave chat';
  static const String typing = 'typing';
  static const String stopTyping = 'stop typing';
  static const String newMessage = 'new message';
  static const String messageReceived = 'message received';
  static const String chatRead = 'chat read';
}

/// Owns the socket connection. Events are exposed as streams that outlive
/// any single connection: the socket is recreated on every [connect] (the
/// app disconnects when backgrounded), and each new socket is wired into
/// the same streams, so subscribers never need to re-subscribe.
class SocketService {
  io.Socket? _socket;

  final _messages = StreamController<Map<String, dynamic>>.broadcast();
  final _typingStarted = StreamController<String>.broadcast();
  final _typingStopped = StreamController<String>.broadcast();
  final _connected = StreamController<void>.broadcast();
  final _chatsRead = StreamController<String>.broadcast();

  /// Chat rooms to rejoin after a reconnect, since rooms belong to the
  /// server-side socket and are lost with it.
  final Set<String> _joinedChats = {};

  bool get isConnected => _socket?.connected ?? false;

  /// Raw `message received` payloads (new messages from other users).
  Stream<Map<String, dynamic>> get messages => _messages.stream;

  /// Chat room ids where the other user started typing.
  Stream<String> get typingStarted => _typingStarted.stream;

  /// Chat room ids where the other user stopped typing.
  Stream<String> get typingStopped => _typingStopped.stream;

  /// Chat ids I marked as read, on this or another of my devices.
  Stream<String> get chatsRead => _chatsRead.stream;

  /// Fires on every successful connect, including reconnects. Events sent
  /// while disconnected are not replayed, so listeners should resync.
  Stream<void> get connected => _connected.stream;

  /// ------------------------------------------------------------
  /// CONNECT
  /// ------------------------------------------------------------
  void connect() {
    if (_socket != null && _socket!.connected) return;

    var userId = locator<StorageService>().fetchUserId() ?? '';
    if (userId == '' || userId.isEmpty) {
      log('❌ Socket connect aborted: no userId');
      return;
    }

    // Drop a socket that exists but never connected, so its handlers
    // don't fire alongside the new one's.
    _socket?.dispose();

    // Handlers use this local, not [_socket], so a replaced socket can
    // never act on its successor.
    final socket = io.io(
      AppUrls.socketUrl,
      io.OptionBuilder()
          .disableAutoConnect()
          .setTransports(['websocket'])
          .enableReconnection()
          .setReconnectionDelay(2000)
          .setTimeout(10000)
          .build(),
    );
    _socket = socket;

    socket.onConnect((_) {
      log('🟢 Socket connected');
      socket.emit(SocketEvents.setup, userId);
      for (final chatId in _joinedChats) {
        socket.emit(SocketEvents.joinChat, chatId);
      }
      _connected.add(null);
    });

    socket.onDisconnect((_) {
      log('🔴 Socket disconnected');
    });

    socket.onError((error) {
      log('❌ Socket error: $error');
    });

    socket.onAny((event, [data]) {
      log('🔵 Socket event: $event');
    });

    socket.on(SocketEvents.messageReceived, (data) {
      if (data is Map) {
        _messages.add(Map<String, dynamic>.from(data));
      } else {
        log('⚠️ Ignored ${SocketEvents.messageReceived} payload: $data');
      }
    });
    socket.on(SocketEvents.chatRead, (data) {
      final chatId = data is Map ? data['chatId'] : null;
      if (chatId is String) _chatsRead.add(chatId);
    });
    socket.on(SocketEvents.typing, (data) {
      if (data is String) _typingStarted.add(data);
    });
    socket.on(SocketEvents.stopTyping, (data) {
      if (data is String) _typingStopped.add(data);
    });

    socket.connect();
  }

  /// ------------------------------------------------------------
  /// CHAT ROOM
  /// ------------------------------------------------------------
  void joinChat(String chatId) {
    _joinedChats.add(chatId);
    _socket?.emit(SocketEvents.joinChat, chatId);
  }

  void leaveChat(String chatId) {
    _joinedChats.remove(chatId);
    _socket?.emit(SocketEvents.leaveChat, chatId);
  }

  /// ------------------------------------------------------------
  /// TYPING EVENTS
  /// ------------------------------------------------------------
  void startTyping(String chatId) {
    _socket?.emit(SocketEvents.typing, chatId);
  }

  void stopTyping(String chatId) {
    _socket?.emit(SocketEvents.stopTyping, chatId);
  }

  /// ------------------------------------------------------------
  /// SEND MESSAGE
  /// ------------------------------------------------------------
  void sendMessage(Map<String, dynamic> messagePayload) {
    _socket?.emit(SocketEvents.newMessage, messagePayload);
  }

  /// ------------------------------------------------------------
  /// CLEANUP
  /// ------------------------------------------------------------
  /// Disconnects and forgets the joined chat rooms, so the next user's
  /// connection doesn't rejoin them. Call on logout; [disconnect] keeps
  /// the rooms for a reconnect.
  void endSession() {
    _joinedChats.clear();
    disconnect();
  }

  @visibleForTesting
  Set<String> get joinedChats => Set.unmodifiable(_joinedChats);

  /// Closes the connection. The event streams stay open for the next
  /// [connect].
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    log('🟠 Socket disposed');
  }
}
