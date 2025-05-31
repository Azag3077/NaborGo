import 'package:signalr_netcore/signalr_client.dart';

class ChatHub {
  late HubConnection _connection;
  void Function()? _onReconnected;
  void Function(Object?)? _onDisconnected;
  bool _isConnecting = false;

  ChatHub(String url, {void Function()? onReconnected, void Function(Object?)? onDisconnected}) {
    _onReconnected = onReconnected;
    _onDisconnected = onDisconnected;

    _connection = HubConnectionBuilder()
        .withUrl(url)
        .withAutomaticReconnect()
        .build();

    _connection.onreconnected(({String? connectionId}) {
      _onReconnected?.call();
    });

    _connection.onclose(({Object? error}) {
      _onDisconnected?.call(error);
    });
  }

  Future<void> connect() async {
    if (_connection.state == HubConnectionState.Connected || _isConnecting) return;

    _isConnecting = true;
    try {
      await _connection.start();
    } catch (e) {
      Future.delayed(const Duration(seconds: 5), connect);
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> sendMessage(Map<String, dynamic> message) async {
    if (_connection.state != HubConnectionState.Connected) {
      await connect();
    }

    if (_connection.state == HubConnectionState.Connected) {
      await _connection.invoke('SendMessage', args: [message]);
    } else {
      throw Exception('Connection is not active.');
    }
  }

  void onReceiveMessage(Function(Map<String, dynamic>) callback) {
    _connection.on('ReceiveMessage', (message) {
      if (message?.isNotEmpty ?? false) {
        callback(message!.first as Map<String, dynamic>);
      }
    });
  }

  void setOnReconnected(void Function() callback) => _onReconnected = callback;
  void setOnDisconnected(void Function(Object?) callback) => _onDisconnected = callback;

  Future<void> disconnect() async {
    await _connection.stop();
  }
}