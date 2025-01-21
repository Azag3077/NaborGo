import 'package:signalr_netcore/signalr_client.dart';

class ChatHub {
  late HubConnection _connection;

  ChatHub(String url) {
    _connection = HubConnectionBuilder()
        .withUrl(url)
        .withAutomaticReconnect()
        .build();
  }

  Future<void> connect() async {
    try {
      await _connection.start();
    } catch (e) {
      Future.delayed(const Duration(seconds: 5), () => connect());
    }
  }

  Future<void> sendMessage(Map<String, dynamic> message) async {
    if (_connection.state != HubConnectionState.Connected) {
      try {
        await _connection.start();
      } catch (e) {
        throw Exception('Failed to reconnect: $e');
      }
    }

    if (_connection.state == HubConnectionState.Connected) {
      await _connection.invoke('SendMessage', args: [message]);
    } else {
      throw Exception('Cannot send message. Connection is not active.');
    }
  }

  void onReceiveMessage(Function(Map<String, dynamic>) callback) {
    _connection.on('ReceiveMessage', (message) {
      callback(message?.first as Map<String, dynamic>);
    });
  }

  Future<void> disconnect() async {
    await _connection.stop();
  }
}