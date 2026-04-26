import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/ui.dart';
import '../controller/types_controller.dart';
import 'type_form_sheet.dart';

class TypesListView extends GetView<TypesController> {
  const TypesListView({super.key});

  @override
  Widget build(BuildContext context) {
    // ضمان وجود Controller
    if (!Get.isRegistered<TypesController>()) Get.put(TypesController());

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppUI.primary,
          onPressed: () => Get.bottomSheet(const TypeFormSheet(), isScrollControlled: true),
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.loading.value && controller.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              children: [
                Text('أنواع العقارات', style: AppUI.t(16, FontWeight.w900, AppUI.textDark)),
                const SizedBox(height: 6),
                Text('إضافة/تعديل/تفعيل الأنواع', style: AppUI.t(12.2, FontWeight.w800, AppUI.textMute)),
                const SizedBox(height: 12),

                if (controller.items.isEmpty)
                  AppCard(
                    child: Text('لا توجد أنواع حالياً', style: AppUI.t(12.6, FontWeight.w800, AppUI.textMute)),
                  ),

                ...controller.items.map((t) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
                            child: const Icon(Icons.category_outlined, color: AppUI.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.name, style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                                const SizedBox(height: 3),
                                Text(t.slug, style: AppUI.t(12, FontWeight.w800, AppUI.textMute)),
                              ],
                            ),
                          ),
                          Switch(
                            value: t.isActive,
                            activeColor: AppUI.primary,
                            onChanged: (_) => controller.toggleType(t.id),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: AppUI.primary),
                            onPressed: () => Get.bottomSheet(TypeFormSheet(edit: t), isScrollControlled: true),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          }),
        ),
      ),
    );
  }
}
