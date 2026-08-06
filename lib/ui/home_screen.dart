import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:minimal_messenger/DI/service_locator.dart';
import 'package:minimal_messenger/services/auth/auth_service.dart';
import 'package:minimal_messenger/services/chat/chat_services.dart';
import 'package:minimal_messenger/ui/chat_screen.dart';
import 'package:minimal_messenger/widgets/my_drawer.dart';
import 'package:minimal_messenger/widgets/usertile.dart';

final ChatService _chatService = locator.get();
final AuthServices _authServices = locator.get();

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const MyDrawer(),
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Messenger"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search people',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(child: BuildUserList(searchQuery: searchQuery)),
        ],
      ),
    );
  }
}

class BuildUserList extends StatelessWidget {
  const BuildUserList({super.key, required this.searchQuery});

  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _chatService.getuserStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error",
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 20.0,
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Loading",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(width: 5),
                SpinKitWanderingCubes(
                  color: Theme.of(context).colorScheme.primary,
                  size: 30.0,
                ),
              ],
            ),
          );
        }
        final currentUserId = _authServices.getCurrentuser()!.uid;
        final users = (snapshot.data ?? [])
            .where((user) => user['uid'] != currentUserId)
            .where((user) {
              if (searchQuery.isEmpty) return true;
              final name = (user['name'] ?? '').toString().toLowerCase();
              final email = (user['email'] ?? '').toString().toLowerCase();
              return name.contains(searchQuery) || email.contains(searchQuery);
            })
            .toList();
        if (users.isEmpty) {
          return Center(
            child: Text(
              'No user found',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 18,
              ),
            ),
          );
        }
        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            return BuilduserStreamList(userData: users[index]);
          },
        );
      },
    );
  }
}

class BuilduserStreamList extends StatelessWidget {
  const BuilduserStreamList({super.key, required this.userData});
  final Map<String, dynamic> userData;

  @override
  Widget build(BuildContext context) {
    final String currentUserId = _authServices.getCurrentuser()!.uid;
    if (userData['uid'] == currentUserId) {
      return const SizedBox.shrink();
    }

    final String otherUserId = userData['uid']?.toString() ?? '';
    final String chatRoomId = _chatService.getChatRoomId(
      currentUserId,
      otherUserId,
    );

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('chat_rooms')
          .doc(chatRoomId)
          .snapshots(),
      builder: (context, roomSnapshot) {
        final roomData = roomSnapshot.data?.data() ?? const <String, dynamic>{};
        final String name =
            (userData['name'] ?? '').toString().trim().isNotEmpty
            ? userData['name'].toString()
            : userData['email'].toString();
        final String imageUrl = userData['photoUrl']?.toString() ?? '';
        final bool isActive = userData['active'] == true;
        final String lastMessage = (roomData['lastMessage'] ?? '').toString();
        final String lastSenderId = (roomData['lastSenderId'] ?? '').toString();
        final Timestamp? lastMessageTime =
            roomData['lastMessageTime'] as Timestamp?;
        final Map<String, dynamic> seenAtMap = roomData['seenAt'] is Map
            ? roomData['seenAt'] as Map<String, dynamic>
            : const <String, dynamic>{};
        final dynamic seenAtValue =
            seenAtMap[currentUserId] ?? seenAtMap[currentUserId.toString()];
        final Timestamp? seenAt = seenAtValue is Timestamp ? seenAtValue : null;
        final bool isLastMessageUnread =
            lastMessage.isNotEmpty &&
            lastMessageTime != null &&
            lastSenderId.isNotEmpty &&
            lastSenderId != currentUserId &&
            (seenAt == null ||
                lastMessageTime.toDate().isAfter(seenAt.toDate()));

        final Map<String, dynamic> unreadMap = roomData['unreadCount'] is Map
            ? Map<String, dynamic>.from(roomData['unreadCount'])
            : {};

        final int unreadCount = unreadMap[currentUserId] ?? 0;
        bool isSender = lastSenderId == currentUserId;
// i send recever naki sender 
        return UserTile(
          name: name,
          lastMessage: lastMessage,
          imageUrl: imageUrl,
          timestamp: lastMessageTime,
          isActive: isActive,
          isLastMessageUnread: isLastMessageUnread,
          unreadCount: unreadCount,
          isSender: isSender,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ChatScreen(receiverEmail: name, receiverId: otherUserId),
              ),
            );
          },
        );
      },
    );
  }
}
