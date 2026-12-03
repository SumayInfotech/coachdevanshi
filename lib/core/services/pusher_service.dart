import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../main.dart';
import '../constants/urls.dart';
import '../network/client/dio_client.dart';
import 'preference_service.dart';

class PusherService {
  PusherService._();

  static final PusherService instance = PusherService._();

  static const String _key = '040f86ee867438b1a787';
  static const String _cluster = 'ap2';

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  final Dio _authDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  final StreamController<Map<String, dynamic>> _newMessageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<void> _connectedController =
      StreamController<void>.broadcast();

  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  String? _channel;
  bool _isConnected = false;
  bool isChatScreenOpen = false;

  Stream<Map<String, dynamic>> get newMessageStream =>
      _newMessageController.stream;
  Stream<void> get connectedStream => _connectedController.stream;
  bool get isConnected => _isConnected;
  String? get activeChannel => _channel;

  /// Call after login, and at app start when a token is already saved.
  Future<void> start(String userUuid) async {
    final trimmedUuid = userUuid.trim();
    if (trimmedUuid.isEmpty) {
      appPrint('Pusher: start skipped (empty userUuid)');
      return;
    }

    final channel = 'private-chat.$trimmedUuid';
    if (_channel == channel) {
      if (!_isConnected) {
        try {
          await _pusher.connect();
        } catch (e) {
          appPrint('Pusher reconnect failed: $e');
        }
      }
      return;
    }

    // If switching users without an explicit stop, clean up the old channel first.
    if (_channel != null) {
      await stop();
    }

    _channel = channel;

    try {
      await _pusher.init(
        apiKey: _key,
        cluster: _cluster,
        onAuthorizer: _authorize,
        onEvent: _onEvent,
        onConnectionStateChange: (currentState, previousState) {
          appPrint('Pusher: $previousState -> $currentState');
          _isConnected = currentState.toString().toUpperCase() == 'CONNECTED';
          if (_isConnected) {
            if (!_connectedController.isClosed) {
              _connectedController.add(null);
            }
            if (!isChatScreenOpen) {
              refreshUnreadCount();
            }
          }
        },
        onSubscriptionSucceeded: (channelName, data) {
          appPrint('Pusher subscribed: $channelName');
        },
        onSubscriptionError: (message, error) {
          appPrint('Pusher subscribe failed: $message $error');
        },
        onError: (message, code, error) {
          appPrint('Pusher error $code: $message ($error)');
        },
      );
      await _pusher.subscribe(channelName: channel);
      await _pusher.connect();
    } catch (e) {
      _channel = null; // allow a retry
      _isConnected = false;
      appPrint('Pusher start failed: $e');
    }
  }

  /// Signs the private channel with the user's API token.
  Future<dynamic> _authorize(
    String channelName,
    String socketId,
    dynamic options,
  ) async {
    final token = AppPreferences.getString(AppPreferences.accessToken);
    if (token.isEmpty) {
      appPrint('Pusher auth error: missing access token for $channelName');
      throw Exception('Channel auth failed: missing access token');
    }

    try {
      appPrint('Pusher auth request -> ${Urls.broadcastingAuth} channel=$channelName socketId=$socketId');
      final response = await _authDio.post<String>(
        Urls.broadcastingAuth,
        data: {
          'socket_id': socketId,
          'channel_name': channelName,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );

      final body = (response.data ?? '').trim();
      appPrint('Pusher auth response -> status=${response.statusCode}, body=$body');

      if (response.statusCode != 200 || body.isEmpty) {
        throw Exception(
          'Channel auth failed: status=${response.statusCode}, body=$body',
        );
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map || decoded['auth'] == null || decoded['auth'].toString().isEmpty) {
        throw Exception('Channel auth failed: invalid payload $body');
      }
      return Map<String, dynamic>.from(decoded); // {"auth": "..."}
    } catch (e) {
      appPrint('Pusher _authorize exception: $e');
      rethrow;
    }
  }

  void _onEvent(PusherEvent event) {
    if (event.eventName != 'chat.message') return; // skips pusher:* events

    try {
      final raw = event.data;
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return;
      final payload = Map<String, dynamic>.from(decoded);

      if (!_newMessageController.isClosed) {
        _newMessageController.add(payload);
      }

      if (!isChatScreenOpen) {
        refreshUnreadCount();
      }
    } catch (e) {
      appPrint('Pusher event parse failed: $e');
    }
  }

  /// Updates the chat unread badge when the chat screen is not open.
  Future<void> refreshUnreadCount() async {
    if (!AppPreferences.getBool(AppPreferences.isLogin)) return;
    final token = AppPreferences.getString(AppPreferences.accessToken);
    if (token.isEmpty) return;

    try {
      final response = await DioClient().dio.get(
        Urls.chatUnreadCount,
        options: Options(extra: {'requiresAuth': true}),
      );
      final raw = response.data;
      int? count;
      if (raw is Map) {
        final data = raw['data'];
        if (data is int) {
          count = data;
        } else if (data is Map) {
          final rawCount =
              data['unread_count'] ??
              data['count'] ??
              data['unread_chat_messages'];
          if (rawCount is int) {
            count = rawCount;
          } else if (rawCount != null) {
            count = int.tryParse(rawCount.toString());
          }
        } else {
          final rawCount =
              raw['unread_count'] ?? raw['count'] ?? raw['unread_chat_messages'];
          if (rawCount is int) {
            count = rawCount;
          } else if (rawCount != null) {
            count = int.tryParse(rawCount.toString());
          }
        }
      }
      if (count != null && !isChatScreenOpen) {
        unreadCount.value = count;
      }
    } catch (e) {
      appPrint('Pusher refreshUnreadCount failed: $e');
    }
  }

  /// Call on logout, before the token is cleared.
  Future<void> stop() async {
    final channel = _channel;
    _channel = null;
    _isConnected = false;
    isChatScreenOpen = false;
    unreadCount.value = 0;

    if (channel != null) {
      try {
        await _pusher.unsubscribe(channelName: channel);
      } catch (e) {
        appPrint('Pusher unsubscribe failed: $e');
      }
    }
    try {
      await _pusher.disconnect();
    } catch (e) {
      appPrint('Pusher disconnect failed: $e');
    }
  }
}
