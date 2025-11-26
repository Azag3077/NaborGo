import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../../data/network/constants.dart';

typedef MessageHandler = void Function(Map<String, dynamic>);
typedef VoidStringHandler = void Function(String);

class ChatHub {
  late HubConnection _connection;
  final String url;
  final FlutterSecureStorage _secureStorage;

  bool _isConnecting = false;

  // Store reconnect/disconnect callbacks
  void Function()? _onReconnected;
  void Function(Object?)? _onDisconnected;

  // Handlers to rebind on reconnect
  MessageHandler? _receiveMessageHandler;
  MessageHandler? _orderStatusChangedHandler;
  MessageHandler? _postDetailStatusChangedHandler;
  VoidStringHandler? _unattendedOrderIncrementHandler;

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
        .withAutomaticReconnect(retryDelays: [
          0, // Immediate
          2000, // 2 seconds
          5000, // 5 seconds
          10000, // 10 seconds
          30000, // 30 seconds
        ])
        .build();

    _connection.onreconnecting(({Object? error}) {
      print('SignalR: Reconnecting... Error: $error');
    });

    _connection.onreconnected(({String? connectionId}) {
      print('SignalR: Reconnected with connectionId: $connectionId');
      _registerHandlers(); // Re-register all
      _onReconnected?.call();
    });

    _connection.onclose(({Object? error}) {
      print('SignalR: Connection closed. Error: $error');
      _onDisconnected?.call(error);
      // Attempt to reconnect after a delay if not manually closed
      if (error != null) {
        Future.delayed(const Duration(seconds: 5), () {
          if (_connection.state != HubConnectionState.Connected) {
            connect();
          }
        });
      }
    });
  }

  /// Starts (or retries) the connection. SignalR will automatically
  /// pick up the latest token from accessTokenFactory each time it reconnects.
  Future<void> connect() async {
    final state = _connection.state;
    
    if (state == HubConnectionState.Connected) {
      print('SignalR: Already connected, skipping...');
      return;
    }
    
    if (_isConnecting) {
      print('SignalR: Connection attempt already in progress...');
      return;
    }
    
    // If stuck in Disconnecting, wait and rebuild
    if (state == HubConnectionState.Disconnecting) {
      print('SignalR: Connection stuck in Disconnecting state, rebuilding...');
      await Future.delayed(const Duration(seconds: 1));
      _buildConnection();
    }

    print('SignalR: Attempting to connect... (current state: $state)');
    _isConnecting = true;
    try {
      await _connection.start();
      print('SignalR: Connection started successfully');
      _registerHandlers();
    } catch (e) {
      print('SignalR: Connection failed: $e, retrying in 5 seconds...');
      Future.delayed(const Duration(seconds: 5), connect);
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> disconnect() async {
    await _connection.stop();
  }

  /// Rebuild connection (useful after token refresh)
  Future<void> reconnectWithNewToken() async {
    print('SignalR: Reconnecting with new token...');
    try {
      await _connection.stop();
      await Future.delayed(const Duration(milliseconds: 500));
      _buildConnection();
      await connect();
    } catch (e) {
      print('SignalR: Error reconnecting with new token: $e');
    }
  }

  /// Check if connection is alive and reconnect if necessary
  Future<void> ensureConnected() async {
    final state = _connection.state;
    print('SignalR: ensureConnected - Current state: $state');
    
    if (state == HubConnectionState.Disconnecting || 
        state == HubConnectionState.Disconnected) {
      print('SignalR: Connection not active ($state). Reconnecting...');
      await reconnectWithNewToken();
    } else if (state != HubConnectionState.Connected && 
               state != HubConnectionState.Connecting) {
      await connect();
    }
  }

  /// Get current connection state
  HubConnectionState? get connectionState => _connection.state;

  Future<void> sendMessage(Map<String, dynamic> message, String hubMethod) async {
    if (_connection.state != HubConnectionState.Connected) {
      await connect();
    }
    if (_connection.state == HubConnectionState.Connected) {
      await _connection.invoke(hubMethod, args: [message]);
    } else {
      throw Exception('Connection is not active.');
    }
  }

  void onReceiveMessage(MessageHandler callback) {
    print('SignalR: Registering ReceiveMessage handler');
    _receiveMessageHandler = callback;
    _connection.on('ReceiveMessage', (args) {
      print('SignalR: ReceiveMessage received - args: $args');
      if (args?.isNotEmpty ?? false) {
        callback(args!.first as Map<String, dynamic>);
      }
    });
  }

  void onOrderStatusChanged(MessageHandler callback) {
    print('SignalR: Registering OrderStatusChangedAsync handler');
    _orderStatusChangedHandler = callback;
    _connection.on('OrderStatusChangedAsync', (args) {
      print('SignalR: OrderStatusChangedAsync received - args: $args');
      if (args?.isNotEmpty ?? false) {
        final data = args!.first as Map<String, dynamic>;
        print('SignalR: OrderStatusChangedAsync data: $data');
        callback(data);
      } else {
        print('SignalR: OrderStatusChangedAsync received but args empty');
      }
    });
  }

  void onPostDetailStatusChanged(MessageHandler callback) {
    _postDetailStatusChangedHandler = callback;
    _connection.on('PostStatusChangedAsync', (args) {
      if (args?.isNotEmpty ?? false) {
        callback(args!.first as Map<String, dynamic>);
      }
    });
  }

  void onUnattendedOrderCountIncremented(VoidStringHandler callback) {
    _unattendedOrderIncrementHandler = callback;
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

  /// Re-register all stored handlers (used on reconnect)
  void _registerHandlers() {
    print('SignalR: Re-registering all handlers...');
    _connection.off('ReceiveMessage');
    _connection.off('OrderStatusChangedAsync');
    _connection.off('PostStatusChangedAsync');
    _connection.off('IncrementUnattendedOrderCountAsync');

    if (_receiveMessageHandler != null) {
      print('SignalR: Re-registering ReceiveMessage');
      onReceiveMessage(_receiveMessageHandler!);
    }
    if (_orderStatusChangedHandler != null) {
      print('SignalR: Re-registering OrderStatusChangedAsync');
      onOrderStatusChanged(_orderStatusChangedHandler!);
    }
    if (_postDetailStatusChangedHandler != null) {
      print('SignalR: Re-registering PostStatusChangedAsync');
      onPostDetailStatusChanged(_postDetailStatusChangedHandler!);
    }
    if (_unattendedOrderIncrementHandler != null) {
      print('SignalR: Re-registering IncrementUnattendedOrderCountAsync');
      onUnattendedOrderCountIncremented(_unattendedOrderIncrementHandler!);
    }
    print('SignalR: Handler re-registration complete');
  }
}