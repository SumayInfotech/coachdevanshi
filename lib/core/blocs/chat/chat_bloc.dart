import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../models/chat/chat_messages_model.dart';
import '../../models/common_model.dart';
import '../../repository/chat_repo.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepo chatRepo;

  ChatBloc({
    required this.chatRepo,
  }) : super(ChatInitial()) {
    on<UserGetMessagesEvent>(_onGetMessagesEvent);
    on<UserSendMessageEvent>(_onSendMessageEvent);
  }

  Future<void> _onGetMessagesEvent(
    UserGetMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (!event.isLoadMore && !event.isSilent) {
      emit(ChatLoading());
    }

    final response = await chatRepo.getMessages(
      url: event.url,
      queryParameters: event.queryParameters,
    );

    if (response.status) {
      emit(ChatMessagesSuccess(
        model: response.data,
        isLoadMore: event.isLoadMore,
        isSilent: event.isSilent,
        isIncremental: event.isIncremental,
      ));
    } else {
      emit(ChatMessagesFailed(
        message: response.message,
        isSilent: event.isSilent,
      ));
    }
  }

  Future<void> _onSendMessageEvent(
    UserSendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatMessageSending(optimisticMessage: event.localMessage));

    final response = await chatRepo.sendMessage(
      url: event.url,
      body: event.body,
      isMultipart: event.isMultipart,
    );

    if (response.status) {
      final data = response.data;
      if (data is ChatSendResponse) {
        emit(ChatMessageSentSuccess(
          model: data.model,
          localMessage: event.localMessage,
          sentMessage: data.sentMessage,
        ));
      } else {
        emit(ChatMessageSentSuccess(
          model: data as CommonModel,
          localMessage: event.localMessage,
        ));
      }
    } else {
      emit(ChatMessageSentFailed(
        message: response.message,
        localMessage: event.localMessage,
      ));
    }
  }
}
