import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserTile extends StatelessWidget {
  const UserTile({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.imageUrl,
    required this.timestamp,
    required this.isActive,
    required this.isLastMessageUnread,
    required this.onTap,
    required this.unreadCount,
    required this.isSender,
  });

  final String name;
  final String lastMessage;
  final String imageUrl;
  final Timestamp? timestamp;
  final bool isActive;
  final bool isLastMessageUnread;
  final void Function()? onTap;
  final int unreadCount;
  final bool isSender;

  String _formatTime(DateTime dateTime) {
    final int hour = dateTime.hour;
    final int minute = dateTime.minute;
    final String period = hour >= 12 ? 'PM' : 'AM';
    final int displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final String minuteText = minute.toString().padLeft(2, '0');
    return '$displayHour:$minuteText $period';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? dateTime = timestamp?.toDate();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.15),
                  backgroundImage:
                      imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                  child: imageUrl.isEmpty
                      ? Icon(
                          Icons.person,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                ),
                if (isActive)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF2ED573),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.secondary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.inversePrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text( isSender ? "You: $lastMessage" :
                    lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 14,
                      fontWeight: isLastMessageUnread ? FontWeight.bold : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Column(
            //   crossAxisAlignment: CrossAxisAlignment.end,
            //   children: [
            //     Text(
            //       dateTime == null ? '' : _formatTime(dateTime),
            //       style: TextStyle(
            //         color: Theme.of(context).colorScheme.primary,
            //         fontSize: 11,
            //         fontWeight: FontWeight.w400,
            //       ),
            //     ),
            //     const SizedBox(height: 8),
            //     Icon(
            //       Icons.chevron_right_rounded,
            //       color: Theme.of(context).colorScheme.primary,
            //     ),
            //   ],
            // ),
            Column(
  crossAxisAlignment: CrossAxisAlignment.end,
  children: [
    Text(
      dateTime == null ? '' : _formatTime(dateTime),
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontSize: 11,
        fontWeight: isLastMessageUnread
            ? FontWeight.bold
            : FontWeight.w400,
      ),
    ),
    const SizedBox(height: 8),

    if (isLastMessageUnread)
      Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          unreadCount.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      )
    else
      Icon(
        Icons.chevron_right_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
  ],
)
          ],
        ),
      ),
    );
  }
}
