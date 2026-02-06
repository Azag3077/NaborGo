import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../routers/router.dart';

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

            if (queryParams.containsKey('paymentReference')) {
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
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Text(
            'Cancel payment',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 20.0,
              color: const Color(0xFF0E0E0E),
            ),
          ),
          content: Text(
            'Are you sure you want to cancel this payment? '
            'Your order will still be incomplete.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              color: Colors.black.withAlpha(173),
              height: 1.4,
            ),
          ),
          actions: <Widget>[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0),
                gradient: const LinearGradient(
                  colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF066DD1).withAlpha(64),
                    offset: const Offset(0, 3),
                    blurRadius: 8.0,
                  ),
                ],
              ),
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => pop(context, false),
                  borderRadius: BorderRadius.circular(12.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    alignment: Alignment.center,
                    child: const Text(
                      'Continue with payment',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            TextButton(
              onPressed: () => pop(context, true),
              style: TextButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                'Cancel payment',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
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
