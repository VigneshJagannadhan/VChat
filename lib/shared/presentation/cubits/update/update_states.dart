import 'package:equatable/equatable.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/shared/domain/entities/update_entity.dart';

sealed class UpdateStates extends Equatable {}

class UpdateInitial extends UpdateStates {
  @override
  List<Object?> get props => [];
}

class UpdateLoading extends UpdateStates {
  @override
  List<Object?> get props => [];
}

class UpdateLoaded extends UpdateStates {
  final UpdateEntity updateEntity;
  final bool isUpdateAvailable;
  final bool isSyncing;
  UpdateLoaded({
    required this.updateEntity,
    required this.isUpdateAvailable,
    required this.isSyncing,
  });

  @override
  List<Object?> get props => [updateEntity, isUpdateAvailable, isSyncing];
}

class UpdateFailure extends UpdateStates {
  final Failure failure;
  UpdateFailure({required this.failure});

  @override
  List<Object?> get props => [failure];
}
