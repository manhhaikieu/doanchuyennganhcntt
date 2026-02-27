import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tour.dart';
import '../services/api_result.dart';
import '../services/repository_base.dart';

abstract class TourRepository {
  Future<ApiResult<List<Tour>>> hot({int limit});
  Future<ApiResult<List<Tour>>> dayTours({int limit});
  Future<ApiResult<Tour?>> detail(String id);
}

class FirestoreTourRepository extends RepositoryBase<Tour>
    implements TourRepository {
  FirestoreTourRepository(FirebaseFirestore firestore)
    : super(firestore, 'tours');

  @override
  Tour mapFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Tour.fromMap(doc.id, doc.data() ?? {});

  @override
  Future<ApiResult<List<Tour>>> dayTours({int limit = 10}) async {
    try {
      final snap = await firestore
          .collection(collectionPath)
          .where('type', isEqualTo: 'day')
          .limit(limit)
          .get();
      final items = snap.docs
          .map((d) => Tour.fromMap(d.id, d.data()))
          .toList(growable: false);
      return ApiResult.ok(items);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<List<Tour>>> hot({int limit = 10}) async {
    try {
      final snap = await firestore
          .collection(collectionPath)
          .orderBy('popularity', descending: true)
          .limit(limit)
          .get();
      final items = snap.docs
          .map((d) => Tour.fromMap(d.id, d.data()))
          .toList(growable: false);
      return ApiResult.ok(items);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  @override
  Future<ApiResult<Tour?>> detail(String id) async {
    try {
      final doc = await firestore.collection(collectionPath).doc(id).get();
      if (!doc.exists) return ApiResult.err('not_found');
      return ApiResult.ok(Tour.fromMap(doc.id, doc.data() ?? {}));
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }
}

class MockTourRepository implements TourRepository {
  final List<Tour> _hot = const [
    Tour(
      id: 't1',
      title:
          'Tour Miền Bắc 5N4Đ: HCM - Hà Nội - Hạ Long - Tràng An - Ninh Bình - Tam Chúc - Sapa',
      image:
          'https://images.unsplash.com/photo-1533460004989-cef01064af7e?w=1200',
      priceText: 'đ 22.250.000',
      rating: 4.6,
      reviews: 620,
    ),
    Tour(
      id: 't2',
      title: 'Tour Miền Bắc 3N2Đ: Hà Nội - Hạ Long - Tràng An',
      image:
          'https://images.unsplash.com/photo-1541417904950-b855846fe074?w=1200',
      priceText: 'đ 15.250.000',
      rating: 4.5,
      reviews: 200,
    ),
  ];

  final List<Tour> _day = const [
    Tour(
      id: 'd1',
      title: 'Tour ngày tham quan Vịnh Hạ Long',
      image:
          'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
      priceText: 'đ 1.150.000',
      rating: 4.6,
      reviews: 200,
    ),
    Tour(
      id: 'd2',
      title: 'Tour ngày tham quan nội thành Hà Nội',
      image:
          'https://images.unsplash.com/photo-1487730116645-74489c95b41b?w=800',
      priceText: 'đ 550.000',
      rating: 4.5,
      reviews: 120,
    ),
  ];

  @override
  Future<ApiResult<List<Tour>>> dayTours({int limit = 10}) async =>
      ApiResult.ok(_day.take(limit).toList());

  @override
  Future<ApiResult<Tour?>> detail(String id) async => ApiResult.ok(
    _hot
        .cast<Tour>()
        .followedBy(_day)
        .firstWhere(
          (t) => t.id == id,
          orElse: () => const Tour(
            id: 'na',
            title: 'N/A',
            image: '',
            priceText: '',
            rating: 0,
            reviews: 0,
          ),
        ),
  );

  @override
  Future<ApiResult<List<Tour>>> hot({int limit = 10}) async =>
      ApiResult.ok(_hot.take(limit).toList());
}
