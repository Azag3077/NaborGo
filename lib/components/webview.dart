import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../routers/router.dart';
import 'buttons.dart';

class WebView extends StatefulWidget {
  const WebView({
    super.key,
    required this.url,
    required this.onExit,
  });

  final String url;
  final ValueChanged<String> onExit;

  @override
  State<WebView> createState() => _WebViewState();
}

class _WebViewState extends State<WebView> {
  late final WebViewController _controller;
  final _isInitializedNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    _initializeController();
    super.initState();
  }

  Future<void> _initializeController() async {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final status = Uri.parse(request.url).queryParameters['status'];

            if (status != null) {
              pop(context, status);
              widget.onExit(status);
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      );

    await _controller.loadRequest(Uri.parse(widget.url));
    _isInitializedNotifier.value = true;
  }

  Future<void> _onPopInvokedWithResult(bool didPop, bool? result) async {
    if (didPop) return;

    final shouldPop = await _showConfirmDialog() ?? false;

    if (mounted && shouldPop) {
      pop(context, 'dismissed');
      widget.onExit('dismissed');
    }
  }

  Future<bool?> _showConfirmDialog() {
    return showDialog<bool?>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text('Cancel payment'),
          content: Text(
            'Are are sure you want to cancel this payment? '
            'You order will still be incomplete.',
          ),
          actions: <Widget>[
            CustomFilledButton(
              text: 'Continue with payment',
              onPressed: () => pop(context, false),
            ),
            SizedBox(height: 10.0),
            CustomOutlinedButton(
              text: 'Cancel payment',
              onPressed: () => pop(context, true),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: _onPopInvokedWithResult,
      child: Scaffold(
        body: SafeArea(
          child: ValueListenableBuilder<bool>(
            valueListenable: _isInitializedNotifier,
            builder: (context, isInitialized, _) {
              if (isInitialized) {
                return WebViewWidget(controller: _controller);
              }

              return Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}
