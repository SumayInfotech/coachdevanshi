part of 'chat_bloc.dart';

sealed class ChatState extends Equatable {
  const ChatState();
}

final class ChatInitial extends ChatState {
  @override
  List<Object?> get props => [];
}

final class ChatLoading extends ChatState {
  @override
  List<Object?> get props => [];
}

final class ChatMessagesSuccess extends ChatState {
  final ChatMessagesModel model;
  final bool isLoadMore;
  final bool isSilent;
  final bool isIncremental;

  const ChatMessagesSuccess({
    required this.model,
    this.isLoadMore = false,
    this.isSilent = false,
    this.isIncremental = false,
  });

  @override
  List<Object?> get props => [model, isLoadMore, isSilent, isIncremental];
}

final class ChatMessagesFailed extends ChatState {
  final String message;
  final bool isSilent;

  const ChatMessagesFailed({
    required this.message,
    this.isSilent = false,
  });

  @override
  List<Object?> get props => [message, isSilent];
}

final class ChatMessageSending extends ChatState {
  final ChatMessageItem? optimisticMessage;

  const ChatMessageSending({this.optimisticMessage});

  @override
  List<Object?> get props => [optimisticMessage];
}

final class ChatMessageSentSuccess extends ChatState {
  final CommonModel model;
  final ChatMessageItem? localMessage;
  final ChatMessageItem? sentMessage;

  const ChatMessageSentSuccess({
    required this.model,
    this.localMessage,
    this.sentMessage,
  });

  @override
  List<Object?> get props => [model, localMessage, sentMessage];
}

final class ChatMessageSentFailed extends ChatState {
  final String message;
  final ChatMessageItem? localMessage;

  const ChatMessageSentFailed({
    required this.message,
    this.localMessage,
  });

  @override
  List<Object?> get props => [message, localMessage];
}
