# Flutter app: live chat with Pusher

For the iOS and Android app. As of 3 December 2026.

## 1. How it works

The app subscribes to one private Pusher channel for the logged-in client. A `chat.message` event says a new message exists, and the app then loads it from the REST API.

```
Coach admin panel --sends reply--> Laravel backend --chat.message--> Pusher Channels
                                          ^                                |
                                          |                          delivers event
                                          |                                v
                                          +----auth and load messages-- Flutter app
```

| Item | Value |
| --- | --- |
| API base URL (live test server) | `https://coach-devanshi-doshi.websitetestplace.in/api/v1` |
| Pusher key and cluster | From the backend team. They must match `PUSHER_APP_KEY` and `PUSHER_APP_CLUSTER` on the server |
| Channel | `private-chat.{user_uuid}`, using `data.user.uuid` from `GET get-profile` |
| Event name | `chat.message` |
| Channel auth | `POST broadcasting/auth` with the user's Bearer token |

The app never needs the Pusher secret or app ID.

### Event payload

```json
{
  "id": 125,
  "uuid": "message-uuid",
  "client_uuid": "user-uuid",
  "client_name": "Ananya Shah",
  "sender_type": "coach",
  "preview": "Well done today!"
}
```

`sender_type` is `coach`, `client` or `system`. `preview` is shortened text, or `Photo`, so don't show it as the full message.

### Channel auth request

```http
POST /api/v1/broadcasting/auth
Authorization: Bearer <token>
Accept: application/json
Content-Type: application/x-www-form-urlencoded

socket_id=123.456&channel_name=private-chat.<user_uuid>
```

| Response | Meaning |
| --- | --- |
| `200` with `{"auth": "key:signature"}` | Allowed. This is Pusher's format, not the usual `{success, message, data}` |
| `200` with an empty body | Pusher is not configured on the server |
| `401` | Token missing or expired |
| `403` | The channel belongs to another user |

The backend must be deployed with this endpoint and the `PUSHER_*` values before the app can connect.

## 2. Setup

Use Pusher's own package, [pusher_channels_flutter](https://pub.dev/packages/pusher_channels_flutter) (version 2.6.0 when checked). It supports iOS 13.0+ and Android 6.0+.

```yaml
dependencies:
  pusher_channels_flutter: ^2.6.0
  http: ^1.2.0
```

1. Run `flutter pub get`.
2. **iOS:** set `platform :ios, '13.0'` or higher in `ios/Podfile`, then run `pod install` inside `ios/`.
3. **Android:** set `minSdk` to 23 or higher. Check that `android.permission.INTERNET` is in `AndroidManifest.xml`.
4. Pass the key and cluster at build time. Replace `ap2` if the backend uses another cluster.

```bash
flutter run --dart-define=PUSHER_KEY=your-key --dart-define=PUSHER_CLUSTER=ap2
```

Use the same two `--dart-define` values for release builds.

## 3. Code

Create one service for the whole app, in `lib/services/chat_socket.dart`. The sample follows the package's method signatures, but it has not been compiled or run.

```dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class ChatSocket {
  ChatSocket({
    required this.apiBase, // https://.../api/v1
    required this.getToken,
    required this.onNewMessage,
    required this.onConnected,
  });

  static const _key = String.fromEnvironment('PUSHER_KEY');
  static const _cluster =
      String.fromEnvironment('PUSHER_CLUSTER', defaultValue: 'ap2');

  final String apiBase;
  final Future<String?> Function() getToken;
  final void Function(Map<String, dynamic> event) onNewMessage;
  final void Function() onConnected;

  final _pusher = PusherChannelsFlutter.getInstance();
  String? _channel;

  /// Call after login, and at app start when a token is already saved.
  Future<void> start(String userUuid) async {
    if (_channel != null) return;
    final channel = 'private-chat.$userUuid';
    _channel = channel;

    try {
      await _pusher.init(
        apiKey: _key,
        cluster: _cluster,
        onAuthorizer: _authorize,
        onEvent: _onEvent,
        onConnectionStateChange: (current, previous) {
          debugPrint('Pusher: $previous -> $current');
          if (current == 'CONNECTED') onConnected();
        },
        onSubscriptionError: (message, error) =>
            debugPrint('Pusher subscribe failed: $message $error'),
        onError: (message, code, error) =>
            debugPrint('Pusher error $code: $message'),
      );
      await _pusher.subscribe(channelName: channel);
      await _pusher.connect();
    } catch (e) {
      _channel = null; // allow a retry
      debugPrint('Pusher start failed: $e');
    }
  }

  /// Signs the private channel with the user's API token.
  Future<dynamic> _authorize(
      String channelName, String socketId, dynamic options) async {
    final response = await http.post(
      Uri.parse('$apiBase/broadcasting/auth'),
      headers: {
        'Authorization': 'Bearer ${await getToken()}',
        'Accept': 'application/json',
      },
      body: {'socket_id': socketId, 'channel_name': channelName},
    );
    if (response.statusCode != 200 || response.body.isEmpty) {
      throw Exception('Channel auth failed: ${response.statusCode}');
    }
    return jsonDecode(response.body); // {"auth": "..."}
  }

  void _onEvent(PusherEvent event) {
    if (event.eventName != 'chat.message') return; // skips pusher:* events
    final raw = event.data;
    final data = raw is String ? jsonDecode(raw) : raw;
    onNewMessage(Map<String, dynamic>.from(data as Map));
  }

  /// Call on logout, before the token is cleared.
  Future<void> stop() async {
    final channel = _channel;
    if (channel == null) return;
    _channel = null;
    await _pusher.unsubscribe(channelName: channel);
    await _pusher.disconnect();
  }
}
```

### Using it

```dart
final chatSocket = ChatSocket(
  apiBase: apiBaseUrl,
  getToken: () => authStorage.readToken(),
  onNewMessage: (event) => chatController.onSocketMessage(event),
  onConnected: () => chatController.refresh(),
);

await chatSocket.start(user.uuid); // after login
await chatSocket.stop(); // on logout
```

`apiBaseUrl`, `authStorage` and `chatController` stand for your own code.

## 4. Chat screen behaviour

Loading messages marks the coach's messages as read, so only load them while the chat screen is visible.

| Situation | What the app does |
| --- | --- |
| Event arrives, chat screen open | `GET chat/messages?after_uuid={newest uuid}` and add the results |
| Event arrives, another screen | Update the badge with `GET chat/unread-count`. Do not load the messages |
| Event with `sender_type: client` | Your own message, possibly from another device. Add it only if its `uuid` is not in the list |
| Socket connects or reconnects, or the app resumes | Load anything missed with `after_uuid`, or refresh the badge |
| Sending a message | Keep using `POST chat/messages`. Do not send through Pusher |
| Logout | `chatSocket.stop()`, then `POST logout` with `fcm_token` |

- The list API returns newest first, in `data.messages`.
- Always match messages by `uuid`, because the send response and the event can both deliver the same one.
- If the app has no messages yet, call `GET chat/messages` without `after_uuid`.
- Keep a slow poll (about every 60 seconds) while the chat is open, in case the socket drops.

### Socket and push together

Pusher updates the app while it is running. Firebase push is still needed when the app is in the background or closed. Coach replies also send a push with `type=chat_message`, so don't show a banner for it while the chat screen is open.

For push not arriving on iOS, see [REALTIME_AND_PUSH_SETUP.md](REALTIME_AND_PUSH_SETUP.md), section 5.

## 5. Testing

Test on a real iPhone and a real Android phone.

- [ ] Log in: the console shows `CONNECTED`, with no subscribe error
- [ ] Reply from the admin panel: the message appears in the open chat
- [ ] Send from the app: it appears once, not twice
- [ ] Turn the network off and on: missed messages load
- [ ] Put the app in the background and return: the chat is up to date
- [ ] Use an expired token: the app handles the auth failure without crashing
- [ ] Log out and log in as another user: only that user's messages arrive
- [ ] Release builds on both platforms still connect

The package documentation does not say whether subscriptions come back after a reconnect, so check that in the network test.

| Problem | Check |
| --- | --- |
| Never reaches `CONNECTED` | Pusher key and cluster, and that `--dart-define` was passed |
| Subscription error with `401` | The Bearer token sent to `broadcasting/auth` |
| Subscription error with `403` | The channel uses the logged-in user's own `uuid` |
| Auth returns `200` with an empty body | Backend: `BROADCAST_CONNECTION=pusher` and the `PUSHER_*` values |
| `404` on `broadcasting/auth` | The latest backend code is not deployed, or the route cache needs clearing |
| Subscribed but no events | Pusher dashboard Debug Console: is the event sent to `private-chat.{uuid}`? |
