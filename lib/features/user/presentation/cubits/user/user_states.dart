import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/user/domain/entities/user_entity.dart';

sealed class UserStates {}

class UserIntial extends UserStates {}

class UserLoading extends UserStates {}

class UserLoaded extends UserStates {
  final UserEntity user;
  final bool isSyncing;

  /// A profile update is in flight.
  final bool isSaving;

  /// Set when the last profile update failed for a reason shown as a
  /// snackbar; cleared on the next save.
  final Failure? saveFailure;

  /// Set when the last profile update was rejected because of the name
  /// itself; shown under the name field until the user edits it.
  final Failure? nameError;

  UserLoaded({
    required this.user,
    required this.isSyncing,
    this.isSaving = false,
    this.saveFailure,
    this.nameError,
  });
}

class UserFailure extends UserStates {
  final Failure failure;

  UserFailure(this.failure);
}
