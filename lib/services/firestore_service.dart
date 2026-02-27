import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _db.collection(name);

  Future<DocumentReference<Map<String, dynamic>>> add(
    String collectionName,
    Map<String, dynamic> data,
  ) {
    return collection(collectionName).add(data);
  }

  Future<void> set(
    String collectionName,
    String id,
    Map<String, dynamic> data,
  ) {
    return collection(collectionName).doc(id).set(data);
  }

  Future<void> delete(String collectionName, String id) {
    return collection(collectionName).doc(id).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCollection(
    String collectionName,
  ) {
    return collection(collectionName).snapshots();
  }
}
