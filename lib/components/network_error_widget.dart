import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../pages/contact_support/page.dart';
import '../routers/app_routes.dart';

/// The only two error kinds we care about here:
/// - internet: offline/timeout/network
/// - application: unexpected bug in the app
enum SimpleErrorKind {
  internet,
  application,
}

/// A tiny classification result so callers can branch if needed.
class SimpleErrorInfo {
  final SimpleErrorKind kind;
  final String? requestId;
  final String? message;

  const SimpleErrorInfo({
    required this.kind,
    this.requestId,
    this.message,
  });
}

/// Classifies an error into either "internet" or "application".
class SimpleErrorClassifier {
  static SimpleErrorInfo classify(
    Object error, {
    String? requestId,
    String? messageOverride,
  }) {
    // Treat network conditions as "internet".
    if (error is SocketException || error is TimeoutException) {
      return SimpleErrorInfo(
        kind: SimpleErrorKind.internet,
        requestId: requestId,
        message: messageOverride,
      );
    }

    // Everything else => "application".
    return SimpleErrorInfo(
      kind: SimpleErrorKind.application,
      requestId: requestId,
      message: messageOverride,
    );
  }
}

/// Display data for the surface (title/message/icon + optional ids).
class FriendlyErrorData {
  final String title;
  final String message;
  final IconData icon;
  final String? requestId;

  const FriendlyErrorData({
    required this.title,
    required this.message,
    required this.icon,
    this.requestId,
  });

  /// Build from our SimpleErrorInfo for consistent copy.
  static FriendlyErrorData from(SimpleErrorInfo info) {
    switch (info.kind) {
      case SimpleErrorKind.internet:
        return FriendlyErrorData(
          title: 'Can’t connect right now',
          message: info.message ??
              'Please check your internet connection and try again.',
          icon: Icons.wifi_off_rounded,
          requestId: info.requestId,
        );
      case SimpleErrorKind.application:
        return FriendlyErrorData(
          title: 'We hit a snag',
          message: info.message ??
              'That action failed on our side. Please try again.',
          icon: Icons.bug_report_outlined,
          requestId: info.requestId,
        );
    }
  }
}

/// A modern, friendly error card with Retry/secondary actions and
/// an optional expandable "Technical details" section.
class FriendlyErrorView extends StatefulWidget {
  final FriendlyErrorData data;

  /// Optional raw details (stack trace, raw message). Shown collapsible.
  final String? details;

  /// Primary action, typically a refetch or re-run.
  final VoidCallback? onRetry;

  /// Label for the primary button. Defaults to 'Retry'.
  final String retryLabel;

  /// Optional secondary action (e.g., open support).
  final VoidCallback? onSecondary;

  /// Label for the optional secondary action.
  final String? secondaryLabel;

  /// Optional small illustration instead of the icon avatar.
  final Widget? illustration;

  /// External padding around the card.
  final EdgeInsetsGeometry outerPadding;

  /// Constrain max width for large screens.
  final double maxWidth;

  const FriendlyErrorView({
    super.key,
    required this.data,
    this.details,
    this.onRetry,
    this.retryLabel = 'Retry',
    this.onSecondary,
    this.secondaryLabel,
    this.illustration,
    this.outerPadding =
        const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
    this.maxWidth = 560.0,
  });

  /// Convenience factory: builds FriendlyErrorData from any error,
  /// but ONLY maps to internet vs application.
  factory FriendlyErrorView.fromError(
    Object error, {
    Key? key,
    String? requestId,
    String? details,
    VoidCallback? onRetry,
    String retryLabel = 'Retry',
    VoidCallback? onSecondary,
    String? secondaryLabel,
    Widget? illustration,
    EdgeInsetsGeometry outerPadding =
        const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
    double maxWidth = 560.0,
  }) {
    final SimpleErrorInfo info =
        SimpleErrorClassifier.classify(error, requestId: requestId);
    final FriendlyErrorData data = FriendlyErrorData.from(info);
    return FriendlyErrorView(
      key: key,
      data: data,
      details: details,
      onRetry: onRetry,
      retryLabel: retryLabel,
      onSecondary: onSecondary,
      secondaryLabel: secondaryLabel,
      illustration: illustration,
      outerPadding: outerPadding,
      maxWidth: maxWidth,
    );
  }

  @override
  State<FriendlyErrorView> createState() => _FriendlyErrorViewState();
}

class _FriendlyErrorViewState extends State<FriendlyErrorView> {
  bool _showDetails = false;
  bool _busy = false;

  Future<void> _doRetry() async {
    if (widget.onRetry == null) return;
    setState(() => _busy = true);
    HapticFeedback.lightImpact();
    try {
      widget.onRetry!.call();
    } finally {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _copyDetails() async {
    final String text = _composeDetails();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Technical details copied')),
    );
  }

  String _composeDetails() {
    final StringBuffer buffer = StringBuffer()
      ..writeln(widget.data.title)
      ..writeln(widget.data.message);
    if (widget.data.requestId != null && widget.data.requestId!.isNotEmpty) {
      buffer.writeln('Request ID: ${widget.data.requestId}');
    }
    if (widget.details != null && widget.details!.isNotEmpty) {
      buffer.writeln('\nDetails:\n${widget.details}');
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: widget.outerPadding,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth),
          child: Card(
            elevation: 0,
            color: scheme.surface,
            // white/near-white card (Material 3)
            surfaceTintColor: scheme.surfaceTint,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Illustration or friendly icon
                  widget.illustration ??
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(widget.data.icon,
                            size: 32, color: scheme.onPrimaryContainer),
                      ),
                  const SizedBox(height: 16),
                  Text(
                    widget.data.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.data.message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (widget.data.requestId != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: 0.7,
                      child: Text(
                        'Request ID: ${widget.data.requestId}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Primary CTA
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _doRetry,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded),
                      label: Text(widget.retryLabel),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: theme.textTheme.titleMedium,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Optional secondary action
                  if (widget.onSecondary != null &&
                      widget.secondaryLabel != null)
                    TextButton(
                      onPressed: widget.onSecondary,
                      child: Text(widget.secondaryLabel!),
                    ),

                  // Collapsible "Technical details"
                  if (widget.details != null &&
                      widget.details!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _showDetails = !_showDetails),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                                _showDetails
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 20),
                            const SizedBox(width: 6),
                            Text(_showDetails
                                ? 'Hide technical details'
                                : 'Show technical details'),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Copy details',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: _copyDetails,
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 240),
                      crossFadeState: _showDetails
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: SingleChildScrollView(
                          child: Text(
                            _composeDetails(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NetworkErrorWidget extends StatelessWidget {
  const NetworkErrorWidget({
    super.key,
    required this.error,
    required this.stackTrace,
    this.actionCallback,
    this.actionText,
  });

  final Object error;
  final StackTrace stackTrace;
  final VoidCallback? actionCallback;
  final String? actionText;

  @override
  Widget build(BuildContext context) {
    // Classify strictly into internet vs application:
    final info = SimpleErrorClassifier.classify(
      error,
      // requestId: 'ref.read(requestIdProvider)', // optional
    );

   /*  // Compose a concise technical details string. We only show this in the
    // collapsible "Technical details" area so users (or devs) can inspect the
    // underlying error/stack when debugging. Keep it defensive in case
    // stackTrace is null.
    final StringBuffer _buf = StringBuffer();
    _buf.writeln('Error: ${error.runtimeType}: ${error.toString()}');
    _buf.writeln('');
    _buf.writeln('Stack trace:');
    _buf.writeln(stackTrace.toString());
    final String details = _buf.toString(); */

    return FriendlyErrorView(
      data: FriendlyErrorData.from(info),
      //details: details,
      onRetry: actionCallback,
      retryLabel: 'Retry',
      onSecondary: () => pushNamed(context, ContactSupportPage.routeName),
      secondaryLabel: 'Contact support',
    );
  }
}
