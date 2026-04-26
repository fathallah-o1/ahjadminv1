import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui.dart';
import '../controller/type_amenities_controller.dart';

class TypeAmenitiesView extends GetView<TypeAmenitiesController> {
  const TypeAmenitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('ربط المميزات بالأنواع', style: AppUI.t(18, FontWeight.w900, AppUI.textDark)),
        ),
        body: SafeArea(
          child: Obx(() {
            final isBusy = controller.loading.value;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('اختر نوع العقار', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppUI.softBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppUI.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: controller.selectedTypeId.value == 0
                                ? (controller.types.isEmpty ? null : controller.types.first.id)
                                : controller.selectedTypeId.value,
                            items: controller.types
                                .map((t) => DropdownMenuItem<int>(
                                      value: t.id,
                                      child: Text(t.name, style: AppUI.t(13.2, FontWeight.w900, AppUI.textDark)),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) controller.selectType(v);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        text: 'حفظ الربط',
                        loading: isBusy,
                        onPressed: controller.save,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Text('المميزات المسموحة لهذا النوع', style: AppUI.t(14, FontWeight.w900, AppUI.textDark)),
                const SizedBox(height: 8),

                if (controller.amenities.isEmpty)
                  AppCard(child: Text('لا توجد مميزات حالياً', style: AppUI.t(12.6, FontWeight.w800, AppUI.textMute))),

                ...controller.amenities.map((a) {
                  final enabled = controller.selectedAmenityIds.contains(a.id);
                  final required = controller.requiredMap[a.id] == true;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F0FF),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.auto_awesome_outlined, color: AppUI.primary),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(a.name, style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                                    const SizedBox(height: 3),
                                    Text(a.slug, style: AppUI.t(12, FontWeight.w800, AppUI.textMute)),
                                  ],
                                ),
                              ),
                              Checkbox(
                                value: enabled,
                                activeColor: AppUI.primary,
                                onChanged: (v) => controller.toggleAmenity(a.id, v == true),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),
                          Container(height: 1, color: AppUI.border),
                          const SizedBox(height: 6),

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'إجباري لهذا النوع',
                                  style: AppUI.t(12.5, FontWeight.w900, enabled ? AppUI.textDark : AppUI.textMute),
                                ),
                              ),
                              Switch(
                                value: enabled ? required : false,
                                activeColor: AppUI.primary,
                                onChanged: enabled ? (v) => controller.setRequired(a.id, v) : null,
                              ),
                            ],
                          ),

                          if (!enabled)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'فعّل الميزة أولاً ليظهر خيار الإجباري',
                                style: AppUI.t(11.5, FontWeight.w800, AppUI.textMute),
                              ),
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
