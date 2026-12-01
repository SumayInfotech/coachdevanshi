part of 'plans_bloc.dart';

sealed class PlansEvent extends Equatable {
  const PlansEvent();
}

class FetchPlansEvent extends PlansEvent {
  final String url;
  final Map<String, dynamic>? queryParameters;
  final bool isLoadMore;

  const FetchPlansEvent({
    required this.url,
    this.queryParameters,
    this.isLoadMore = false,
  });

  @override
  List<Object?> get props => [url, queryParameters, isLoadMore];
}
