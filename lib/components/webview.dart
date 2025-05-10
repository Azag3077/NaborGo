import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../routers/router.dart';
import 'buttons.dart';

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  static const routeName = 'webview';

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;
  final _isInitializedNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  Future<void> _initializeController() async {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final queryParams = Uri.parse(request.url).queryParameters;
            print(Uri.parse(request.url));
            print(Uri.parse(request.url).queryParameters);
            print('Azag Done 23');

            if (queryParams.containsKey('status')) {
              _exit(queryParams);
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final url = ModalRoute.of(context)!.settings.arguments as String;
      await _controller.loadRequest(Uri.parse(url));
      _isInitializedNotifier.value = true;
    });
  }

  Future<void> _exit(Map<String, String> queryParams) async {
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) pop(context, queryParams);
  }

  Future<void> _onPopInvokedWithResult(bool didPop, result) async {
    if (didPop) return;

    final shouldPop = await _showConfirmDialog() ?? false;

    if (mounted && shouldPop == true) pop(context, 'dismissed');
  }

  Future<bool?> _showConfirmDialog() {
    return showDialog<bool?>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Cancel payment'),
          content: const Text(
            'Are are sure you want to cancel this payment? '
            'You order will still be incomplete.',
          ),
          actions: <Widget>[
            CustomFilledButton(
              text: 'Continue with payment',
              onPressed: () => pop(context, false),
            ),
            const SizedBox(height: 10.0),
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
    return PopScope(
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

              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}
