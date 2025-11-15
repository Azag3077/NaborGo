import 'package:flutter/material.dart';
import 'package:naborgo/data/network/api_services/feed.dart';

/// Example widget demonstrating upload progress tracking
/// 
/// This shows how to integrate the optimized image upload
/// with progress feedback in your UI.
class CreatePostWithProgressExample extends StatefulWidget {
  const CreatePostWithProgressExample({super.key});

  @override
  State<CreatePostWithProgressExample> createState() =>
      _CreatePostWithProgressExampleState();
}

class _CreatePostWithProgressExampleState
    extends State<CreatePostWithProgressExample> {
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _statusMessage = '';

  Future<void> _createPost({
    required String title,
    required String content,
    required List<String> filePaths,
  }) async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _statusMessage = 'Preparing images...';
    });

    try {
      final response = await FeedController.postFeed(
        title: title,
        content: content,
        filePaths: filePaths,
        // Upload progress callback
        onUploadProgress: (sent, total) {
          setState(() {
            _uploadProgress = sent / total;
            _statusMessage = 'Uploading: ${(_uploadProgress * 100).toStringAsFixed(0)}%';
          });
        },
      );

      if (response.error != null) {
        setState(() {
          _statusMessage = 'Error: ${response.error?.message}';
        });
      } else {
        setState(() {
          _statusMessage = 'Post created successfully!';
          _uploadProgress = 1.0;
        });
        
        // Navigate back or show success
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Post created successfully!')),
          );
        }
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Post')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Your form fields here (title, content, image picker, etc.)
            
            const Spacer(),
            
            // Upload progress indicator
            if (_isUploading) ...[
              LinearProgressIndicator(value: _uploadProgress),
              const SizedBox(height: 8),
              Text(_statusMessage),
              const SizedBox(height: 16),
            ],
            
            // Submit button
            ElevatedButton(
              onPressed: _isUploading
                  ? null
                  : () {
                      // Example usage
                      _createPost(
                        title: 'Test Post',
                        content: 'Test Content',
                        filePaths: ['/path/to/image.jpg'],
                      );
                    },
              child: _isUploading
                  ? const CircularProgressIndicator()
                  : const Text('Create Post'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Alternative: Using a custom progress dialog
class UploadProgressDialog extends StatelessWidget {
  final double progress;
  final String message;

  const UploadProgressDialog({
    super.key,
    required this.progress,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(value: progress),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 8),
          Text('${(progress * 100).toStringAsFixed(0)}%'),
        ],
      ),
    );
  }

  /// Show the dialog
  static void show(BuildContext context, double progress, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => UploadProgressDialog(
        progress: progress,
        message: message,
      ),
    );
  }

  /// Dismiss the dialog
  static void hide(BuildContext context) {
    Navigator.of(context).pop();
  }
}

/// Example using the progress dialog
class CreatePostExample {
  static Future<void> createPostWithDialog(
    BuildContext context, {
    required String title,
    required String content,
    required List<String> filePaths,
  }) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const UploadProgressDialog(
        progress: 0,
        message: 'Preparing upload...',
      ),
    );

    try {
      final response = await FeedController.postFeed(
        title: title,
        content: content,
        filePaths: filePaths,
        onUploadProgress: (sent, total) {
          final progress = sent / total;
          // Update dialog (you'll need to manage state properly)
          // This is a simplified example
        },
      );

      // Hide dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (response.error != null) {
        // Show error
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${response.error?.message}')),
          );
        }
      } else {
        // Show success
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Post created successfully!')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
