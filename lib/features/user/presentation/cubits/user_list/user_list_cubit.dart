import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/features/user/domain/repositories/user_repository.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user_list/user_list_states.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/session_scoped.dart';

class UserListCubit extends Cubit<UserListState>
    with SessionScoped<UserListState> {
  final UserRepository userRepository;

  UserListCubit({required this.userRepository}) : super(UserListInitial());

  Future<void> fetchUsers({String? search}) async {
    final session = this.session;
    emit(UserListLoading());

    final localResult = userRepository.fetchUserList(search: search);

    localResult.fold((failure) => null, (response) {
      emit(UserListLoaded(users: response.users ?? [], isSyncing: true));
    });

    final result = await userRepository.syncUserList(search: search);
    if (!isCurrentSession(session)) return;

    result.fold(
      (failure) {
        if (state is UserListLoaded) {
          final currentState = state as UserListLoaded;
          emit(UserListLoaded(users: currentState.users, isSyncing: false));
        } else {
          emit(UserListFailure(failure));
        }
      },
      (response) {
        emit(UserListLoaded(users: response.users ?? [], isSyncing: false));
      },
    );
  }

  @override
  UserListState get initialSessionState => UserListInitial();
}
