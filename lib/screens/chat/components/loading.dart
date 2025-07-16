import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ChatLoadingScreen extends StatelessWidget {
  const ChatLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shimmerBase = Colors.grey.shade300;
    final shimmerHighlight = Colors.grey.shade100;

    return ListView.builder(
      itemCount: 12,
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final isMe = index % 2 == 0;
        final hasAttachment = index % 4 == 0;

        final borderRadius = BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMe ? 16 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 16),
        );

        return Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Row(
            mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!isMe)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Shimmer.fromColors(
                    baseColor: shimmerBase,
                    highlightColor: shimmerHighlight,
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              Flexible(
                child: Column(
                  crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: borderRadius,
                      ),
                      constraints:
                      const BoxConstraints(minWidth: 80, maxWidth: 240),
                      child: Shimmer.fromColors(
                        baseColor: shimmerBase,
                        highlightColor: shimmerHighlight,
                        child: Container(
                          height: 12,
                          width: 100 + (index % 3) * 30,
                          decoration: BoxDecoration(
                            borderRadius:
                            borderRadius.add(BorderRadius.circular(12)),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Attachment (fake image/file)
                    if (hasAttachment)
                      Shimmer.fromColors(
                        baseColor: shimmerBase.withAlpha(150),
                        highlightColor: shimmerHighlight.withAlpha(150),
                        child: Container(
                          height: 140,
                          width: 200,
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isMe)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Shimmer.fromColors(
                    baseColor: shimmerBase,
                    highlightColor: shimmerHighlight,
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
