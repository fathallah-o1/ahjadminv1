import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../core/api/endpoints.dart';
import '../../../core/auth/auth_service.dart';
import '../model/search_filter_model.dart';
import '../model/type_filter_link_model.dart';

class AdminSearchFiltersController extends GetxController {
  final loading = false.obs;
  final saving = false.obs;

  // ✅ Types (نفس AdminTypeItem اللي عندك)
  final types = <dynamic>[].obs; // لو عندك AdminTypeItem خليه AdminTypeItem
  final selectedTypeId = RxnString();

  // ✅ search_filters master
  final allFilters = <SearchFilterModel>[].obs;

  // ✅ links for selected type
  final linked = <TypeFilterLinkModel>[].obs;

  // ===== form for filter (create/update) =====
  final editId = 0.obs;
  final keyCtrl = TextEditingController();
  final labelCtrl = TextEditingController();
  final fieldType = 'text'.obs;
  final isActive = true.obs;

  // options/default as text (JSON)
  final optionsCtrl = TextEditingController();
  final defaultCtrl = TextEditingController();

  // ====== link edit (config/order) ======
  final linkOrderCtrl = TextEditingController();
  final linkConfigCtrl = TextEditingController(); // JSON

  Map<String, String> _headers() {
    final t = Get.find<AuthService>().token.value;
    return {
      'Content-Type': 'application/json; charset=utf-8',
      if (t != null && t.isNotEmpty) 'Authorization': 'Bearer $t',
    };
  }

  Uri _adminUrl(String path) => Uri.parse('${Endpoints.baseUrl}$path');

  @override
  void onInit() {
    super.onInit();
    loadTypes(); // إذا عندك API types موجود
  }

  // =========================
  // 1) LOAD TYPES (من endpoint اللي عندك type_search_config.php GET)
  // =========================
  Future<void> loadTypes() async {
    loading.value = true;
    try {
      final url = _adminUrl(Endpoints.typeSearchConfig); // endpoint عندك جاهز
      final res = await http.get(url, headers: _headers());
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        types.assignAll((body['data'] as List).cast<dynamic>());
        if (types.isNotEmpty) {
          final firstId = (types.first['id'] ?? '').toString();
          selectedTypeId.value = firstId;
          await loadAllFilters();
          await loadTypeLinks(firstId);
        }
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      loading.value = false;
    }
  }

  // =========================
  // 2) LOAD ALL FILTERS
  // =========================
  Future<void> loadAllFilters() async {
    try {
      final url = _adminUrl(Endpoints.adminSearchFilters);
      final res = await http.get(url, headers: _headers());
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        final list = (body['data'] as List).cast<dynamic>();
        allFilters.assignAll(
          list.map((e) => SearchFilterModel.fromJson(Map<String, dynamic>.from(e))).toList(),
        );
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    }
  }

  // =========================
  // 3) LOAD LINKS FOR TYPE
  // =========================
  Future<void> loadTypeLinks(String typeId) async {
    loading.value = true;
    try {
      final url = _adminUrl(Endpoints.adminTypeSearchFilters).replace(queryParameters: {'type_id': typeId});
      final res = await http.get(url, headers: _headers());
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        final data = Map<String, dynamic>.from(body['data']);

        final all = (data['all_filters'] as List).cast<dynamic>();
        allFilters.assignAll(all.map((e) => SearchFilterModel.fromJson(Map<String, dynamic>.from(e))).toList());

        final ln = (data['linked_filters'] as List).cast<dynamic>();
        linked.assignAll(ln.map((e) => TypeFilterLinkModel.fromJson(Map<String, dynamic>.from(e))).toList());
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      loading.value = false;
    }
  }

  void setSelectedType(String id) async {
    selectedTypeId.value = id;
    await loadTypeLinks(id);
  }

  // =========================
  // CRUD: search_filters
  // =========================
  void startCreateFilter() {
    editId.value = 0;
    keyCtrl.text = '';
    labelCtrl.text = '';
    fieldType.value = 'text';
    isActive.value = true;
    optionsCtrl.text = '';
    defaultCtrl.text = '';
  }

  void startEditFilter(SearchFilterModel f) {
    editId.value = f.id;
    keyCtrl.text = f.keyName;
    labelCtrl.text = f.label;
    fieldType.value = f.fieldType;
    isActive.value = f.isActive;

    optionsCtrl.text = f.optionsJson == null ? '' : const JsonEncoder.withIndent('  ').convert(f.optionsJson);
    defaultCtrl.text = f.defaultJson == null ? '' : const JsonEncoder.withIndent('  ').convert(f.defaultJson);
  }

  dynamic _parseJsonOrNull(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    try {
      return jsonDecode(t);
    } catch (_) {
      // لو المستخدم كتب نص عادي
      return t;
    }
  }

  Future<void> saveFilter() async {
    saving.value = true;
    try {
      final payload = {
        'id': editId.value,
        'key': keyCtrl.text.trim(),
        'label': labelCtrl.text.trim(),
        'field_type': fieldType.value,
        'is_active': isActive.value,
        'options_json': _parseJsonOrNull(optionsCtrl.text),
        'default_json': _parseJsonOrNull(defaultCtrl.text),
      };

      final isNew = editId.value == 0;
      final url = _adminUrl(Endpoints.adminSearchFilters);

      final res = await (isNew
          ? http.post(url, headers: _headers(), body: jsonEncode(payload))
          : http.put(url, headers: _headers(), body: jsonEncode(payload)));

      final body = jsonDecode(res.body);
      if (body['ok'] == true) {
        Get.snackbar('تم', isNew ? 'تم إضافة الفلتر' : 'تم تعديل الفلتر');
        await loadAllFilters();
        final tId = selectedTypeId.value;
        if (tId != null && tId.isNotEmpty) await loadTypeLinks(tId);
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      saving.value = false;
    }
  }

  Future<void> deleteFilter(int id) async {
    try {
      final url = _adminUrl(Endpoints.adminSearchFilters).replace(queryParameters: {'id': '$id'});
      final res = await http.delete(url, headers: _headers());
      final body = jsonDecode(res.body);
      if (body['ok'] == true) {
        Get.snackbar('تم', 'تم حذف الفلتر');
        await loadAllFilters();
        final tId = selectedTypeId.value;
        if (tId != null && tId.isNotEmpty) await loadTypeLinks(tId);
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    }
  }

  // =========================
  // CRUD: link filter to type
  // =========================
  bool isLinked(int filterId) => linked.any((x) => x.filterId == filterId);

  Future<void> addFilterToType(int filterId) async {
    final typeId = selectedTypeId.value;
    if (typeId == null || typeId.isEmpty) return;

    saving.value = true;
    try {
      final payload = {
        'type_id': typeId,
        'filter_id': filterId,
        'is_enabled': true,
        'is_required': false,
        'sort_order': linked.length,
        'config_json': null,
      };

      final url = _adminUrl(Endpoints.adminTypeSearchFilters);
      final res = await http.post(url, headers: _headers(), body: jsonEncode(payload));
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        Get.snackbar('تم', 'تم إضافة الفلتر لهذا النوع');
        await loadTypeLinks(typeId);
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      saving.value = false;
    }
  }

  void openLinkEditor(TypeFilterLinkModel l) {
    linkOrderCtrl.text = '${l.sortOrder}';
    linkConfigCtrl.text = l.configJson == null ? '' : const JsonEncoder.withIndent('  ').convert(l.configJson);
  }

  Future<void> updateLink(TypeFilterLinkModel l, {bool? enabled, bool? required}) async {
    saving.value = true;
    try {
      final payload = {
        'id': l.id,
        'is_enabled': enabled ?? l.isEnabled,
        'is_required': required ?? l.isRequired,
        'sort_order': int.tryParse(linkOrderCtrl.text.trim()) ?? l.sortOrder,
        'config_json': _parseJsonOrNull(linkConfigCtrl.text),
      };

      final url = _adminUrl(Endpoints.adminTypeSearchFilters);
      final res = await http.put(url, headers: _headers(), body: jsonEncode(payload));
      final body = jsonDecode(res.body);

      if (body['ok'] == true) {
        Get.snackbar('تم', 'تم حفظ إعدادات الفلتر للنـوع');
        final tId = selectedTypeId.value;
        if (tId != null && tId.isNotEmpty) await loadTypeLinks(tId);
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      saving.value = false;
    }
  }

  Future<void> deleteLink(int linkId) async {
    saving.value = true;
    try {
      final url = _adminUrl(Endpoints.adminTypeSearchFilters).replace(queryParameters: {'id': '$linkId'});
      final res = await http.delete(url, headers: _headers());
      final body = jsonDecode(res.body);
      if (body['ok'] == true) {
        Get.snackbar('تم', 'تم حذف الفلتر من النوع');
        final tId = selectedTypeId.value;
        if (tId != null && tId.isNotEmpty) await loadTypeLinks(tId);
      } else {
        Get.snackbar('خطأ', (body['message'] ?? '').toString());
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      saving.value = false;
    }
  }

  @override
  void onClose() {
    keyCtrl.dispose();
    labelCtrl.dispose();
    optionsCtrl.dispose();
    defaultCtrl.dispose();
    linkOrderCtrl.dispose();
    linkConfigCtrl.dispose();
    super.onClose();
  }
}