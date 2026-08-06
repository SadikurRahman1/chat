// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:minimal_messenger/DI/service_locator.dart';
// import 'package:minimal_messenger/services/auth/auth_service.dart';
// import 'package:minimal_messenger/widgets/chat_bubble.dart';

// class MessageItem extends StatelessWidget {
//   MessageItem({
//     super.key,
//     required this.docs,
//     required this.index,
//     required this.roomData,
//   });

//   final List<QueryDocumentSnapshot> docs;
//   final int index;
//   final Map<String, dynamic> roomData;

//   final AuthServices authService = locator.get();

//   String _formatTime(DateTime dateTime) {
//     final int hour = dateTime.hour;
//     final int minute = dateTime.minute;
//     final String period = hour >= 12 ? "PM" : "AM";
//     final int displayHour = hour % 12 == 0 ? 12 : hour % 12;

//     return "$displayHour:${minute.toString().padLeft(2, '0')} $period";
//   }

//   String _formatSeparator(DateTime date) {
//     const months = [
//       "JAN",
//       "FEB",
//       "MAR",
//       "APR",
//       "MAY",
//       "JUN",
//       "JUL",
//       "AUG",
//       "SEP",
//       "OCT",
//       "NOV",
//       "DEC",
//     ];

//     return "${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} AT ${_formatTime(date)}";
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currentUserId = authService.getCurrentuser()!.uid;

//     final data = docs[index].data() as Map<String, dynamic>;

//     final timestamp = data["timeStamp"] as Timestamp?;
//     if (timestamp == null) return const SizedBox();

//     final currentDate = timestamp.toDate();

//     bool showSeparator = false;

//     if (index == docs.length - 1) {
//       showSeparator = true;
//     } else {
//       final nextData = docs[index + 1].data() as Map<String, dynamic>;

//       final nextTimestamp = nextData["timeStamp"] as Timestamp?;

//       if (nextTimestamp != null) {
//         final nextDate = nextTimestamp.toDate();

//         if (currentDate.difference(nextDate).inMinutes.abs() > 1) {
//           showSeparator = true;
//         }
//       }
//     }

//     final Map<String, dynamic> seenMap =
//         roomData["seenAt"] is Map
//             ? Map<String, dynamic>.from(roomData["seenAt"])
//             : {};

//     final receiverId = data["receiverId"];

//     final Timestamp? receiverSeenAt =
//         seenMap[receiverId] as Timestamp?;

//     bool showSeen = false;

//     if (data["senderId"] == currentUserId &&
//         receiverSeenAt != null &&
//         !receiverSeenAt.toDate().isBefore(currentDate)) {
//       showSeen = true;
//     }

//     return Column(
      
//       children: [
//         if (showSeparator)
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 18),
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.secondary,
//                   borderRadius: BorderRadius.circular(50),
//                 ),
//                 child: Text(
//                   _formatSeparator(currentDate),
//                   style: TextStyle(
//                     fontSize: 12,
//                     color:
//                         Theme.of(context).colorScheme.inversePrimary,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ),

//         Align(
//           alignment: data["senderId"] == currentUserId
//               ? Alignment.centerRight
//               : Alignment.centerLeft,
//           child: 
//           Column(
            
//             crossAxisAlignment:
//                 data["senderId"] == currentUserId
//                     ? CrossAxisAlignment.end
//                     : CrossAxisAlignment.start,
//             children: [
//               ChatBubble(
//                 isCurrentUser:
//                     data["senderId"] == currentUserId,
//                 message: data["message"],
//               ),

//               if (showSeen)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 3),
//                   child: Text(
//                     "Seen",
//                     style: TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                       color: Theme.of(context).colorScheme.primary,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:minimal_messenger/DI/service_locator.dart';
import 'package:minimal_messenger/services/auth/auth_service.dart';
import 'package:minimal_messenger/widgets/chat_bubble.dart';

class MessageItem extends StatelessWidget {
  MessageItem({
    super.key,
    required this.docs,
    required this.index,
    required this.roomData,
  });

  final List<QueryDocumentSnapshot> docs;
  final int index;
  final Map<String, dynamic> roomData;

  final AuthServices authService = locator.get();


  String _formatTime(DateTime dateTime) {
    final int hour = dateTime.hour;
    final int minute = dateTime.minute;

    final String period = hour >= 12 ? "PM" : "AM";

    final int displayHour =
        hour % 12 == 0 ? 12 : hour % 12;

    return "$displayHour:${minute.toString().padLeft(2, '0')} $period";
  }


  String _formatSeparator(DateTime date) {
    const months = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC",
    ];

    return "${date.day.toString().padLeft(2, '0')} "
        "${months[date.month - 1]} AT ${_formatTime(date)}";
  }



  @override
  Widget build(BuildContext context) {

    final currentUserId =
        authService.getCurrentuser()!.uid;


    final data =
        docs[index].data() as Map<String, dynamic>;


    final Timestamp? timestamp =
        data["timeStamp"] as Timestamp?;


    if (timestamp == null) {
      return const SizedBox();
    }


    final DateTime currentDate =
        timestamp.toDate();



    // Date separator
    bool showSeparator = false;


    if (index ==0) {

      showSeparator = true;

    } else {

      final nextData =
          docs[index - 1].data()
              as Map<String, dynamic>;


      final Timestamp? nextTimestamp =
          nextData["timeStamp"] as Timestamp?;


      if (nextTimestamp != null) {

        final nextDate =
            nextTimestamp.toDate();


        if (currentDate
                .difference(nextDate)
                .inMinutes
                .abs() >
            1) {

          showSeparator = true;

        }
      }
    }




    // Seen
    final Map<String, dynamic> seenMap =
        roomData["seenAt"] is Map
            ? Map<String, dynamic>.from(
                roomData["seenAt"],
              )
            : {};


    final String receiverId =
        data["receiverId"] ?? "";


    final Timestamp? receiverSeenAt =
        seenMap[receiverId] as Timestamp?;



    final bool showSeen =
        data["senderId"] == currentUserId &&
        receiverSeenAt != null &&
        !receiverSeenAt
            .toDate()
            .isBefore(currentDate);



    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [


        // Date separator আগে
        if (showSeparator)
          Padding(
            padding:
                const EdgeInsets.symmetric(
              vertical: 12,
            ),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .secondary,
                  borderRadius:
                      BorderRadius.circular(50),
                ),
                child: Text(
                  _formatSeparator(currentDate),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w600,
                    color:
                        Theme.of(context)
                            .colorScheme
                            .inversePrimary,
                  ),
                ),
              ),
            ),
          ),



        Align(
          alignment:
              data["senderId"] == currentUserId
                  ? Alignment.centerRight
                  : Alignment.centerLeft,

          child: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment:
                data["senderId"] == currentUserId
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,

            children: [

              ChatBubble(
                isCurrentUser:
                    data["senderId"] ==
                        currentUserId,

                message:
                    data["message"] ?? "",
              ),



              if (showSeen)
                Padding(
                  padding:
                      const EdgeInsets.only(
                    top: 3,
                  ),
                  child: Text(
                    "Seen",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w600,
                      color:
                          Theme.of(context)
                              .colorScheme
                              .primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}