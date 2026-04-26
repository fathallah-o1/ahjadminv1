import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../core/api/endpoints.dart';
import '../../../core/auth/auth_service.dart';
import '../model/type_search_config.dart';

class AdminTypeItem {
  final String id; // ✅ String (BIGINT)
  final String name;
  final bool isActive;
  final TypeSearchConfig config;

  AdminTypeItem({
    required this.id,
    required this.name,
    required this.isActive,
    required this.config,
  });

  factory AdminTypeItem.fromJson(Map<String, dynamic> j) {
    final cfg = (j['search_config'] is Map<String, dynamic>)
        ? (j['search_config'] as Map<String, dynamic>)
        : null;

    return AdminTypeItem(
      id: (j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      isActive: (j['is_active'].toString() == '1' || j['is_active'] == true),
      config: TypeSearchConfig.fromJson(cfg),
    );
  }
}

// ===================================
// ✅ NEW: Dynamic Filter Row (من DB)
// ===================================
class TypeDynamicFilterRow {
  final int filterId;
  final String keyName;
  final String label;
  final String fieldType;
  final bool isActive;

  // ربط النوع
  final RxBool isEnabled;
  final RxBool isRequired;
  final TextEditingController orderCtrl;

  // optional jsons (للاستخدام لاحقاً)
  final dynamic optionsJson;
  final dynamic defaultJson;
  final dynamic configJson;

  TypeDynamicFilterRow({
    required this.filterId,
    required this.keyName,
    required this.label,
    required this.fieldType,
    required this.isActive,
    required bool enabled,
    required bool requiredFlag,
    required int sortOrder,
    this.optionsJson,
    this.defaultJson,
    this.configJson,
  })  : isEnabled = enabled.obs,
        isRequired = requiredFlag.obs,
        orderCtrl = TextEditingController(text: sortOrder.toString());

  factory TypeDynamicFilterRow.fromJson(Map<String, dynamic> j) {
    return TypeDynamicFilterRow(
      filterId: int.tryParse(j['filter_id'].toString()) ?? 0,
      keyName: (j['key'] ?? '').toString(),
      label: (j['label'] ?? '').toString(),
      fieldType: (j['field_type'] ?? '').toString(),
      isActive: (j['is_active'].toString() == '1' || j['is_active'] == true),
      enabled: (j['is_enabled'].toString() == '1' || j['is_enabled'] == true),
      requiredFlag: (j['is_required'].toString() == '1' || j['is_required'] == true),
      sortOrder: int.tryParse(j['sort_order'].toString()) ?? 0,
      optionsJson: j['options_json'],
      defaultJson: j['default_json'],
      configJson: j['config_json'],
    );
  }

  int get sortOrder {
    final v = int.tryParse(orderCtrl.text.trim());
    return v ?? 0;
  }

  Map<String, dynamic> toUpsertPayload({
    required String typeId,
  }) {
    return {
      'type_id': typeId,
      'filter_id': filterId,
      'is_enabled': isEnabled.value,
      'is_required': isRequired.value,
      'sort_order': sortOrder,
      'config_json': configJson, // حالياً نخليه كما هو/أو null
    };
  }

  void dispose() {
    orderCtrl.dispose();
  }
}

class TypeSearchFilterController extends GetxController {
  final loading = false.obs;
  final saving = false.obs;

  final types = <AdminTypeItem>[].obs;
  final selectedTypeId = RxnString();

  // editable config (Legacy)
  final placeholderCtrl = TextEditingController();

  final showCity = true.obs;
  final showSingleDate = true.obs;
  final showDateRange = false.obs;
  final showGuests = true.obs;
  final showEventType = false.obs;
  final showGender = false.obs;
  final showCapacityRange = false.obs;
  final showSeaType = false.obs;

  // ✅ NEW: dynamic filters list
  final dynamicLoading = false.obs;
  final dynamicFilters = <TypeDynamicFilterRow>[].obs;

  AdminTypeItem? get selectedType =>
      types.firstWhereOrNull((e) => e.id == selectedTypeId.value);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Map<String, String> _headers() {
    final t = Get.find<AuthService>().token.value;
    return {
      'Content-Type': 'application/json; charset=utf-8',
      if (t != null && t.isNotEmpty) 'Authorization': 'Bearer $t',
    };
  }

  Future<void> load() async {
    loading.value = true;
    try {
      final url = Uri.parse('${Endpoints.baseUrl}${Endpoints.typeSearchConfig}');
      final res = await http.get(url, headers: _headers());
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        final list = (body['data'] as List).cast<dynamic>();
        types.assignAll(list.map((e) => AdminTypeItem.fromJson(e)).toList());

        if (types.isNotEmpty) {
          setSelected(types.first.id);
        }
      } else {
        Get.snackbar('خطأ', (body['message'] ?? 'فشل التحميل').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      loading.value = false;
    }
  }

  void setSelected(String id) {
    selectedTypeId.value = id;
    final t = selectedType;
    if (t == null) return;

    // ===== Legacy config =====
    placeholderCtrl.text = t.config.placeholder;

    showCity.value = t.config.showCity;
    showSingleDate.value = t.config.showSingleDate;
    showDateRange.value = t.config.showDateRange;
    showGuests.value = t.config.showGuests;
    showEventType.value = t.config.showEventType;
    showGender.value = t.config.showGender;
    showCapacityRange.value = t.config.showCapacityRange;
    showSeaType.value = t.config.showSeaType;

    // ✅ NEW: load dynamic filters for this type
    loadTypeFilters(id);
  }

  // ===================================
  // ✅ NEW: Load dynamic filters per type
  // ===================================
  Future<void> loadTypeFilters(String typeId) async {
    dynamicLoading.value = true;
    try {
      final url = Uri.parse(
        '${Endpoints.baseUrl}${Endpoints.typeSearchFilters}?type_id=$typeId',
      );
      final res = await http.get(url, headers: _headers());
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        // dispose old controllers
        for (final f in dynamicFilters) {
          f.dispose();
        }

        final list = (body['data'] as List).cast<dynamic>();
        dynamicFilters.assignAll(
          list.map((e) => TypeDynamicFilterRow.fromJson(e as Map<String, dynamic>)).toList(),
        );
      } else {
        Get.snackbar('خطأ', (body['message'] ?? 'فشل تحميل فلاتر النوع').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      dynamicLoading.value = false;
    }
  }

  // ===================================
  // ✅ Legacy save (property_types.search_config)
  // ===================================
  Future<void> saveLegacy() async {
    final id = selectedTypeId.value;
    if (id == null || id.isEmpty) return;

    // لو مدى تاريخ شغال، نقفل يوم واحد
    if (showDateRange.value == true) {
      showSingleDate.value = false;
    }

    final url = Uri.parse('${Endpoints.baseUrl}${Endpoints.typeSearchConfig}');
    final payload = {
      'type_id': id,
      'config': TypeSearchConfig(
        placeholder: placeholderCtrl.text.trim().isEmpty
            ? 'مدينة، فندق، شقق، قريب من...'
            : placeholderCtrl.text.trim(),
        showCity: showCity.value,
        showSingleDate: showSingleDate.value,
        showDateRange: showDateRange.value,
        showGuests: showGuests.value,
        showEventType: showEventType.value,
        showGender: showGender.value,
        showCapacityRange: showCapacityRange.value,
        showSeaType: showSeaType.value,
      ).toJson(),
    };

    final res = await http.post(url, headers: _headers(), body: jsonEncode(payload));
    final body = jsonDecode(res.body);

    if (body['ok'] != true) {
      throw Exception((body['message'] ?? 'فشل حفظ إعدادات الصندوق').toString());
    }
  }

  // ===================================
  // ✅ NEW: Save dynamic filters (type_search_filters)
  // ===================================
  Future<void> saveDynamic() async {
    final typeId = selectedTypeId.value;
    if (typeId == null || typeId.isEmpty) return;

    final url = Uri.parse('${Endpoints.baseUrl}${Endpoints.typeSearchFilters}');

    // نحفظ كل الفلاتر (حتى اللي disabled نخزّن is_enabled=0)
    for (final f in dynamicFilters) {
      final payload = f.toUpsertPayload(typeId: typeId);

      final res = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode(payload),
      );
      final body = jsonDecode(res.body);

      if (body['ok'] != true) {
        throw Exception((body['message'] ?? 'فشل حفظ فلتر: ${f.label}').toString());
      }
    }
  }

  // ===================================
  // ✅ Unified Save (بدون حذف القديمة)
  // ===================================
  Future<void> save() async {
    final id = selectedTypeId.value;
    if (id == null || id.isEmpty) return;

    saving.value = true;
    try {
      // 1) القديم
      await saveLegacy();

      // 2) الجديد
      await saveDynamic();

      Get.snackbar('تم', 'تم حفظ إعدادات صندوق البحث + فلاتر النوع');
      await load(); // يحدّث types + ثم setSelected أول نوع، لذلك نرجع نحدد نفس النوع:
      setSelected(id);
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      saving.value = false;
    }
  }

  @override
  void onClose() {
    placeholderCtrl.dispose();

    for (final f in dynamicFilters) {
      f.dispose();
    }

    super.onClose();
  }
}