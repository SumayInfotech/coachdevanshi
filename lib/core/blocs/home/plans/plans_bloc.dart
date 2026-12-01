import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/home/plans_model.dart';
import '../../../repository/home_repo.dart';

part 'plans_event.dart';
part 'plans_state.dart';

class PlansBloc extends Bloc<PlansEvent, PlansState> {
  final HomeRepo homeRepo;

  PlansBloc({
    required this.homeRepo,
  }) : super(PlansInitial()) {
    on<FetchPlansEvent>(_onFetchPlansEvent);
  }

  Future<void> _onFetchPlansEvent(
    FetchPlansEvent event,
    Emitter<PlansState> emit,
  ) async {
    if (!event.isLoadMore) {
      emit(PlansLoading());
    }

    final response = await homeRepo.getPlans(
      url: event.url,
      queryParameters: event.queryParameters,
    );

    if (response.status) {
      emit(PlansSuccess(
        model: response.data,
        isLoadMore: event.isLoadMore,
      ));
    } else {
      emit(PlansFailed(
        message: response.message,
        isLoadMore: event.isLoadMore,
      ));
    }
  }
}
