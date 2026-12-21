import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  static final _db = FirebaseFirestore.instance;
  static String get myUid => FirebaseAuth.instance.currentUser!.uid;

  static Stream<QuerySnapshot<Map<String, dynamic>>> users() =>
      _db.collection('users').snapshots();

  static String get myEmail =>
      FirebaseAuth.instance.currentUser!.email!.toLowerCase();

  /// email -> role ('super' / 'admin')
  static Stream<Map<String, String>> admins() =>
      _db.collection('admins').snapshots().map((s) => {
            for (final d in s.docs) d.id: '${d.data()['role'] ?? 'admin'}'
          });

  static Future<void> setBlocked(String uid, bool value) =>
      _db.doc('users/$uid').update({'blocked': value});

  static Future<void> addAdmin(String email) =>
      _db.doc('admins/${email.trim().toLowerCase()}').set({
        'role': 'admin',
        'addedBy': myUid,
        'addedAt': FieldValue.serverTimestamp(),
      });

  static Future<void> removeAdmin(String email) =>
      _db.doc('admins/${email.trim().toLowerCase()}').delete();
}
