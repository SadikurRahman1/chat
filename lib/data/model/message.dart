// import 'package:cloud_firestore/cloud_firestore.dart';

// class Message {
//   final String senderID;
//   final String senderEmail;
//   final String receiverId;
//   final String message;
//   final Timestamp timestamp;

//   Message(this.message, this.receiverId, this.senderEmail, this.senderID,
//       this.timestamp);

//   Map<String, dynamic> toMap() {
//     return {
//       "senderId": senderID,
//       "senderEmail": senderEmail,
//       "receiverId": receiverId,
//       "message": message,
//       "timeStamp": timestamp,
//     };
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String senderID;
  final String senderEmail;
  final String receiverId;
  final String message;
  final Timestamp timestamp;

  // Future use
  final bool isDeleted;
  final Timestamp? editedAt;

  Message(
    this.message,
    this.receiverId,
    this.senderEmail,
    this.senderID,
    this.timestamp, {
    this.isDeleted = false,
    this.editedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "senderId": senderID,
      "senderEmail": senderEmail,
      "receiverId": receiverId,
      "message": message,
      "timeStamp": timestamp,
      "isDeleted": isDeleted,
      "editedAt": editedAt,
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      map["message"] ?? "",
      map["receiverId"] ?? "",
      map["senderEmail"] ?? "",
      map["senderId"] ?? "",
      map["timeStamp"] ?? Timestamp.now(),
      isDeleted: map["isDeleted"] ?? false,
      editedAt: map["editedAt"],
    );
  }
}
