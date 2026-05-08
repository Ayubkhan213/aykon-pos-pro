import 'package:equatable/equatable.dart';

abstract class ReturnState extends Equatable {
  const ReturnState();

  @override
  List<Object?> get props => [];
}

class ReturnInitial extends ReturnState {}

class ReturnLoading extends ReturnState {}

class ReturnSuccess extends ReturnState {
  final int returnId;

  const ReturnSuccess(this.returnId);

  @override
  List<Object?> get props => [returnId];
}

class ReturnFailure extends ReturnState {
  final String message;

  const ReturnFailure(this.message);

  @override
  List<Object?> get props => [message];
}
