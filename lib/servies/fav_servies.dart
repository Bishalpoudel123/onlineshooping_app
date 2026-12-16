import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavService {
  static DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance
          .doc('users/${FirebaseAuth.instance.currentUser!.uid}');

  static Stream<Set<String>> watch() => _doc
      .snapshots()
      .map((d) => Set<String>.from(d.data()?['favorites'] ?? []));

  static Future<void> toggle(String name, bool isFav) => _doc.set({
        'favorites': isFav
            ? FieldValue.arrayRemove([name])
            : FieldValue.arrayUnion([name])
      }, SetOptions(merge: true));
}
