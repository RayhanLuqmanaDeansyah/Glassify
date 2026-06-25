import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/recommendation_service.dart';

// 1. Definisikan Service Provider
final recommendationServiceProvider = Provider<RecommendationService>((ref) {
  return RecommendationService();
});

// 2. Definisikan FutureProvider dinamis yang akan dipanggil berdasarkan faceShapeId
final recommendationFetchProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, faceShapeId) async {
  final service = ref.read(recommendationServiceProvider);
  return service.fetchFaceShapeAndGlasses(faceShapeId);
});
