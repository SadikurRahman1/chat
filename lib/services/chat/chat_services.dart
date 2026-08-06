import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:minimal_messenger/data/model/message.dart';

class ChatService {
  final FirebaseFirestore database;
  final FirebaseAuth _auth;

  ChatService(this._auth, this.database);

  Stream<List<Map<String, dynamic>>> getuserStream() {
    return database.collection('Users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  String getChatRoomId(String userID, String otherUserID) {
    final ids = [userID, otherUserID]..sort();
    return ids.join("_");
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getChatRooms() {
    return database.collection("chat_rooms").snapshots();
  }

  Future<void> sendMessage(String receiverID, String message) async {
    final currentUser = _auth.currentUser!;
    final currentUserID = currentUser.uid;
    final currentUserEmail = currentUser.email!;
    final timeStamp = Timestamp.now();

    final newMessage = Message(
      message,
      receiverID,
      currentUserEmail,
      currentUserID,
      timeStamp,
    );

    final chatRoomId = getChatRoomId(currentUserID, receiverID);
    final chatRoomRef = database.collection("chat_rooms").doc(chatRoomId);

    final room = await chatRoomRef.get();

    if (!room.exists) {
      await chatRoomRef.set({
        "participants": [currentUserID, receiverID],
        "lastMessage": message,
        "lastMessageTime": timeStamp,
        "lastSenderId": currentUserID,

        "seenAt": {
          currentUserID: timeStamp,
          receiverID: null,
        },

        "unreadCount": {
          currentUserID: 0,
          receiverID: 1,
        }
      });
    } else {
      await chatRoomRef.update({
        "lastMessage": message,
        "lastMessageTime": timeStamp,
        "lastSenderId": currentUserID,

        "seenAt.$currentUserID": timeStamp,
        "seenAt.$receiverID": null,

        "unreadCount.$currentUserID": 0,
        "unreadCount.$receiverID": FieldValue.increment(1),
      });
    }

    await chatRoomRef.collection("message").add(newMessage.toMap());
  }

  Future<void> markChatAsSeen(String otherUserID) async {
    final currentUserID = _auth.currentUser?.uid;

    if (currentUserID == null) return;

    final chatRoomId = getChatRoomId(currentUserID, otherUserID);

    await database.collection("chat_rooms").doc(chatRoomId).update({
      "seenAt.$currentUserID": Timestamp.now(),
      "unreadCount.$currentUserID": 0,
    });
  }

  Stream<QuerySnapshot> getMessage(String userID, String otherUserID) {
    final chatRoomId = getChatRoomId(userID, otherUserID);

    return database
        .collection("chat_rooms")
        .doc(chatRoomId)
        .collection("message")
        .orderBy("timeStamp")
        .snapshots();
  }
}