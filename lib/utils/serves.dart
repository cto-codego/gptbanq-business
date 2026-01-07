// import 'dart:convert';
//
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class Userstates {
//   String? user;
//   String? message;
//
//   Future getuserstatus() async {
//     final state = await FirebaseFirestore.instance.collection('App').get();
//
//     debugPrint(await state);
//     for (var item in state.docs) {
//       user = item.data()['status'];
//       message = item.data()['message'];
//     }
//
//     debugPrint("object $user");
//     debugPrint("object $message");
//   }
// }
