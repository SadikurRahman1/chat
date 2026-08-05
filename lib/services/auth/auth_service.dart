import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthServices {
  final FirebaseAuth user;
  final FirebaseFirestore _database;

  AuthServices(this._database, this.user);

  User? getCurrentuser() {
    return user.currentUser;
  }

  Future<UserCredential> signIn(String email, String password) async {
    try {
      final UserCredential userCredential = await user
          .signInWithEmailAndPassword(email: email, password: password);
      _database
          .collection("Users")
          .doc(
            userCredential.user!.uid,
          )
          .set(
        {
          "uid": userCredential.user!.uid,
          "email": email,
          "name": userCredential.user!.displayName ?? "",
          "active": true,
          "lastActiveAt": null,
        },
        SetOptions(merge: true),
      );
      return userCredential;
    // } on FirebaseAuthException catch (ex) {
    //   throw Exception(ex.message);
    }catch (e) {
      print('Error:============== $e'); // Console-এ আসল error দেখাবে
    rethrow;
  }
  }

  Future<void> signOut() async {
    final currentUser = user.currentUser;
    if (currentUser != null) {
      await _database.collection('Users').doc(currentUser.uid).set(
        {
          'active': false,
          'lastActiveAt': Timestamp.now(),
        },
        SetOptions(merge: true),
      );
    }
    await user.signOut();
  }

  Future<UserCredential> signUp(String name, String email, String password) async {
    try {
      final UserCredential userCredential = await user
          .createUserWithEmailAndPassword(email: email, password: password);
      await userCredential.user?.updateDisplayName(name);
      _database
          .collection("Users")
          .doc(
            userCredential.user!.uid,
          )
          .set(
        {
          "uid": userCredential.user!.uid,
          "name": name,
          "email": email,
          "photoUrl": "",
          "bio": "",
          "phone": "",
          "active": true,
          "lastActiveAt": null,
        },
      );

      return userCredential;
    // } on FirebaseAuthException catch (ex) {
    //   throw Exception(ex.message);
    }
    catch (e) {
      print('Error:============== $e'); // Console-এ আসল error দেখাবে
    rethrow;
  }
  }
}
