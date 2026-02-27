import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lodging.dart';
import '../services/api_result.dart';
import '../services/repository_base.dart';

abstract class LodgingRepository {
  Future<ApiResult<List<Lodging>>> search({
    required String city,
    int limit,
    String? category,
  });
  Future<ApiResult<Lodging?>> detail(String id);
}

class FirestoreLodgingRepository extends RepositoryBase<Lodging>
    implements LodgingRepository {
  FirestoreLodgingRepository(FirebaseFirestore firestore)
    : super(firestore, 'lodgings');

  @override
  Lodging mapFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Lodging.fromMap(doc.id, doc.data() ?? {});

  @override
  Future<ApiResult<Lodging?>> detail(String id) async {
    try {
      final doc = await firestore.collection(collectionPath).doc(id).get();
      if (!doc.exists) return ApiResult.err('not_found');
      return ApiResult.ok(Lodging.fromMap(doc.id, doc.data() ?? {}));
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<Lodging>>> search({
    required String city,
    int limit = 20,
    String? category,
  }) async {
    try {
      var q = firestore
          .collection(collectionPath)
          .where('city', isEqualTo: city);
      if (category != null && category.isNotEmpty) {
        q = q.where('category', isEqualTo: category);
      }
      final snap = await q.limit(limit).get();
      final items = snap.docs
          .map((d) => Lodging.fromMap(d.id, d.data()))
          .toList(growable: false);
      return ApiResult.ok(items);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }
}

class MockLodgingRepository implements LodgingRepository {
  final List<Lodging> _list = const [
    Lodging(
      id: 'h1',
      title: 'Khách sạn Delica Hà Nội',
      image: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800',
      rating: 4.5,
      bookedLabel: '1K+',
      priceText: 'đ 772.775',
      oldPriceText: 'đ 880.429',
      location: 'Trung tâm thành phố',
      description: 'Khách sạn Delica Hà Nội ở Phố Cổ...',
    ),
    Lodging(
      id: 'h2',
      title: 'SOJO Hotel Ga Hanoi',
      image:
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      rating: 4.7,
      bookedLabel: '800+',
      priceText: 'đ 1.114.397',
      oldPriceText: 'đ 1.300.000',
      location: 'Phòng gia đình',
      description: 'SOJO Hotel Ga Hanoi hiện đại...',
    ),
  ];

  @override
  Future<ApiResult<Lodging?>> detail(String id) async => ApiResult.ok(
    _list.firstWhere((e) => e.id == id, orElse: () => _list.first),
  );

  @override
  Future<ApiResult<List<Lodging>>> search({
    required String city,
    int limit = 20,
    String? category,
  }) async => ApiResult.ok(_list.take(limit).toList());
}
