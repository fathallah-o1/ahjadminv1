import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

import '../../../../core/api/api_service.dart';
import '../../../../core/api/endpoints.dart';
import '../model/admin_pending_property.dart';

class PendingPropertiesController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final loading = false.obs;
  final items = <AdminPendingProperty>[].obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchPending();
  }

  Future<void> fetchPending() async {
    try {
      loading.value = true;
      error.value = null;

      final res = await _api.dio.get(
        Endpoints.pendingProperties,
        options: Options(
          responseType: ResponseType.json,
        ),
      );

      // ✅ لو السيرفر رجّع نص بدل JSON (سبب FormatException) نعالجه هنا
      dynamic raw = res.data;
      if (raw is String) {
        // حاول parse يدوي
        raw = _tryDecodeJsonString(raw);
      }

      final data = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

      // ✅ تحقق ok
      if (data.isNotEmpty && data['ok'] == false) {
        throw Exception(data['message'] ?? 'Server returned ok=false');
      }

      final listAny = (data['items'] ?? data['data'] ?? data['properties'] ?? []);
      final list = listAny is List ? listAny : <dynamic>[];

      final parsed = list
          .whereType<Map>()
          .map((e) => AdminPendingProperty.fromJson(Map<String, dynamic>.from(e)))
          .where((x) => x.id > 0)
          .toList();

      items.value = parsed;

      // ✅ لو فاضي ومافيش خطأ
      if (items.isEmpty) {
        // ما نديرش Mock هنا لأن هذا نجاح حقيقي
        // نخليها فاضية
      }
    } on DioException catch (e) {
      // ✅ طباعة مفيدة
      final code = e.response?.statusCode;
      final body = e.response?.data;
      error.value = 'تعذر جلب الطلبات من السيرفر (HTTP $code)';
      _debugDio('GET pending', e, body);

      // ✅ fallback Mock فقط لو فشل فعلاً
      items.value = [
        AdminPendingProperty(
          id: 2,
          title: 'شقة تجريبية',
          typeName: 'شقق',
          status: 'pending',
          coverUrl: null,
          createdAt: '2026-02-19',
          imagesCount: 1,
        ),
      ];
    } catch (e) {
      error.value = 'تعذر جلب الطلبات من السيرفر: $e';

      // ✅ fallback Mock
      items.value = [
        AdminPendingProperty(
          id: 2,
          title: 'شقة تجريبية',
          typeName: 'شقق',
          status: 'pending',
          coverUrl: null,
          createdAt: '2026-02-19',
          imagesCount: 1,
        ),
      ];
    } finally {
      loading.value = false;
    }
  }

dynamic _tryDecodeJsonString(String s) {
  try {
    final cleaned = s.trim();

    if (cleaned.isEmpty) return {};

    // قص أي كلام قبل أول { أو [
    final i1 = cleaned.indexOf('{');
    final i2 = cleaned.indexOf('[');

    int start = -1;
    if (i1 >= 0 && i2 >= 0) {
      start = i1 < i2 ? i1 : i2;
    } else if (i1 >= 0) {
      start = i1;
    } else if (i2 >= 0) {
      start = i2;
    }

    final jsonString = start >= 0 ? cleaned.substring(start) : cleaned;

    return jsonDecode(jsonString);
  } catch (e) {
    print('JSON Decode Failed: $e');
    return {};
  }
}


  void _debugDio(String tag, DioException e, dynamic body) {
    print('[$tag] DioException: ${e.type}');
    print('status: ${e.response?.statusCode}');
    print('data: $body');
    print('message: ${e.message}');
  }
}
