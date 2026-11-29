import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_states.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/session_scoped.dart';

class ChatCubit extends Cubit<ChatListState> with SessionScoped<ChatListState> {
  final ChatRepository chatRepository;

  ChatCubit({required this.chatRepository}) : super(ChatListInitial()) {
    _subscriptions = [
      chatRepository.watchChatUpdates().listen(_onChatUpdated),
      chatRepository.watchChatReads().listen(_onChatRead),
      chatRepository.watchReconnects().listen((_) => _onReconnected()),
    ];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;

  /// The search the list on screen was loaded with.
  String? _search;

  /// Bumped on every [getChatList] call so results from an older, slower
  /// request can't overwrite newer ones.
  int _latestRequest = 0;

  /// Shows cached chats (filtered by [search]) immediately, then the
  /// server's results. Keeps the current list on screen while searching
  /// instead of switching to the full-screen loader.
  Future<void> getChatList({String? search}) async {
    final request = ++_latestRequest;
    final session = this.session;
    _search = search;

    chatRepository.getChatList(search: search).fold(
      (_) {
        if (state is! ChatListLoaded) emit(ChatListLoading());
      },
      (response) =>
          emit(ChatListLoaded(isSyncing: true, chats: response.chats ?? [])),
    );

    final syncResult = await chatRepository.syncChatList(search: search);
    if (request != _latestRequest || !isCurrentSession(session)) return;

    syncResult.fold(
      (failure) {
        final current = state;
        if (current is ChatListLoaded) {
          emit(ChatListLoaded(isSyncing: false, chats: current.chats));
        } else {
          emit(ChatListFailure(failure));
        }
      },
      (response) {
        emit(ChatListLoaded(isSyncing: false, chats: response.chats ?? []));
      },
    );
  }

  Future<String> getChatRoomId({required String id}) async {
    String chatRoomId = '';
    final session = this.session;
    final result = await chatRepository.getChatRoomId(id: id);
    if (!isCurrentSession(session)) return chatRoomId;

    result.fold((failure) => emit(ChatListFailure(failure)), (response) {
      chatRoomId = response.id ?? '';
    });
    return chatRoomId;
  }

  /// Moves [chat] to the top with its new last message, or drops it if it
  /// no longer matches the current search. Ignored until a list is shown;
  /// the cache is already updated, so the next load includes it.
  void _onChatUpdated(ChatEntity chat) {
    final current = state;
    if (current is! ChatListLoaded) return;

    emit(
      ChatListLoaded(
        isSyncing: current.isSyncing,
        chats: [
          if (chat.matchesSearch(_search)) chat,
          ...current.chats.where((c) => c.id != chat.id),
        ],
      ),
    );
  }

  /// Clears [chatId]'s unread badge, keeping its place in the list.
  void _onChatRead(String chatId) {
    final current = state;
    if (current is! ChatListLoaded) return;

    emit(
      ChatListLoaded(
        isSyncing: current.isSyncing,
        chats: [
          for (final chat in current.chats)
            chat.id == chatId ? chat.copyWith(unreadCount: 0) : chat,
        ],
      ),
    );
  }

  /// Catches up on messages missed while disconnected (e.g. backgrounded).
  void _onReconnected() {
    final current = state;
    if (current is ChatListLoaded && !current.isSyncing) {
      getChatList(search: _search);
    }
  }

  @override
  ChatListState get initialSessionState => ChatListInitial();

  @override
  void onReset() => _search = null;

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
