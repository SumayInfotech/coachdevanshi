part of 'home_tour_bloc.dart';

sealed class HomeTourEvent extends Equatable {
  const HomeTourEvent();
}

class CompleteHomeTourEvent extends HomeTourEvent {
  final String url;

  const CompleteHomeTourEvent({required this.url});

  @override
  List<Object?> get props => [url];
}
