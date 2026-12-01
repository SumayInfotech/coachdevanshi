part of 'home_tour_bloc.dart';

sealed class HomeTourState extends Equatable {
  const HomeTourState();
}

final class HomeTourInitial extends HomeTourState {
  @override
  List<Object?> get props => [];
}

final class HomeTourLoading extends HomeTourState {
  @override
  List<Object?> get props => [];
}

final class HomeTourSuccess extends HomeTourState {
  final CommonModel model;

  const HomeTourSuccess({required this.model});

  @override
  List<Object?> get props => [model];
}

final class HomeTourFailed extends HomeTourState {
  final String message;

  const HomeTourFailed({required this.message});

  @override
  List<Object?> get props => [message];
}
