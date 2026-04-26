import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_service.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/ui.dart';

class AuthController extends GetxController {
  final ApiService _api = Get.find();
  final AuthService _auth = Get.find();

  final phone = TextEditingController();
  final otp = TextEditingController();

  final step = 0.obs; // 0 = phone, 1 = otp
  final loading = false.obs;

  String _p() => phone.text.replaceAll(' ', '').trim();

  Future<void> requestOtp() async {
    final p = _p();
    if (p.isEmpty || p.length < 8) {
      appSnack('أدخل رقم هاتف صحيح');
      return;
    }

    try {
      loading.value = true;

      final res = await _api.dio.post(
        Endpoints.adminLogin,
        data: {'phone': p},
      );

      final data = res.data is Map ? res.data as Map : {};
      final ok = data['ok'] == true;

      if (!ok) {
        appSnack((data['message'] ?? 'فشل إرسال OTP').toString());
        return;
      }

      step.value = 1;

      // للتجربة: إذا DEV_MODE سيرجع dev_otp
      final devOtp = (data['dev_otp'] ?? '').toString();
      if (devOtp.isNotEmpty) {
        appSnack('رمز تجريبي: $devOtp', ok: true);
      } else {
        appSnack('تم إرسال رمز التحقق', ok: true);
      }
    } catch (_) {
      appSnack('فشل إرسال رمز التحقق');
    } finally {
      loading.value = false;
    }
  }

  Future<void> verifyOtp() async {
    final p = _p();
    final code = otp.text.trim();

    if (p.isEmpty || p.length < 8) {
      appSnack('رقم الهاتف غير صحيح');
      return;
    }
    if (code.length < 4) {
      appSnack('أدخل رمز التحقق');
      return;
    }

    try {
      loading.value = true;

      final res = await _api.dio.post(
        Endpoints.adminLogin,
        data: {'phone': p, 'otp': code},
      );

      final data = res.data is Map ? res.data as Map : {};
      final token = (data['token'] ?? '').toString();

      if (token.isEmpty) {
        appSnack((data['message'] ?? 'فشل تسجيل الدخول (Token غير موجود)').toString());
        return;
      }

      await _auth.saveToken(token);
      Get.offAllNamed(AppRoutes.home);
    } catch (_) {
      appSnack('فشل تسجيل الدخول');
    } finally {
      loading.value = false;
    }
  }

  void backToPhone() {
    otp.clear();
    step.value = 0;
  }

  @override
  void onClose() {
    phone.dispose();
    otp.dispose();
    super.onClose();
  }
}
