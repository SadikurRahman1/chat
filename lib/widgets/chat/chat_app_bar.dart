import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:minimal_messenger/ui/profile_screen.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    required this.receiverId,
    required this.receiverEmail,
  });

  final String receiverId;
  final String receiverEmail;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String _subtitle(bool isActive, Timestamp? lastActiveAt) {
    if (isActive) return "Active now";

    if (lastActiveAt == null) {
      return "Offline";
    }

    final date = lastActiveAt.toDate();

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? "PM" : "AM";

    return "Last active $hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("Users")
            .doc(receiverId)
            .snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() ?? {};

          final String name =
              (data["name"] ?? receiverEmail).toString();

          final String imageUrl =
              (data["photoUrl"] ?? "").toString();

          final bool isActive =
              data["active"] == true;

          final Timestamp? lastActiveAt =
              data["lastActiveAt"] as Timestamp?;

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    userId: receiverId,
                    editable: false,
                  ),
                ),
              );
            },
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage:
                          imageUrl.isNotEmpty
                              ? NetworkImage(imageUrl)
                              : null,
                      child: imageUrl.isEmpty
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? Colors.green
                              : Colors.grey,
                          border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                            width: 2,
                          ),
                        ),
                      ),
                    )
                  ],
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _subtitle(
                          isActive,
                          lastActiveAt,
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}