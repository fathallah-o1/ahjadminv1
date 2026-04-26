import 'package:get/get.dart';
import '../../../core/api/api_service.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/ui.dart';
import '../data/property_type_model.dart';

class TypesController extends GetxController {
  final ApiService _api = Get.find();

  final loading = false.obs;
  final items = <PropertyTypeModel>[].obs;

  @override
  void onInit() {
    fetchTypes();
    super.onInit();
  }

  Future<void> fetchTypes() async {
    try {
      loading.value = true;
      final res = await _api.dio.get(Endpoints.types);
      final data = res.data is Map ? res.data as Map : {};
      final list = (data['items'] ?? data['data'] ?? data['types'] ?? []) as List? ?? [];
      items.value = list.map((e) => PropertyTypeModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      appSnack('تعذر جلب الأنواع');
    } finally {
      loading.value = false;
    }
  }

  Future<void> createType({required String name, required String slug}) async {
    try {
      loading.value = true;
      await _api.dio.post(Endpoints.types, data: {'name': name, 'slug': slug});
      appSnack('تمت الإضافة', ok: true);
      await fetchTypes();
    } catch (e) {
      appSnack('فشل إضافة النوع');
    } finally {
      loading.value = false;
    }
  }

  Future<void> updateType(int id, {required String name, required String slug}) async {
    try {
      loading.value = true;
      await _api.dio.put('${Endpoints.types}?id=$id', data: {'name': name, 'slug': slug});

      appSnack('تم التعديل', ok: true);
      await fetchTypes();
    } catch (e) {
      appSnack('فشل تعديل النوع');
    } finally {
      loading.value = false;
    }
  }

  Future<void> toggleType(int id) async {
    try {
      await _api.dio.patch('${Endpoints.types}?id=$id');

      await fetchTypes();
    } catch (e) {
      appSnack('فشل تغيير الحالة');
    }
  }
}
