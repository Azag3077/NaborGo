import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../../data/network/constants.dart';

class ChatHub {
  late HubConnection _connection;
  final String url;
  final FlutterSecureStorage _secureStorage;

  void Function()? _onReconnected;
  void Function(Object?)? _onDisconnected;
  bool _isConnecting = false;

  ChatHub(
    this.url, {
    void Function()? onReconnected,
    void Function(Object?)? onDisconnected,
  })  : _onReconnected = onReconnected,
        _onDisconnected = onDisconnected,
        _secureStorage = const FlutterSecureStorage() {
    _buildConnection();
  }

  void _buildConnection() {
    _connection = HubConnectionBuilder()
        .withUrl(
          url,
          options: HttpConnectionOptions(
            accessTokenFactory: () async {
              final token = await _secureStorage.read(key: accessTokenKey);
              return token ?? '';
            },
          ),
        )
        .withAutomaticReconnect()
        .build();

    _connection.onreconnected(({String? connectionId}) {
      _onReconnected?.call();
    });

    _connection.onclose(({Object? error}) {
      _onDisconnected?.call(error);
    });
  }

  /// Starts (or retries) the connection. SignalR will automatically
  /// pick up the latest token from accessTokenFactory each time it reconnects.
  Future<void> connect() async {
    if (_connection.state == HubConnectionState.Connected || _isConnecting) {
      return;
    }

    _isConnecting = true;
    try {
      await _connection.start();
    } catch (e) {
      // Wait 5 seconds and try again
      Future.delayed(const Duration(seconds: 5), connect);
    } finally {
      _isConnecting = false;
    }
  }

  /// Sends your message DTO (as JSON) to the Hub method "SendMessage"
  Future<void> sendMessage(
      Map<String, dynamic> message, String hubMethod) async {
    if (_connection.state != HubConnectionState.Connected) {
      await connect();
    }
    if (_connection.state == HubConnectionState.Connected) {
      await _connection.invoke(hubMethod, args: [message]);
    } else {
      throw Exception('Connection is not active.');
    }
  }

  /// Registers a handler for incoming "ReceiveMessage" calls
  void onReceiveMessage(Function(Map<String, dynamic>) callback) {
    _connection.on('ReceiveMessage', (message) {
      if (message?.isNotEmpty ?? false) {
        callback(message!.first as Map<String, dynamic>);
      }
    });
  }

  /// Registers a handler for incoming OrderStatusChanged calls
  void onOrderStatusChanged(Function(Map<String, dynamic>) callback) {
    _connection.on('OrderStatusChanged', (message) {
      if (message?.isNotEmpty ?? false) {
        callback(message!.first as Map<String, dynamic>);
      }
    });
  }

  void onUnattendedOrderCountIncremented(ValueChanged<String> callback) {
    _connection.on('IncrementUnattendedOrderCountAsync', (args) {
      final orderId = args?.first as String?;
      if (orderId != null) {
        callback(orderId);
      }
    });
  }

  void setOnReconnected(void Function() callback) => _onReconnected = callback;

  void setOnDisconnected(void Function(Object?) callback) =>
      _onDisconnected = callback;

  Future<void> disconnect() async {
    await _connection.stop();
  }
}
