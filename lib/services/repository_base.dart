import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic wrapper to simplify Firestore + future SQL/other backends.
/// Provides minimal CRUD helpers and consistent error mapping.
abstract class RepositoryBase<T> {
  final FirebaseFirestore firestore;
  final String collectionPath;

  const RepositoryBase(this.firestore, this.collectionPath);

  CollectionReference<Map<String, dynamic>> get _col =>
      firestore.collection(collectionPath);

  Future<List<T>> getAll({int? limit}) async {
    final snap = await _col.limit(limit ?? 50).get();
    return snap.docs.map(mapFromDoc).toList();
  }

  Future<T?> getById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return mapFromDoc(doc);
  }

  Future<String> create(Map<String, dynamic> data) async {
    final doc = await _col.add(data);
    return doc.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }

  /// Convert a Firestore snapshot to model T.
  T mapFromDoc(DocumentSnapshot<Map<String, dynamic>> doc);
}
