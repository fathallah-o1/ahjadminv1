import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/ui.dart';
import '../controller/home_controller.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      children: [
        AppCard(
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F0FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppUI.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لوحة الأدمن',
                      style: AppUI.t(16, FontWeight.w900, AppUI.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'إدارة الأنواع، المميزات، والطلبات',
                      style: AppUI.t(12.2, FontWeight.w800, AppUI.textMute),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Text('سريع', style: AppUI.t(14, FontWeight.w900, AppUI.textDark)),
        const SizedBox(height: 8),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('✅ تم', style: AppUI.t(13, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 6),
              Text(
                '• تسجيل دخول برقم الهاتف + OTP\n'
                '• CRUD أنواع العقارات (إضافة/تعديل/تفعيل-إخفاء)\n'
                '• CRUD المميزات (Amenities)\n'
                '• إنشاء عقار من تطبيق المالك (Draft + Amenities + Images + Submit)',
                style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute, h: 1.45),
              ),
              const SizedBox(height: 10),
              Text(
                '🎯 الخطوة الحالية',
                style: AppUI.t(13, FontWeight.w900, AppUI.textDark),
              ),
              const SizedBox(height: 6),
              Text(
                '• مراجعة طلبات العقارات Pending (قبول/رفض)\n'
                '• صفحة تفاصيل الطلب + معرض الصور + المرافق',
                style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute, h: 1.45),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        InkWell(
          onTap: () => Get.toNamed(AppRoutes.typeAmenities),
          borderRadius: BorderRadius.circular(16),
          child: AppCard(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F0FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.link, color: AppUI.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ربط المميزات بالأنواع',
                        style: AppUI.t(13.2, FontWeight.w900, AppUI.textDark),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'حدد المميزات المسموحة + الإجباري لكل نوع',
                        style: AppUI.t(12, FontWeight.w800, AppUI.textMute),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: AppUI.textMute),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        InkWell(
          onTap: () => home.goSearchFilter(),
          borderRadius: BorderRadius.circular(16),
          child: AppCard(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F0FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.tune, color: AppUI.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'فلتر البحث حسب النوع',
                        style: AppUI.t(13.2, FontWeight.w900, AppUI.textDark),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'تحكم في حقول صندوق البحث لتطبيق المستخدم',
                        style: AppUI.t(12, FontWeight.w800, AppUI.textMute),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: AppUI.textMute),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        InkWell(
          onTap: () {
            // خيار 1: يفتح كتَبويب ✅
            home.goPending();

            // خيار 2: route مستقل (لو تبي)
            // Get.toNamed(AppRoutes.pendingProperties);
          },
          borderRadius: BorderRadius.circular(16),
          child: AppCard(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F0FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.pending_actions_outlined,
                    color: AppUI.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طلبات العقارات (Pending)',
                        style: AppUI.t(13.2, FontWeight.w900, AppUI.textDark),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'راجع الطلبات ووافق/ارفض',
                        style: AppUI.t(12, FontWeight.w800, AppUI.textMute),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: AppUI.textMute),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
