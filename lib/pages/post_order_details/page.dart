import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/datetime.dart';
import '../../data/models/feed.dart';
import '../../screens/chat/components/profile_image.dart';
import 'components/scrollable_clipped_text.dart';
import 'provider.dart';
import 'package:flutter/material.dart';

class TaskDetailForHelper extends StatelessWidget {
  final String title;
  final String description;
  final String address;
  final String distance;
  final String duration;
  final String price;
  final String requesterName;
  final String requesterImage;
  final List<String> attachedImages;
  final VoidCallback onAccept;
  final bool isAccepted;
  final String? acceptedDate;
  final String? status;

  const TaskDetailForHelper({
    super.key,
    required this.title,
    required this.description,
    required this.address,
    required this.distance,
    required this.duration,
    required this.price,
    required this.requesterName,
    required this.requesterImage,
    required this.attachedImages,
    required this.onAccept,
    this.isAccepted = false,
    this.acceptedDate,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🧍 Poster Details
          const Text("Poster Details",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(requesterImage),
                radius: 28,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(requesterName,
                      style: Theme.of(context).textTheme.titleMedium),
                  const Text("Posted this task",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),

          const Divider(height: 32),

          // 📋 Request Details
          const Text("Request Details",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(description),
          const SizedBox(height: 16),
          _buildInfoTile(Icons.location_on_outlined, "Address", address),
          _buildInfoTile(Icons.map_outlined, "Distance", distance),
          _buildInfoTile(Icons.timer_outlined, "Duration", duration),
          _buildInfoTile(Icons.monetization_on_outlined, "Price", price),

          // 🖼 Attached Images
          if (attachedImages.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text("Attached Images",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: attachedImages.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (_, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    attachedImages[index],
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ],

          // ✅ Task Status (If accepted)
          if (isAccepted && acceptedDate != null && status != null) ...[
            const SizedBox(height: 24),
            const Divider(),
            const Text("Task Status",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildInfoTile(Icons.date_range, "Accepted On", acceptedDate!),
            _buildInfoTile(Icons.info_outline, "Status", status!),
          ],

          const SizedBox(height: 100),
        ],
      ),

      // ☑️ Accept Button
      bottomNavigationBar: !isAccepted
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: onAccept,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text("Accept Task"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 10),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// class TaskDetailForHelper extends StatelessWidget {
//   final String title;
//   final String description;
//   final String address;
//   final String distance;
//   final String duration;
//   final String price;
//   final String requesterName;
//   final String requesterImage;
//   final List<String> attachedImages;
//   final VoidCallback onAccept;
//
//   const TaskDetailForHelper({
//     super.key,
//     required this.title,
//     required this.description,
//     required this.address,
//     required this.distance,
//     required this.duration,
//     required this.price,
//     required this.requesterName,
//     required this.requesterImage,
//     required this.attachedImages,
//     required this.onAccept,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Task Details')),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           /// Poster Info
//           Row(
//             children: [
//               CircleAvatar(
//                 backgroundImage: NetworkImage(requesterImage),
//                 radius: 28,
//               ),
//               const SizedBox(width: 12),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(requesterName,
//                       style: Theme.of(context).textTheme.titleMedium),
//                   const Text("Posted this task",
//                       style: TextStyle(color: Colors.grey)),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 24),
//
//           /// Title and Description
//           Text(title,
//               style: const TextStyle(
//                   fontSize: 20, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           Text(description),
//           const SizedBox(height: 20),
//
//           /// Attached Images
//           if (attachedImages.isNotEmpty) ...[
//             const Text("Attached Images:",
//                 style: TextStyle(fontWeight: FontWeight.w600)),
//             const SizedBox(height: 10),
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: attachedImages.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 mainAxisSpacing: 8,
//                 crossAxisSpacing: 8,
//               ),
//               itemBuilder: (_, index) {
//                 return ClipRRect(
//                   borderRadius: BorderRadius.circular(8),
//                   child: Image.network(
//                     attachedImages[index],
//                     fit: BoxFit.cover,
//                   ),
//                 );
//               },
//             ),
//             const SizedBox(height: 20),
//           ],
//
//           /// Other Details
//           _buildInfo(Icons.location_on_outlined, "Address", address),
//           _buildInfo(Icons.map_outlined, "Distance", distance),
//           _buildInfo(Icons.timer_outlined, "Duration", duration),
//           _buildInfo(Icons.attach_money, "Price", price),
//           const SizedBox(height: 80),
//         ],
//       ),
//
//       /// Accept Button
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(16),
//         child: ElevatedButton.icon(
//           onPressed: onAccept,
//           icon: const Icon(Icons.check_circle_outline),
//           label: const Text("Accept Task"),
//           style: ElevatedButton.styleFrom(
//             padding: const EdgeInsets.symmetric(vertical: 14),
//             textStyle: const TextStyle(fontSize: 16),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfo(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: Row(
//         children: [
//           Icon(icon, size: 20, color: Colors.blueGrey),
//           const SizedBox(width: 10),
//           Text("$label: ",
//               style: const TextStyle(fontWeight: FontWeight.w600)),
//           Expanded(child: Text(value)),
//         ],
//       ),
//     );
//   }
// }
///
// class TaskDetailsPage extends StatelessWidget {
//   final String title;
//   final String description;
//   final String address;
//   final String distance;
//   final String duration;
//   final String price;
//   final String requesterName;
//   final String requesterImage;
//   final VoidCallback onAccept;
//
//   const TaskDetailsPage({
//     super.key,
//     required this.title,
//     required this.description,
//     required this.address,
//     required this.distance,
//     required this.duration,
//     required this.price,
//     required this.requesterName,
//     required this.requesterImage,
//     required this.onAccept,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Task Details")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             /// Requester Info
//             Row(
//               children: [
//                 CircleAvatar(
//                   backgroundImage: NetworkImage(requesterImage),
//                   radius: 28,
//                 ),
//                 const SizedBox(width: 12),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(requesterName,
//                         style: Theme.of(context).textTheme.titleMedium),
//                     const Text("Request owner",
//                         style: TextStyle(color: Colors.grey)),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//
//             /// Task Info
//             Text(title,
//                 style:
//                     const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Text(description),
//             const SizedBox(height: 20),
//
//             /// Other Details
//             _buildInfoRow(Icons.location_on_outlined, "Address", address),
//             _buildInfoRow(Icons.map_outlined, "Distance", distance),
//             _buildInfoRow(Icons.timer_outlined, "Duration", duration),
//             _buildInfoRow(Icons.attach_money, "Price", price),
//             const Spacer(),
//
//             /// Accept Button
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: onAccept,
//                 icon: const Icon(Icons.check_circle_outline),
//                 label: const Text("Accept Task"),
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   textStyle: const TextStyle(fontSize: 16),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         children: [
//           Icon(icon, size: 20, color: Colors.blueGrey),
//           const SizedBox(width: 8),
//           Text("$label: ",
//               style:
//                   const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//           Expanded(
//               child: Text(value,
//                   style: const TextStyle(
//                       fontSize: 14, fontWeight: FontWeight.w400))),
//         ],
//       ),
//     );
//   }
// }
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> notifications = [
    {
      'title': 'Pending Request',
      'subtitle': 'You have a task waiting for your response.',
      'action': 'View'
    },
    {
      'title': 'Verification Needed',
      'subtitle': 'Please verify your ID to continue using the app.',
      'action': 'Verify'
    },
    {
      'title': 'Complete Your Profile',
      'subtitle': 'Add more details to improve your visibility.',
      'action': 'Update'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "Actions You May Need",
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          // Notification List
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: notifications.length,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return Container(
                  width: 280,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title']!,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          item['subtitle']!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: TextButton(
                          onPressed: () {
                            // Handle specific action
                          },
                          child: Text(item['action']!),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          const Expanded(
            child: Center(child: Text("Main app content goes here")),
          ),
        ],
      ),
    );
  }
}

class TaskDetailForHelper1 extends StatelessWidget {
  final String title;
  final String description;
  final String address;
  final String distance;
  final String duration;
  final String price;
  final String requesterName;
  final String requesterImage;
  final List<String> attachedImages;
  final VoidCallback onAccept;
  final bool isAccepted;
  final String? acceptedDate;
  final String? status;

  const TaskDetailForHelper1({
    super.key,
    required this.title,
    required this.description,
    required this.address,
    required this.distance,
    required this.duration,
    required this.price,
    required this.requesterName,
    required this.requesterImage,
    required this.attachedImages,
    required this.onAccept,
    this.isAccepted = false,
    this.acceptedDate,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 👤 Poster Details
          Text("Poster",
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(requesterImage),
                radius: 28,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(requesterName,
                      style: Theme.of(context).textTheme.titleMedium),
                  const Text("Posted this request",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 📋 Collapsible Request Details
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text("Request Details",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            childrenPadding: const EdgeInsets.only(top: 8),
            children: [
              _buildInfoTile(Icons.title, "Title", title),
              _buildInfoTile(Icons.description, "Description", description),
              _buildInfoTile(Icons.location_on_outlined, "Address", address),
              _buildInfoTile(Icons.map_outlined, "Distance", distance),
              _buildInfoTile(Icons.timer_outlined, "Duration", duration),
              _buildInfoTile(Icons.monetization_on_outlined, "Price", price),
            ],
          ),

          const SizedBox(height: 24),

          // 🖼 Attached Images
          if (attachedImages.isNotEmpty) ...[
            Text("Attached Images",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: attachedImages.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (_, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child:
                      Image.network(attachedImages[index], fit: BoxFit.cover),
                );
              },
            ),
            const SizedBox(height: 24),
          ],

          // ✅ Task Status (if accepted)
          if (isAccepted && acceptedDate != null && status != null) ...[
            const Divider(),
            const Text("Task Status",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            _buildInfoTile(Icons.date_range, "Accepted On", acceptedDate!),
            _buildInfoTile(Icons.info, "Status", status!),
          ],

          const SizedBox(height: 80),
        ],
      ),

      // ✔ Accept Button
      bottomNavigationBar: !isAccepted
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: onAccept,
                icon: const Icon(Icons.check_circle),
                label: const Text("Accept Request"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 10),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class RequestDetailsPage extends StatelessWidget {
  const RequestDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Request Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (true)
              Dismissible(
                key: const Key('action_banner'),
                direction: DismissDirection.horizontal,
                // onDismissed: (_) => setState(() => showBanner = false),
                child: Card(
                  color: Colors.amber[100],
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: const Icon(Icons.notifications_active),
                    title: const Text("You have a pending request!"),
                    subtitle: const Text("Tap to respond."),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      // onPressed: () => setState(() => showBanner = false),
                      onPressed: () {},
                    ),
                    onTap: () {
                      // Navigate to relevant page
                    },
                  ),
                ),
              ),
            _sectionTitle("📦 Poster"),
            _posterInfo(context),
            const SizedBox(height: 20),
            _sectionTitle("📋 Request"),
            _requestCard(),
            const SizedBox(height: 20),
            _sectionTitle("🖼 Attached Images"),
            _imageGallery(),
            const SizedBox(height: 20),
            _sectionTitle("✅ Status"),
            _statusInfo(),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.check_circle_outline),
          label: const Text("Accept Request"),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Colors.deepPurple,
            textStyle: const TextStyle(fontSize: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _posterInfo(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 8.0.h),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=6"),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("Chidi Okafor",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text("Posted this request",
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _decor(),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=6"),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("Chidi Okafor",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text("Posted this request", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _requestCard() {
    return ExpansionTile(
      initiallyExpanded: true,
      backgroundColor: Colors.white,
      collapsedBackgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text("Show Details"),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: const [
              _infoRow("Title", "Grocery Delivery"),
              _infoRow(
                  "Description", "Pick up groceries and deliver to Ikeja."),
              _infoRow("Address", "Yaba to Ikeja"),
              _infoRow("Distance", "12 km"),
              _infoRow("Duration", "30 mins"),
              _infoRow("Price", "₦2500"),
              SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imageGallery() {
    final images = [
      "https://source.unsplash.com/random/200x200?food",
      "https://source.unsplash.com/random/201x200?market",
      "https://source.unsplash.com/random/202x200?delivery",
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _decor(),
      child: GridView.builder(
        shrinkWrap: true,
        itemCount: images.length,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (_, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(images[index], fit: BoxFit.cover),
          );
        },
      ),
    );
  }

  Widget _statusInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _decor(),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow("Accepted Date", "April 17, 2025"),
          _infoRow("Status", "In Progress"),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  BoxDecoration _decor() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.08),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }
}

class _infoRow extends StatelessWidget {
  final String label;
  final String value;
  const _infoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class PostOrderDetailPage extends ConsumerWidget {
  const PostOrderDetailPage({super.key});

  static const routeName = 'feed-order-details';

  Widget _buildColumn({
    required String label,
    required String text,
  }) {
    return Column(
      spacing: 4.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16.0.sp,
            color: const Color(0xFF222222),
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14.0.sp,
          ),
        ),
        2.verticalSpace,
      ],
    );
  }

  Widget _buildFilledButton({
    required VoidCallback onPressed,
    required String text,
    required Color fgColor,
    required Color bgColor,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: Center(
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0.r),
            ),
          ),
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(postOrderDetailPageProvider);

    final feed = ModalRoute.of(context)!.settings.arguments as TaskDetails;

    // return HomeScreen();
    RequestDetailsPage(
        // title: "Help move couch",
        // description: "Need someone to help move my couch downstairs.",
        // address: "Victoria Island, Lagos",
        // distance: "3.4 km",
        // duration: "15 mins",
        // price: "₦1500",
        // requesterName: "Aisha Bello",
        // requesterImage: "https://example.com/avatar.jpg",
        // attachedImages: [
        //   "https://example.com/couch1.jpg",
        //   "https://example.com/couch2.jpg",
        // ],
        // isAccepted: true,
        // acceptedDate: "2025-04-17",
        // status: "In Progress",
        // onAccept: () {
        //   // Accept logic
        // },
        );

    return TaskDetailForHelper(
      title: "Deliver groceries to Surulere",
      description: "Pick up and deliver groceries to Surulere before 6PM.",
      address: "Yaba, Lagos",
      distance: "5.6 km",
      duration: "25 mins",
      price: "₦2000",
      requesterName: "Chika Onyeka",
      requesterImage: "https://example.com/avatar.jpg",
      attachedImages: [
        "https://example.com/image1.jpg",
        "https://example.com/image2.jpg",
        "https://example.com/image3.jpg",
      ],
      onAccept: () {
        // handle accept
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order'),
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(12.0.sp),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.grey.shade100,
                      blurRadius: 3.0,
                      spreadRadius: 1.0,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  spacing: 8.0,
                  children: <Widget>[
                    Container(
                      padding: EdgeInsets.all(14.0.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dividerColor,
                      ),
                      child: const Icon(CupertinoIcons.question_circle),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Help Offer',
                            style: TextStyle(
                              fontSize: 18.0.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0E0E0E),
                            ),
                          ),
                          Text(
                            feed.createdOn.toDateAndTime,
                            style: TextStyle(
                              fontSize: 12.0.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF848484),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        color: tileIconBgColor,
                        borderRadius: BorderRadius.circular(23.0),
                      ),
                      child: Text(
                        'Active',
                        style: TextStyle(
                          color: epicBlue,
                          fontWeight: FontWeight.w400,
                          fontSize: 12.0.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0.sp,
                  color: const Color(0xFF222222),
                ),
              ),
              8.verticalSpace,
              ScrollableClippedText(
                title: feed.title,
                content: feed.content,
                imageUrl: feed.customerPhotoFileUri,
              ),
              24.verticalSpace,
              const Divider(height: 0),
              16.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _buildColumn(
                    label: 'Date',
                    text: feed.createdOn.fmtOnlyMonthDayYear,
                  ),
                  _buildColumn(
                    label: 'Time',
                    text: feed.createdOn.fmtOnlyTime,
                  ),
                ],
              ),
              _buildColumn(
                label: 'My Location',
                text: r'Adepate Abebi Close, Mokola, Ibadan.',
              ),
              _buildColumn(
                label: 'Total Cost',
                text: '₦20,000',
              ),
              10.0.verticalSpace,
              // const Divider(height: 0),
              // 16.verticalSpace,
              // Text(
              //   'Helper',
              //   style: TextStyle(
              //     fontWeight: FontWeight.bold,
              //     fontSize: 16.0.sp,
              //     color: const Color(0xFF222222),
              //   ),
              // ),
              // 16.verticalSpace,
              // Row(
              //   spacing: 8.0,
              //   children: <Widget>[
              //     ProfileImage(
              //       imageUrl: feed.customerPhotoFileUri,
              //     ),
              //     Expanded(
              //       child: Column(
              //         crossAxisAlignment: CrossAxisAlignment.start,
              //         children: <Widget>[
              //           Text(
              //             feed.customerName,
              //             style: TextStyle(
              //               color: const Color(0xFF0E0E0E),
              //               fontWeight: FontWeight.w500,
              //               fontSize: 15.0.sp,
              //             ),
              //           ),
              //           Text(
              //             'Customer',
              //             style: TextStyle(
              //               color: const Color(0xFF848484),
              //               fontWeight: FontWeight.w400,
              //               fontSize: 12.0.sp,
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //     Column(
              //       crossAxisAlignment: CrossAxisAlignment.end,
              //       children: <Widget>[
              //         Text(feed.distanceAwayInMetres!.formatDistance()),
              //         Row(
              //           spacing: 2.0,
              //           children: List.generate(5, (_) {
              //             return Icon(
              //               Icons.star,
              //               size: 12,
              //               color: starColor,
              //             );
              //           }),
              //         ),
              //       ],
              //     ),
              //   ],
              // ),
              // 32.verticalSpace,
              // _buildFilledButton(
              //   text: 'Mark as done',
              //   onPressed: () => notifier.onMarkAsDone(context),
              //   bgColor: epicBlue,
              //   fgColor: Colors.white,
              // ),
              // _buildFilledButton(
              //   text: 'Cancel request',
              //   onPressed: () {},
              //   bgColor: secRed,
              //   fgColor: pryRed,
              // ),
              Text(
                'Interested helpers (23)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0.sp,
                  color: const Color(0xFF222222),
                ),
              ),
              10.0.verticalSpace,
              ListView.separated(
                itemCount: 23,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (context, int index) =>
                    SizedBox(height: 12.0.h),
                itemBuilder: (context, int index) {
                  return RequestCard1(
                    username: 'John Doe',
                    userImage: 'https://i.pravatar.cc/150?img=$index',
                    duration: '2 hrs ago',
                    address: '23 Allen Avenue, Ikeja, Lagos',
                    distance: '3.5 km',
                    price: '₦5,000',
                    description: 'I need someone to deliver a food '
                        'package from Ikeja to Lekki urgently. Please reach '
                        'out to me first before attempting to start the order.',
                    onReject: () {},
                    onAccept: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Request accepted!')),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RequestCard1 extends StatelessWidget {
  const RequestCard1({
    super.key,
    required this.username,
    required this.userImage,
    required this.duration,
    required this.address,
    required this.distance,
    required this.price,
    required this.description,
    required this.onReject,
    required this.onAccept,
  });

  final String username;
  final String userImage;
  final String duration;
  final String address;
  final String distance;
  final String price;
  final String? description;
  final VoidCallback onReject;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 8.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            /// Header: User image + name + duration
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                ProfileImage(imageUrl: userImage),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        username,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        duration,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(price),
                  backgroundColor: tileColor,
                  labelStyle: TextStyle(color: epicBlue),
                ),
              ],
            ),
            12.0.verticalSpace,

            /// Description
            if (description != null) ...[
              ReadMoreText(
                description!,
                maxLines: 2,
                triggerMode: ReadMoreTriggerMode.wholeText,
                style: TextStyle(
                  color: Colors.grey.shade800,
                  wordSpacing: 1,
                  letterSpacing: .5,
                  fontSize: 15.0.sp,
                ),
              ),
              12.0.verticalSpace,
            ],

            /// Address & distance
            Row(
              spacing: 2.0.w,
              children: <Widget>[
                Icon(
                  Icons.location_on_outlined,
                  color: Colors.grey,
                  size: 18.0.sp,
                ),
                Expanded(
                  child: Text(
                    address,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.0.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.map,
                  size: 18.0.sp,
                  color: Colors.grey,
                ),
                Text(
                  distance,
                  style: TextStyle(
                    fontSize: 12.0.sp,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            /// Accept Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                ElevatedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Reject'),
                ),
                ElevatedButton.icon(
                  onPressed: onAccept,
                  icon: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                  ),
                  label: const Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
