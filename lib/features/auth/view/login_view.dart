import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui.dart';
import '../controller/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('أدمن احجزلي', style: AppUI.t(18, FontWeight.w900, AppUI.textDark)),
        ),
        body: SafeArea(
          child: Obx(() {
            final isOtp = controller.step.value == 1;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
              children: [
                Text('تسجيل الدخول', style: AppUI.t(20, FontWeight.w900, AppUI.textDark)),
                const SizedBox(height: 6),
                Text(
                  isOtp ? 'أدخل رمز التحقق' : 'أدخل رقم هاتف الأدمن',
                  style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute),
                ),
                const SizedBox(height: 14),

                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isOtp) ...[
                        Text('رقم الهاتف', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
                        const SizedBox(height: 6),
                        _Input(
                          hint: 'مثال: 0912345678',
                          controller: controller.phone,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 14),
                        Obx(() => PrimaryButton(
                              text: 'إرسال رمز التحقق',
                              loading: controller.loading.value,
                              onPressed: controller.requestOtp,
                            )),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text('رمز التحقق', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
                            ),
                            TextButton(
                              onPressed: controller.loading.value ? null : controller.backToPhone,
                              child: Text('تعديل الرقم', style: AppUI.t(12.5, FontWeight.w900, AppUI.primary)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _Input(
                          hint: 'أدخل 4 أرقام',
                          controller: controller.otp,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 14),
                        Obx(() => PrimaryButton(
                              text: 'دخول',
                              loading: controller.loading.value,
                              onPressed: controller.verifyOtp,
                            )),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline, color: AppUI.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'هذا التطبيق خاص بالإدارة فقط.',
                          style: AppUI.t(12.3, FontWeight.w800, AppUI.textMute, h: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;

  const _Input({
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: AppUI.t(13.5, FontWeight.w800, AppUI.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppUI.t(13, FontWeight.w700, AppUI.textMute),
        filled: true,
        fillColor: AppUI.softBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppUI.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppUI.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppUI.primary)),
      ),
    );
  }
}
