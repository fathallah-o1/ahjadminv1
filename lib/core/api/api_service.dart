import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../auth/auth_service.dart';
import 'endpoints.dart';

class ApiService extends GetxService {
  late final Dio dio;
  final AuthService _auth = Get.find();

  // 🔐 ضع نفس المفتاح الموجود في admin_auth.php
  static const String _adminKey = 'CHANGE_ME_STRONG_ADMIN_KEY';

  @override
  void onInit() {
    dio = Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          'X-Admin-Key': _adminKey, // ✅ مهم جداً
        },
        validateStatus: (status) {
          // لا نكسر التطبيق لو رجع 401 أو 409
          return status != null && status < 500;
        },
      ),
    );

    // 🔄 Interceptors
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = _auth.token.value;
          if (t != null && t.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $t';
          }

          // تأكيد إضافة مفتاح الأدمن
          options.headers['X-Admin-Key'] = _adminKey;

          handler.next(options);
        },
        onError: (e, handler) {
          print('DIO ERROR => ${e.response?.statusCode}');
          print('DIO BODY  => ${e.response?.data}');
          handler.next(e);
        },
      ),
    );

    super.onInit();
  }
}
