part of 'plans_bloc.dart';

sealed class PlansState extends Equatable {
  const PlansState();
}

final class PlansInitial extends PlansState {
  @override
  List<Object?> get props => [];
}

final class PlansLoading extends PlansState {
  @override
  List<Object?> get props => [];
}

final class PlansSuccess extends PlansState {
  final PlansModel model;
  final bool isLoadMore;

  const PlansSuccess({
    required this.model,
    this.isLoadMore = false,
  });

  @override
  List<Object?> get props => [model, isLoadMore];
}

final class PlansFailed extends PlansState {
  final String message;
  final bool isLoadMore;

  const PlansFailed({
    required this.message,
    this.isLoadMore = false,
  });

  @override
  List<Object?> get props => [message, isLoadMore];
}
