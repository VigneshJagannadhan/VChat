import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/features/user/domain/repositories/user_repository.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user/user_states.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/session_scoped.dart';

class UserCubit extends Cubit<UserStates> with SessionScoped<UserStates> {
  UserCubit({required this.userRepository}) : super(UserIntial());

  UserRepository userRepository;

  void getUserDetail() async {
    final session = this.session;
    emit(UserLoading());

    var localResult = userRepository.getProfileDetail();

    localResult.fold(
      (failure) => null,
      (response) => emit(UserLoaded(user: response, isSyncing: true)),
    );

    var result = await userRepository.syncProfileDetail();
    if (!isCurrentSession(session)) return;
    result.fold((error) {
      if (state is UserLoaded) {
        final currentState = state as UserLoaded;
        emit(UserLoaded(user: currentState.user, isSyncing: false));
      } else {
        emit(UserFailure(error));
      }
    }, (response) => emit(UserLoaded(user: response, isSyncing: false)));
  }

  /// Updates the display name. Keeps showing the current profile while
  /// saving; on failure the old profile stays with [UserLoaded.saveFailure].
  Future<void> updateProfile({required String name}) async {
    final current = state;
    if (current is! UserLoaded || current.isSaving) return;

    emit(UserLoaded(user: current.user, isSyncing: false, isSaving: true));

    final session = this.session;
    final result = await userRepository.updateProfile(name: name.trim());
    if (!isCurrentSession(session)) return;
    result.fold(
      (failure) => emit(
        UserLoaded(user: current.user, isSyncing: false, saveFailure: failure),
      ),
      (user) => emit(UserLoaded(user: user, isSyncing: false)),
    );
  }

  @override
  UserStates get initialSessionState => UserIntial();
}
