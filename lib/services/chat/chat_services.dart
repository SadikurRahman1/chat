import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:minimal_messenger/data/model/message.dart';

class ChatService {
  final FirebaseFirestore database;
  final FirebaseAuth _auth;

  ChatService(this._auth, this.database);

  Stream<List<Map<String, dynamic>>> getuserStream() {
    return database.collection('Users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final user = doc.data();
        return user;
      }).toList();
    });
  }

  String getChatRoomId(String userID, String otherUserID) {
    final List<String> ids = [userID, otherUserID];
    ids.sort();
    return ids.join("_");
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getChatRooms() {
    return database.collection('chat_rooms').snapshots();
  }

  Future<void> markChatAsSeen(String otherUserID) async {
    final String? currentUserID = _auth.currentUser?.uid;
    if (currentUserID == null) return;

    await database.collection('chat_rooms').doc(getChatRoomId(currentUserID, otherUserID)).set(
      {
        'lastSeenBy': FieldValue.arrayUnion([currentUserID]),
        'seenAt.$currentUserID': Timestamp.now(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> sendMessage(String receiverID, message) async {
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email!;
    final Timestamp timeStamp = Timestamp.now();

    Message newMessage = Message(
      message,
      receiverID,
      currentUserEmail,
      currentUserID,
      timeStamp,
    );

    final String chatRoomId = getChatRoomId(currentUserID, receiverID);

    await database.collection("chat_rooms").doc(chatRoomId).set(
      {
        'participants': [currentUserID, receiverID],
        'lastMessage': message,
        'lastMessageTime': timeStamp,
        'lastSenderId': currentUserID,
        'lastSeenBy': [currentUserID],
        'seenAt.$currentUserID': timeStamp,
      },
      SetOptions(merge: true),
    );

    await database
        .collection("chat_rooms")
        .doc(chatRoomId)
        .collection("message")
        .add(
          newMessage.toMap(),
        );
  }

  Stream<QuerySnapshot> getMessage(String userID, otherUserID) {
    String chatRoomID = getChatRoomId(userID, otherUserID);

    return database
        .collection('chat_rooms')
        .doc(chatRoomID)
        .collection("message")
        .orderBy("timeStamp", descending: false)
        .snapshots();
  }
}
