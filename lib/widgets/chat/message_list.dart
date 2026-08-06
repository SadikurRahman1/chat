import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:minimal_messenger/DI/service_locator.dart';
import 'package:minimal_messenger/services/auth/auth_service.dart';
import 'package:minimal_messenger/services/chat/chat_services.dart';
import 'package:minimal_messenger/widgets/chat/message_item.dart';

class MessageList extends StatelessWidget {
  MessageList({
    super.key,
    required this.receiverId,
    required this.scrollController,
    required this.roomData,
  });

  final String receiverId;
  final ScrollController scrollController;
  final Map<String, dynamic> roomData;

  final ChatService chatService = locator.get();
  final AuthServices authService = locator.get();

  @override
  Widget build(BuildContext context) {
    final String currentUserId = authService.getCurrentuser()!.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: chatService.getMessage(currentUserId, receiverId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text("Something went wrong"),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SpinKitWanderingCubes(
              color: Colors.blue,
              size: 30,
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        });

return ListView.builder(
  controller: scrollController,
  reverse: true,
  padding: const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 12,
  ),
  itemCount: docs.length,
  itemBuilder: (context, index) {

    final reversedIndex = docs.length - 1 - index;

    return MessageItem(
      docs: docs,
      index: reversedIndex,
      roomData: roomData,
    );
  },
);
        // return ListView.builder(
        //   controller: scrollController,
        //   reverse: true,
        //   padding: const EdgeInsets.symmetric(
        //     horizontal: 12,
        //     vertical: 12,
        //   ),
        //   itemCount: docs.length,
        //   itemBuilder: (context, index) {
        //     return MessageItem(
        //       docs: docs,
        //       index: index,
        //       roomData: roomData,
        //     );
        //   },
        // );
      },
    );
  }
}