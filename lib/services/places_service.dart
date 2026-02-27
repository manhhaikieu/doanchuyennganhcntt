import 'package:cloud_firestore/cloud_firestore.dart';

class PlacesService {
  final _col = FirebaseFirestore.instance.collection('places');

  Future<List<Map<String, dynamic>>> query({
    String? keyword,
    String? category,
    double? minPrice,
    double? maxPrice,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    Query<Map<String, dynamic>> q = _col.withConverter<Map<String, dynamic>>(
      fromFirestore: (snap, _) => snap.data() ?? <String, dynamic>{},
      toFirestore: (value, _) => value,
    );

    if (category != null && category.isNotEmpty) {
      q = q.where('category', isEqualTo: category);
    }
    if (keyword != null && keyword.trim().isNotEmpty) {
      final k = keyword.trim();
      q = q
          .where('name', isGreaterThanOrEqualTo: k)
          .where('name', isLessThan: k + '\uf8ff');
    }
    // TODO: add price fields in documents then enable filters
    q = q.limit(limit);
    if (startAfter != null) {
      q = q.startAfterDocument(startAfter);
    }
    final snap = await q.get();
    return snap.docs.map((d) {
      final data = d.data();
      return {'id': d.id, ...data};
    }).toList();
  }
}
