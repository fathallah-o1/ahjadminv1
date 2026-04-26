import 'package:get/get.dart';

import '../../../core/api/api_service.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/ui.dart';

import '../../types/data/property_type_model.dart';
import '../../amenities/data/amenity_model.dart';

class TypeAmenitiesController extends GetxController {
  final ApiService _api = Get.find();

  final loading = false.obs;

  final types = <PropertyTypeModel>[].obs;
  final amenities = <AmenityModel>[].obs;

  final selectedTypeId = 0.obs;

  // ✅ المميزات المفعّلة
  final selectedAmenityIds = <int>{}.obs;

  // ✅ required لكل amenity_id (فقط للمفعّلة عادة)
  final requiredMap = <int, bool>{}.obs;

  @override
  void onInit() {
    initLoad();
    super.onInit();
  }

  Future<void> initLoad() async {
    await Future.wait([fetchTypes(), fetchAmenities()]);
    if (types.isNotEmpty) {
      await selectType(types.first.id);
    }
  }

  Future<void> fetchTypes() async {
    try {
      final res = await _api.dio.get(Endpoints.types);
      final data = res.data is Map ? res.data as Map : {};
      final list = (data['items'] ?? data['data'] ?? data['types'] ?? []) as List? ?? [];
      types.value = list.map((e) => PropertyTypeModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      appSnack('تعذر جلب الأنواع');
    }
  }

  Future<void> fetchAmenities() async {
    try {
      final res = await _api.dio.get(Endpoints.amenities);
      final data = res.data is Map ? res.data as Map : {};
      final list = (data['items'] ?? data['data'] ?? []) as List? ?? [];
      amenities.value = list.map((e) => AmenityModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      appSnack('تعذر جلب المميزات');
    }
  }

  Future<void> selectType(int typeId) async {
    selectedTypeId.value = typeId;
    await fetchTypeAmenities(typeId);
  }

  Future<void> fetchTypeAmenities(int typeId) async {
    try {
      loading.value = true;

      final res = await _api.dio.get('${Endpoints.typeAmenities}?type_id=$typeId');
      final data = res.data is Map ? res.data as Map : {};
      final items = (data['items'] ?? []) as List? ?? [];

      final set = <int>{};
      final req = <int, bool>{};

      for (final e in items) {
        final m = Map<String, dynamic>.from(e as Map);
        final id = int.tryParse('${m['amenity_id']}') ?? 0;
        if (id <= 0) continue;
        set.add(id);
        req[id] = (m['is_required'] == true) || ('${m['is_required']}' == '1');
      }

      selectedAmenityIds.value = set;
      requiredMap.value = req;
    } catch (_) {
      appSnack('تعذر جلب ربط المميزات');
    } finally {
      loading.value = false;
    }
  }

  void toggleAmenity(int amenityId, bool enabled) {
    final set = selectedAmenityIds.toSet();
    final req = Map<int, bool>.from(requiredMap);

    if (enabled) {
      set.add(amenityId);
      req.putIfAbsent(amenityId, () => false); // افتراضي غير إجباري
    } else {
      set.remove(amenityId);
      req.remove(amenityId); // لو مش مفعّلة نحذف required
    }

    selectedAmenityIds.value = set;
    requiredMap.value = req;
  }

  void setRequired(int amenityId, bool required) {
    if (!selectedAmenityIds.contains(amenityId)) return; // ما ينفع required لو مش مفعّلة
    final req = Map<int, bool>.from(requiredMap);
    req[amenityId] = required;
    requiredMap.value = req;
  }

  Future<void> save() async {
    final typeId = selectedTypeId.value;
    if (typeId <= 0) {
      appSnack('اختر نوع أولاً');
      return;
    }

    try {
      loading.value = true;

      final items = selectedAmenityIds.map((id) {
        return {
          'amenity_id': id,
          'is_required': requiredMap[id] == true,
        };
      }).toList();

      await _api.dio.put(
        '${Endpoints.typeAmenities}?type_id=$typeId',
        data: {'items': items},
      );

      appSnack('تم حفظ الربط', ok: true);
    } catch (_) {
      appSnack('فشل حفظ الربط');
    } finally {
      loading.value = false;
    }
  }
}
