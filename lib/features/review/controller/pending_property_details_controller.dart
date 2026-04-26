import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/api/endpoints.dart';

class PendingPropertyDetailsController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final loading = false.obs;
  final error = RxnString();

  final propertyId = 0.obs;

  // للواجهة القديمة (لو تستعملها)
  final title = ''.obs;
  final typeName = ''.obs;
  final status = 'pending'.obs;
  final notes = ''.obs;

  // ✅ كل بيانات الجدول كاملة
  final propertyAll = <String, dynamic>{}.obs;

  // ✅ للعرض: قائمة Key/Value مرتبة
  final pairs = <MapEntry<String, String>>[].obs;

  // ✅ صور + مرافق
  final images = <String>[].obs; // روابط نهائية
  final amenities = <String>[].obs;

  // ✅ meta (اختياري)
  final coverUrl = RxnString();
  final imagesCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map? ?? {};
    propertyId.value = int.tryParse('${args['property_id']}') ?? 0;
    fetchDetails();
  }

  Future<void> fetchDetails() async {
    try {
      loading.value = true;
      error.value = null;

      final res = await _api.dio.get(
        Endpoints.propertyDetails,
        queryParameters: {'property_id': propertyId.value},
        options: Options(responseType: ResponseType.json),
      );

      dynamic raw = res.data;
      if (raw is String) raw = _tryDecodeJsonString(raw);

      final data = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

      if (data.isNotEmpty && data['ok'] == false) {
        throw Exception(data['message'] ?? 'Server returned ok=false');
      }

      // ✅ property = كل أعمدة properties + joins
      final pAny = data['property'] ?? data['item'] ?? {};
      final p = pAny is Map ? Map<String, dynamic>.from(pAny) : <String, dynamic>{};
      propertyAll.value = p;

      // ✅ حقول أساسية للعرض العادي
      title.value = (p['title'] ?? '').toString();
      typeName.value = (p['type_name'] ?? '').toString();
      status.value = (p['status'] ?? 'pending').toString();
      notes.value = (p['reject_reason'] ?? p['description'] ?? '').toString();

      // ✅ الصور من data['images'] (قائمة Maps)
      final imgsAny = data['images'] ?? [];
      final imgs = imgsAny is List ? imgsAny : <dynamic>[];

      final imgUrls = <String>[];
      for (final e in imgs) {
        if (e is Map) {
          final u = (e['image_url'] ?? '').toString();
          if (u.isNotEmpty) imgUrls.add(_toAbsoluteImageUrl(u));
        } else {
          final u = e.toString();
          if (u.isNotEmpty) imgUrls.add(_toAbsoluteImageUrl(u));
        }
      }
      images.value = imgUrls;

      // ✅ المرافق من data['amenities']
      final amsAny = data['amenities'] ?? [];
      final ams = amsAny is List ? amsAny : <dynamic>[];
      amenities.value = ams
          .map((e) => (e is Map ? (e['name'] ?? '') : e).toString())
          .where((s) => s.trim().isNotEmpty)
          .toList();

      // ✅ meta
      final metaAny = data['meta'];
      final meta = metaAny is Map ? Map<String, dynamic>.from(metaAny) : <String, dynamic>{};
      coverUrl.value = meta['cover_url'] != null ? _toAbsoluteImageUrl('${meta['cover_url']}') : null;
      imagesCount.value = int.tryParse('${meta['images_count'] ?? images.length}') ?? images.length;

      // ✅ جهّز Key/Value للعرض (رتّب وأخفِ الحقول الفاضية/NULL)
      pairs.value = _buildPairsForUI(p);

      // fallback
      if (title.value.isEmpty) title.value = 'عقار #${propertyId.value}';
      if (typeName.value.isEmpty) typeName.value = 'غير محدد';

    } on DioException catch (e) {
      final code = e.response?.statusCode;
      error.value = 'تعذر جلب التفاصيل من السيرفر (HTTP $code)';
      _debugDio('GET details', e, e.response?.data);
      _setMock();
    } catch (e) {
      error.value = 'تعذر جلب التفاصيل من السيرفر: $e';
      _setMock();
    } finally {
      loading.value = false;
    }
  }

  // ---------------- approve / reject ----------------

  Future<void> approve() async {
    try {
      loading.value = true;

      final res = await _api.dio.post(
        Endpoints.approveProperty,
        data: {'property_id': propertyId.value},
        options: Options(responseType: ResponseType.json),
      );

      dynamic raw = res.data;
      if (raw is String) raw = _tryDecodeJsonString(raw);

      final data = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      if (data['ok'] != true) {
        throw Exception(data['message'] ?? 'Approve failed');
      }

      status.value = 'approved';
      // حدث البيانات محلياً لو تحب
      propertyAll['status'] = 'approved';

      Get.snackbar('تم', 'تمت الموافقة ✅');
    } on DioException catch (e) {
      _debugDio('POST approve', e, e.response?.data);
      Get.snackbar('خطأ', 'فشل الموافقة (HTTP ${e.response?.statusCode})');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل الموافقة: $e');
    } finally {
      loading.value = false;
    }
  }

  Future<void> reject(String reason) async {
    try {
      loading.value = true;

      final res = await _api.dio.post(
        Endpoints.rejectProperty,
        data: {'property_id': propertyId.value, 'reason': reason},
        options: Options(responseType: ResponseType.json),
      );

      dynamic raw = res.data;
      if (raw is String) raw = _tryDecodeJsonString(raw);

      final data = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      if (data['ok'] != true) {
        throw Exception(data['message'] ?? 'Reject failed');
      }

      status.value = 'rejected';
      propertyAll['status'] = 'rejected';
      propertyAll['reject_reason'] = reason;
      notes.value = reason;

      // تحديث pairs بعد تغيير السبب
      pairs.value = _buildPairsForUI(propertyAll);

      Get.snackbar('تم', 'تم الرفض ❌');
    } on DioException catch (e) {
      _debugDio('POST reject', e, e.response?.data);
      Get.snackbar('خطأ', 'فشل الرفض (HTTP ${e.response?.statusCode})');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل الرفض: $e');
    } finally {
      loading.value = false;
    }
  }

  // ---------------- Helpers ----------------

  void _setMock() {
    title.value = 'شقة تجريبية';
    typeName.value = 'شقق';
    status.value = 'pending';

    propertyAll.value = {
      'id': propertyId.value,
      'title': 'شقة تجريبية',
      'status': 'pending',
      'type_name': 'شقق',
      'city_name': 'سرت',
      'base_price': '0',
      'rooms': '1',
      'beds': '1',
      'bathrooms': '1',
      'reject_reason': null,
    };

    pairs.value = _buildPairsForUI(propertyAll);
    images.value = [];
    amenities.value = ['واي فاي', 'مكيف'];
    notes.value = 'Mock تفاصيل مؤقتاً';
    imagesCount.value = 0;
    coverUrl.value = null;
  }

  dynamic _tryDecodeJsonString(String s) {
    try {
      final i1 = s.indexOf('{');
      final i2 = s.indexOf('[');
      int i = -1;
      if (i1 >= 0 && i2 >= 0) i = i1 < i2 ? i1 : i2;
      else i = i1 >= 0 ? i1 : i2;
      final cleaned = (i >= 0) ? s.substring(i) : s;
      return jsonDecode(cleaned);
    } catch (_) {
      return {};
    }
  }

  void _debugDio(String tag, DioException e, dynamic body) {
    // ignore: avoid_print
    print('[$tag] DioException: ${e.type}');
    // ignore: avoid_print
    print('status: ${e.response?.statusCode}');
    // ignore: avoid_print
    print('data: $body');
    // ignore: avoid_print
    print('message: ${e.message}');
  }

  /// ✅ يحوّل image_url (نسبي) إلى رابط كامل
  /// لو image_url أصلاً يبدأ بـ http => يرجّعه كما هو
  String _toAbsoluteImageUrl(String url) {
    final u = url.trim();
    if (u.isEmpty) return u;
    if (u.startsWith('http://') || u.startsWith('https://')) return u;

    // ✅ هنا نفترض ملفات الصور تحت نفس الدومين، عدّلها لو مسارك مختلف
    // مثال: Endpoints.baseUrl = https://evoranta.ly/ahjezli/api
    // الصور غالباً: https://evoranta.ly/ahjezli/uploads/xxx.jpg  أو /uploads/xxx.jpg
    final base = Endpoints.baseUrl;

    // نطلع أصل الموقع: https://evoranta.ly
    final origin = base.split('/ahjezli/').first; // يشتغل مع evoranta.ly/ahjezli/api
    if (u.startsWith('/')) return '$origin$u';

    // لو مخزّن "uploads/..."
    return '$origin/$u';
  }

  /// ✅ يبني Key/Value جاهزة للعرض (ويفلتر NULL والفاضي)
  List<MapEntry<String, String>> _buildPairsForUI(Map<String, dynamic> p) {
    String s(dynamic v) => (v == null) ? '' : v.toString();

    // ترتيب أولويات (أهم حقول فوق)
    final preferredOrder = <String>[
      'id',
      'status',
      'title',
      'type_name',
      'city_name',
      'purpose',
      'base_price',
      'weekend_price',
      'deposit_amount',
      'payment_method',
      'capacity',
      'rooms',
      'beds',
      'bathrooms',
      'area_sqm',
      'floors_count',
      'neighborhood',
      'address_short',
      'building_no',
      'directions',
      'check_in_time',
      'check_out_time',
      'has_parking',
      'has_elevator',
      'no_parties',
      'no_smoking',
      'families_only',
      'cancellation_policy',
      'available_always',
      'approved_at',
      'rejected_at',
      'reject_reason',
      'created_at',
      'updated_at',
      'owner_name',
      'owner_phone',
    ];

    // خريطة ترجمة للعربي (اختياري)
    final labels = <String, String>{
      'id': 'رقم العقار',
      'status': 'الحالة',
      'title': 'العنوان',
      'type_name': 'النوع',
      'city_name': 'المدينة',
      'purpose': 'الغرض',
      'base_price': 'السعر الأساسي',
      'weekend_price': 'سعر الويكند',
      'deposit_amount': 'التأمين',
      'payment_method': 'طريقة الدفع',
      'capacity': 'السعة',
      'rooms': 'الغرف',
      'beds': 'الأسِرّة',
      'bathrooms': 'الحمامات',
      'area_sqm': 'المساحة',
      'floors_count': 'عدد الطوابق',
      'neighborhood': 'الحي',
      'address_short': 'العنوان المختصر',
      'building_no': 'رقم المبنى',
      'directions': 'الوصف/الاتجاهات',
      'check_in_time': 'وقت الدخول',
      'check_out_time': 'وقت الخروج',
      'has_parking': 'موقف سيارات',
      'has_elevator': 'مصعد',
      'no_parties': 'منع الحفلات',
      'no_smoking': 'منع التدخين',
      'families_only': 'عائلات فقط',
      'cancellation_policy': 'سياسة الإلغاء',
      'available_always': 'متاح دائماً',
      'approved_at': 'تاريخ الموافقة',
      'rejected_at': 'تاريخ الرفض',
      'reject_reason': 'سبب الرفض',
      'created_at': 'تاريخ الإنشاء',
      'updated_at': 'آخر تحديث',
      'owner_name': 'اسم المالك',
      'owner_phone': 'هاتف المالك',
    };

    bool isEmptyValue(dynamic v) {
      if (v == null) return true;
      final str = v.toString().trim();
      return str.isEmpty || str.toLowerCase() == 'null';
    }

    final used = <String>{};
    final out = <MapEntry<String, String>>[];

    // 1) الحقول المرتبة
    for (final k in preferredOrder) {
      if (!p.containsKey(k)) continue;
      final v = p[k];
      if (isEmptyValue(v)) continue;
      used.add(k);
      final label = labels[k] ?? k;
      out.add(MapEntry(label, s(v)));
    }

    // 2) أي حقول أخرى موجودة في الجدول (حتى ما تفقد أي عمود)
    final restKeys = p.keys.where((k) => !used.contains(k)).toList()..sort();
    for (final k in restKeys) {
      final v = p[k];
      if (isEmptyValue(v)) continue;
      final label = labels[k] ?? k;
      out.add(MapEntry(label, s(v)));
    }

    return out;
  }
}
