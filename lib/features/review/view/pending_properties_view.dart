import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/ui.dart';
import '../controller/pending_properties_controller.dart';

class PendingPropertiesView extends GetView<PendingPropertiesController> {
  const PendingPropertiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      children: [
        AppCard(
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F0FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.pending_actions_outlined, color: AppUI.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلبات العقارات (Pending)', style: AppUI.t(14.5, FontWeight.w900, AppUI.textDark)),
                    const SizedBox(height: 3),
                    Obx(() => Text(
                          controller.error.value ?? 'راجع الطلبات وادخل للتفاصيل ثم وافق/ارفض',
                          style: AppUI.t(12, FontWeight.w800, AppUI.textMute),
                        )),
                  ],
                ),
              ),
              IconButton(
                onPressed: controller.fetchPending,
                icon: const Icon(Icons.refresh, color: AppUI.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Obx(() {
          if (controller.loading.value) {
            return const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()));
          }
          if (controller.items.isEmpty) {
            return AppCard(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text('لا توجد طلبات Pending حالياً ✅', style: AppUI.t(13, FontWeight.w900, AppUI.textDark)),
              ),
            );
          }

          return Column(
            children: controller.items.map((p) {
              return InkWell(
                onTap: () => Get.toNamed(AppRoutes.pendingPropertyDetails, arguments: {'property_id': p.id}),
                borderRadius: BorderRadius.circular(16),
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F0FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.home_work_outlined, color: AppUI.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.title, style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                            const SizedBox(height: 4),
                            Text(
                              '${p.typeName} • صور: ${p.imagesCount} • ${p.createdAt ?? ''}',
                              style: AppUI.t(12, FontWeight.w800, AppUI.textMute),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_left, color: AppUI.textMute),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}
