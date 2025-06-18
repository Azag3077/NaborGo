import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../constants/color_constants.dart';

class InAppWebViewPage extends StatefulWidget {
  final String? title;
  final String url;

  const InAppWebViewPage({super.key, this.title, required this.url});

  @override
  State<InAppWebViewPage> createState() => _InAppWebViewPageState();
}

class _InAppWebViewPageState extends State<InAppWebViewPage> {
  late final WebViewController _controller;
  final _isInitializedNotifier = ValueNotifier<bool>(false);
  final _canPopNotifier = ValueNotifier<bool>(true);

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
            _updateCanGoBack();

            if (request.url ==
                'https://www.facebook.com/profile.php?id=61576762838398') {
              launchUrl(Uri.parse(request.url));
              return NavigationDecision.prevent;
            }

            if (request.url.startsWith('mailto:') ||
                request.url.startsWith('tel:')) {
              _handleTelOrEmailURL(request.url);
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
          onWebResourceError: (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Failed to load page'),
                action: SnackBarAction(
                  label: 'Retry',
                  onPressed: () {
                    _controller.reload();
                  },
                ),
              ),
            );
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    await _controller.loadRequest(Uri.parse(widget.url));
    _isInitializedNotifier.value = true;
  }

  Future<void> _updateCanGoBack() async {
    final value = await _controller.canGoBack();
    _canPopNotifier.value = !value;
  }

  void _handleTelOrEmailURL(String url) async {
    final paths = url.split(':');
    final uri = Uri(scheme: paths.first, path: paths.last);
    launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _canPopNotifier,
      builder: (context, canPop, _) {
        return PopScope(
          canPop: canPop,
          onPopInvokedWithResult: (_, __) {
            _updateCanGoBack();
            _controller.goBack();
          },
          child: Scaffold(
            appBar: (widget.title != null && widget.title!.isNotEmpty)
                ? AppBar(title: Text(widget.title!))
                : null,
            body: SafeArea(
              child: ValueListenableBuilder<bool>(
                valueListenable: _isInitializedNotifier,
                builder: (context, isInitialized, _) {
                  if (isInitialized) {
                    return WebViewWidget(controller: _controller);
                  }

                  return Center(
                    child: CircularProgressIndicator(
                      color: epicBlue,
                      strokeCap: StrokeCap.round,
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
