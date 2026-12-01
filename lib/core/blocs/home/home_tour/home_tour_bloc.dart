import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/common_model.dart';
import '../../../repository/home_repo.dart';

part 'home_tour_event.dart';
part 'home_tour_state.dart';

class HomeTourBloc extends Bloc<HomeTourEvent, HomeTourState> {
  final HomeRepo homeRepo;

  HomeTourBloc({
    required this.homeRepo,
  }) : super(HomeTourInitial()) {
    on<CompleteHomeTourEvent>(_onCompleteHomeTourEvent);
  }

  Future<void> _onCompleteHomeTourEvent(
    CompleteHomeTourEvent event,
    Emitter<HomeTourState> emit,
  ) async {
    emit(HomeTourLoading());

    final response = await homeRepo.completeHomeTour(url: event.url);
    if (response.status) {
      emit(HomeTourSuccess(model: response.data));
    } else {
      emit(HomeTourFailed(message: response.message));
    }
  }
}
