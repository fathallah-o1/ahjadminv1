import 'package:get/get.dart';
import '../../../core/api/api_service.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/ui.dart';
import '../data/amenity_model.dart';

class AmenitiesController extends GetxController {
  final ApiService _api = Get.find();

  final loading = false.obs;
  final items = <AmenityModel>[].obs;

  @override
  void onInit() {
    fetchAmenities();
    super.onInit();
  }

  Future<void> fetchAmenities() async {
    try {
      loading.value = true;
      final res = await _api.dio.get(Endpoints.amenities);
      final data = res.data is Map ? res.data as Map : {};
      final list = (data['items'] ?? data['data'] ?? []) as List? ?? [];
      items.value = list.map((e) => AmenityModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      appSnack('تعذر جلب المميزات');
    } finally {
      loading.value = false;
    }
  }

  Future<void> createAmenity({required String name, required String slug, String? icon}) async {
    try {
      loading.value = true;
      await _api.dio.post(Endpoints.amenities, data: {'name': name, 'slug': slug, 'icon': icon ?? ''});
      appSnack('تمت الإضافة', ok: true);
      await fetchAmenities();
    } catch (_) {
      appSnack('فشل إضافة الميزة');
    } finally {
      loading.value = false;
    }
  }

  Future<void> updateAmenity(int id, {required String name, required String slug, String? icon}) async {
    try {
      loading.value = true;
      await _api.dio.put('${Endpoints.amenities}?id=$id', data: {'name': name, 'slug': slug, 'icon': icon ?? ''});
      appSnack('تم التعديل', ok: true);
      await fetchAmenities();
    } catch (_) {
      appSnack('فشل تعديل الميزة');
    } finally {
      loading.value = false;
    }
  }

  Future<void> toggleAmenity(int id) async {
    try {
      await _api.dio.patch('${Endpoints.amenities}?id=$id');
      await fetchAmenities();
    } catch (_) {
      appSnack('فشل تغيير الحالة');
    }
  }
}
