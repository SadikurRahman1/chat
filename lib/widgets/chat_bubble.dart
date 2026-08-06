import 'package:chat_bubbles/bubbles/bubble_special_two.dart';
import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.isCurrentUser,
    required this.message,
  });
  final String message;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return BubbleSpecialTwo(
      tail: true,
      text: message,
      isSender: isCurrentUser,
      color: isCurrentUser
          ? isDarkMode
              ? Colors.blue.shade400
              : Colors.blue.shade600
          : isDarkMode
              ? Colors.grey.shade800
              : Colors.white,
      textStyle: TextStyle(
        color: isCurrentUser
            ? Colors.white
            : isDarkMode
                ? Colors.white
                : Colors.black,
      ),
    );
  }
}
// import 'package:chat_bubbles/bubbles/bubble_special_two.dart';
// import 'package:flutter/material.dart';

// class ChatBubble extends StatelessWidget {
//   const ChatBubble({
//     super.key,
//     required this.isCurrentUser,
//     required this.message,
//   });

//   final bool isCurrentUser;
//   final String message;

//   @override
//   Widget build(BuildContext context) {
//     final bool isDarkMode =
//         Theme.of(context).brightness == Brightness.dark;

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 2),
//       child: BubbleSpecialTwo(
//         text: message,
//         isSender: isCurrentUser,
//         tail: true,
//         sent: isCurrentUser,

//         color: isCurrentUser
//             ? (isDarkMode
//                 ? Colors.blue.shade400
//                 : Colors.blue.shade600)
//             : (isDarkMode
//                 ? Colors.grey.shade800
//                 : Colors.white),

//         textStyle: TextStyle(
//           fontSize: 16,
//           color: isCurrentUser
//               ? Colors.white
//               : (isDarkMode
//                   ? Colors.white
//                   : Colors.black),
//         ),
//       ),
//     );
//   }
// }