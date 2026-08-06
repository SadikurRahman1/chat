// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:minimal_messenger/DI/service_locator.dart';
// import 'package:minimal_messenger/services/auth/auth_service.dart';
// import 'package:minimal_messenger/services/chat/chat_services.dart';
// import 'package:minimal_messenger/widgets/chat_bubble.dart';
// import 'package:minimal_messenger/widgets/my_textfield.dart';
// import 'package:minimal_messenger/ui/profile_screen.dart';

// final ChatService chatServices = locator.get();
// final AuthServices authService = locator.get();

// class ChatScreen extends StatefulWidget {
//   const ChatScreen({
//     super.key,
//     required this.receiverEmail,
//     required this.receiverId,
//   });
//   final String receiverEmail;
//   final String receiverId;

//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen> {
//   final controller = TextEditingController();
//   FocusNode myFocusNode = FocusNode();
//   final ScrollController scrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     myFocusNode.addListener(
//       () {
//         if (myFocusNode.hasFocus) {
//           Future.delayed(
//             const Duration(milliseconds: 500),
//             () => scrollDown(),
//           );
//         }
//       },
//     );

//     Future.delayed(
//       const Duration(milliseconds: 500),
//       () => scrollDown(),
//     );

//     Future.microtask(() => chatServices.markChatAsSeen(widget.receiverId));
//   }

//   @override
//   void dispose() {
//     myFocusNode.dispose();
//     controller.dispose();
//     scrollController.dispose();
//     super.dispose();
//   }

//   void scrollDown() {
//     scrollController.animateTo(
//       0.0,
//       duration: const Duration(seconds: 1),
//       curve: Curves.decelerate,
//     );
//   }

//   void sendMessage() async {
//     if (controller.text.isNotEmpty) {
//       await chatServices.sendMessage(widget.receiverId, controller.text);

//       controller.clear();
//     }

//     scrollDown();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final String currentUserId = authService.getCurrentuser()!.uid;
//     final String chatRoomId = chatServices.getChatRoomId(currentUserId, widget.receiverId);
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).colorScheme.primary,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
//           stream: FirebaseFirestore.instance
//               .collection('Users')
//               .doc(widget.receiverId)
//               .snapshots(),
//           builder: (context, snapshot) {
//             final data = snapshot.data?.data() ?? const <String, dynamic>{};
//             final String name = (data['name'] ?? widget.receiverEmail).toString();
//             final String imageUrl = data['photoUrl']?.toString() ?? '';
//             final bool isActive = data['active'] == true;
//             final Timestamp? lastActiveAt = data['lastActiveAt'] as Timestamp?;

//             String subtitleText() {
//               if (isActive) return 'Active now';
//               if (lastActiveAt == null) return 'Last active unknown';
//               final DateTime lastActive = lastActiveAt.toDate();
//               final Duration diff = DateTime.now().difference(lastActive);
//               String formatted;
//               if (diff.inDays >= 1) {
//                 final String day = lastActive.day.toString().padLeft(2, '0');
//                 final String month = lastActive.month.toString().padLeft(2, '0');
//                 formatted = '$day/$month/${lastActive.year}';
//               } else {
//                 final int hour = lastActive.hour;
//                 final int minute = lastActive.minute;
//                 final String period = hour >= 12 ? 'PM' : 'AM';
//                 final int displayHour = hour % 12 == 0 ? 12 : hour % 12;
//                 formatted = '${displayHour.toString()}:${minute.toString().padLeft(2, '0')} $period';
//               }
//               return 'Last active $formatted';
//             }

//             return InkWell(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ProfileScreen(
//                       userId: widget.receiverId,
//                       editable: false,
//                     ),
//                   ),
//                 );
//               },
//               child: Row(
//                 children: [
//                   Stack(
//                     clipBehavior: Clip.none,
//                     children: [
//                       CircleAvatar(
//                         radius: 18,
//                         backgroundColor: Colors.white.withValues(alpha: 0.18),
//                         backgroundImage:
//                             imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
//                         child: imageUrl.isEmpty
//                             ? const Icon(Icons.person, color: Colors.white)
//                             : null,
//                       ),
//                       Positioned(
//                         right: 0,
//                         bottom: 0,
//                         child: Container(
//                           width: 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: isActive ? const Color(0xFF2ED573) : Colors.yellow,
//                             border: Border.all(
//                               color: Theme.of(context).colorScheme.primary,
//                               width: 1,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           name,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           subtitleText(),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(fontSize: 12),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
//               stream: FirebaseFirestore.instance.collection('chat_rooms').doc(chatRoomId).snapshots(),
//               builder: (context, roomSnapshot) {
//                 final roomData = roomSnapshot.data?.data() ?? const <String, dynamic>{};
//                 return MessageList(
//                   receiverID: widget.receiverId,
//                   controller: scrollController,
//                   roomData: roomData,
//                 );
//               },
//             ),
//           ),
//           SafeArea(
//             top: false,
//             child: Container(
//               padding: const EdgeInsets.only(bottom: 12, top: 8),
//               decoration: BoxDecoration(
//                 color: Theme.of(context).colorScheme.background,
//                 border: Border(
//                   top: BorderSide(
//                     color: Theme.of(context).colorScheme.secondary,
//                   ),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: MyTextField(
//                       hint: "Type a message...",
//                       obsecure: false,
//                       controller: controller,
//                       focusNode: myFocusNode,
//                     ),
//                   ),
//                   Container(
//                     margin: const EdgeInsets.only(right: 16.0),
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Theme.of(context).colorScheme.primary,
//                     ),
//                     child: IconButton(
//                       onPressed: sendMessage,
//                       icon: const Icon(
//                         Icons.send_rounded,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class MessageList extends StatelessWidget {
//   const MessageList(
//       {super.key,
//       required this.receiverID,
//       required this.controller,
//       required this.roomData});
//   final String receiverID;
//   final ScrollController controller;
//   final Map<String, dynamic> roomData;

//   String _formatMessageTime(DateTime dateTime) {
//     final int hour = dateTime.hour;
//     final int minute = dateTime.minute;
//     final String period = hour >= 12 ? 'PM' : 'AM';
//     final int displayHour = hour % 12 == 0 ? 12 : hour % 12;
//     final String minuteText = minute.toString().padLeft(2, '0');
//     return '$displayHour:$minuteText $period';
//   }

//   String _formatSeparator(DateTime currentDate, {DateTime? nextDate}) {
//     final bool differentDay = nextDate == null ||
//         nextDate.year != currentDate.year ||
//         nextDate.month != currentDate.month ||
//         nextDate.day != currentDate.day;

//     if (differentDay) {
//       const months = [
//         'JAN',
//         'FEB',
//         'MAR',
//         'APR',
//         'MAY',
//         'JUN',
//         'JUL',
//         'AUG',
//         'SEP',
//         'OCT',
//         'NOV',
//         'DEC',
//       ];
//       final String day = currentDate.day.toString().padLeft(2, '0');
//       return '$day ${months[currentDate.month - 1]} AT ${_formatMessageTime(currentDate)}';
//     }

//     return _formatMessageTime(currentDate);
//   }

//   List<Widget> _buildChatItems(BuildContext context, List<QueryDocumentSnapshot> docs) {
//     final List<Widget> items = [];
//     DateTime? previousDate;
//     final String currentUserId = authService.getCurrentuser()!.uid;
//     final Map<String, dynamic> seenAtMap = roomData['seenAt'] is Map
//         ? roomData['seenAt'] as Map<String, dynamic>
//         : const <String, dynamic>{};
//     final Timestamp? receiverSeenAt = seenAtMap[receiverID] as Timestamp?;

//     Timestamp? lastOutgoingTimestamp;
//     for (final doc in docs) {
//       final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
//       if (data['senderId'] == currentUserId) {
//         final Timestamp? outgoingTimestamp = data['timeStamp'] as Timestamp?;
//         if (outgoingTimestamp != null) {
//           lastOutgoingTimestamp = outgoingTimestamp;
//         }
//       }
//     }

//     for (final doc in docs.reversed) {
//       final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
//       final Timestamp? timestamp = data['timeStamp'] as Timestamp?;
//       if (timestamp == null) {
//         continue;
//       }
//       final DateTime currentDate = timestamp.toDate();

//       final bool showSeparator = previousDate != null &&
//           previousDate.difference(currentDate).inMinutes > 1;

//       if (showSeparator) {
//         items.add(
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 18),
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.secondary,
//                   borderRadius: BorderRadius.circular(999),
//                 ),
//                 child: Text(
//                   _formatSeparator(previousDate, nextDate: currentDate),
//                   style: TextStyle(
//                     color: Theme.of(context).colorScheme.inversePrimary,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       }

//       items.add(
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 2),
//           child: Align(
//             alignment: data['senderId'] == currentUserId
//                 ? Alignment.centerRight
//                 : Alignment.centerLeft,
//             child: Column(
//               crossAxisAlignment: data['senderId'] == currentUserId
//                   ? CrossAxisAlignment.end
//                   : CrossAxisAlignment.start,
//               children: [
//                 ChatBubble(
//                   isCurrentUser: data['senderId'] == currentUserId,
//                   message: data['message'],
//                 ),
//                 if (data['senderId'] == currentUserId &&
//                     lastOutgoingTimestamp != null &&
//                     timestamp == lastOutgoingTimestamp &&
//                     receiverSeenAt != null &&
//                     !receiverSeenAt.toDate().isBefore(timestamp.toDate()))
//                   Padding(
//                     padding: const EdgeInsets.only(top: 4),
//                     child: Text(
//                       'seen',
//                       style: TextStyle(
//                         color: Theme.of(context).colorScheme.primary,
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       );

//       previousDate = currentDate;
//     }

//     return items;
//   }

//   @override
//   Widget build(BuildContext context) {
//     String senderID = authService.getCurrentuser()!.uid;
//     return StreamBuilder(
//       stream: chatServices.getMessage(receiverID, senderID),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text(
//             "Error",
//             style: TextStyle(
//               color: Theme.of(context).colorScheme.primary,
//               fontSize: 20,
//             ),
//           );
//         }
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Center(
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   "Loading",
//                   style: TextStyle(
//                     color: Theme.of(context).colorScheme.primary,
//                     fontSize: 20,
//                   ),
//                 ),
//                 const SizedBox(
//                   width: 5,
//                 ),
//                 SpinKitWanderingCubes(
//                   color: Theme.of(context).colorScheme.primary,
//                   size: 30.0,
//                 ),
//               ],
//             ),
//           );
//         }
//         final docs = snapshot.data!.docs;
//         final items = _buildChatItems(context, docs);
//         return ListView(
//           reverse: true,
//           controller: controller,
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//           children: items,
//         );
//       },
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:minimal_messenger/DI/service_locator.dart';
import 'package:minimal_messenger/services/auth/auth_service.dart';
import 'package:minimal_messenger/services/chat/chat_services.dart';
import 'package:minimal_messenger/widgets/chat/chat_app_bar.dart';
import 'package:minimal_messenger/widgets/chat/chat_input.dart';
import 'package:minimal_messenger/widgets/chat/message_list.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.receiverEmail,
    required this.receiverId,
  });

  final String receiverEmail;
  final String receiverId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}


class _ChatScreenState extends State<ChatScreen> {

  final ChatService chatService = locator.get();
  final AuthServices authService = locator.get();


  final TextEditingController controller =
      TextEditingController();

  final FocusNode focusNode = FocusNode();

  final ScrollController scrollController =
      ScrollController();



  @override
  void initState() {
    super.initState();

    focusNode.addListener(() {

      if (focusNode.hasFocus) {

        Future.delayed(
          const Duration(milliseconds: 300),
          () {
            scrollDown();
          },
        );

      }

    });


    markSeen();
  }



  void markSeen() {

    chatService.markChatAsSeen(
      widget.receiverId,
    );

  }



  void scrollDown() {

    if (scrollController.hasClients) {

      scrollController.animateTo(
        0,
        duration:
            const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

    }

  }




  Future<void> sendMessage() async {

    final String message =
        controller.text.trim();


    if (message.isEmpty) return;


    controller.clear();


    await chatService.sendMessage(
      widget.receiverId,
      message,
    );


    scrollDown();

  }





  @override
  void dispose() {

    controller.dispose();

    focusNode.dispose();

    scrollController.dispose();

    super.dispose();

  }



  @override
  Widget build(BuildContext context) {


    final String currentUserId =
        authService.getCurrentuser()!.uid;


    return Scaffold(

      appBar: ChatAppBar(
        receiverId: widget.receiverId,
        receiverEmail: widget.receiverEmail,
      ),


      body: Column(

        children: [


          Expanded(

            child: MessageList(

              receiverId: widget.receiverId,

              scrollController:
                  scrollController,

              roomData: const {},

            ),

          ),



          ChatInput(

            controller: controller,

            focusNode: focusNode,

            onSend: sendMessage,

          ),


        ],

      ),

    );

  }
}