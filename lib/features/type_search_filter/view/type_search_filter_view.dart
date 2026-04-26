import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui.dart';
import '../controller/type_search_filter_controller.dart';

class TypeSearchFilterView extends GetView<TypeSearchFilterController> {
  const TypeSearchFilterView({super.key});

  Widget _switchTile({
    required String title,
    required String sub,
    required RxBool v,
  }) {
    return Obx(
      () => SwitchListTile(
        value: v.value,
        onChanged: (x) => v.value = x,
        title: Text(title, style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
        subtitle: Text(sub, style: AppUI.t(12, FontWeight.w800, AppUI.textMute)),
        activeColor: AppUI.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      ),
    );
  }

  // ✅ NEW: row for dynamic filter
  Widget _dynamicRow(TypeDynamicFilterRow f) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Switch(
                value: f.isEnabled.value,
                onChanged: (v) => f.isEnabled.value = v,
                activeColor: AppUI.primary,
              )),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.label, style: AppUI.t(13.3, FontWeight.w900, AppUI.textDark)),
                const SizedBox(height: 2),
                Text(
                  '${f.keyName} • ${f.fieldType} • ${f.isActive ? "Active" : "Inactive"}',
                  style: AppUI.t(12, FontWeight.w800, AppUI.textMute),
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Obx(() => Checkbox(
                          value: f.isRequired.value,
                          onChanged: f.isEnabled.value ? (v) => f.isRequired.value = (v ?? false) : null,
                        )),
                    Text('إجباري', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
                    const Spacer(),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: f.orderCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'الترتيب',
                          filled: true,
                          fillColor: const Color(0xFFF6F8FF),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('فلتر البحث حسب النوع', style: AppUI.t(16.5, FontWeight.w900, AppUI.textDark)),
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.loading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.types.isEmpty) {
              return Center(
                child: Text('لا يوجد أنواع حالياً', style: AppUI.t(13, FontWeight.w900, AppUI.textMute)),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('اختر نوع العقار', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),
                      Obx(() {
                        return DropdownButtonFormField<String>(
                          value: controller.selectedTypeId.value ?? controller.types.first.id,
                          items: controller.types
                              .map((t) => DropdownMenuItem<String>(
                                    value: t.id,
                                    child: Text(t.name, style: AppUI.t(13, FontWeight.w900, AppUI.textDark)),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            controller.setSelected(v);
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF6F8FF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Placeholder لصندوق البحث', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.placeholderCtrl,
                        decoration: InputDecoration(
                          hintText: 'مدينة، فندق، شقق، قريب من...',
                          filled: true,
                          fillColor: const Color(0xFFF6F8FF),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ============================
                // ✅ Legacy (بدون حذف)
                // ============================
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الحقول (Legacy - القديم)', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 6),
                      _switchTile(
                        title: 'المدينة / المكان',
                        sub: 'يُظهر اختيار المدينة أو الموقع',
                        v: controller.showCity,
                      ),
                      _switchTile(
                        title: 'تاريخ (يوم واحد)',
                        sub: 'زي “من 21 أكتوبر” فقط',
                        v: controller.showSingleDate,
                      ),
                      _switchTile(
                        title: 'تاريخ (من - إلى)',
                        sub: 'زي “من 21 أكتوبر إلى 24 أكتوبر”',
                        v: controller.showDateRange,
                      ),
                      _switchTile(
                        title: 'عدد الضيوف',
                        sub: 'يُظهر اختيار عدد الضيوف',
                        v: controller.showGuests,
                      ),
                      _switchTile(
                        title: 'نوع المناسبة',
                        sub: 'مثال: عقد قران / حفل / اجتماع…',
                        v: controller.showEventType,
                      ),
                      _switchTile(
                        title: 'شباب / عائلات',
                        sub: 'فلتر نوع الحجز (شباب/عائلات)',
                        v: controller.showGender,
                      ),
                      _switchTile(
                        title: 'سعة (0-100)',
                        sub: 'مدى السعة (قاعات/مناسبات)',
                        v: controller.showCapacityRange,
                      ),
                      _switchTile(
                        title: 'نوع البحر',
                        sub: 'فلتر نوع البحر (استراحات مثلاً)',
                        v: controller.showSeaType,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ============================
                // ✅ NEW Dynamic Filters (من DB)
                // ============================
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الفلاتر (Dynamic - من قاعدة البيانات)',
                          style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 6),
                      Obx(() {
                        if (controller.dynamicLoading.value) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (controller.dynamicFilters.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              'لا توجد فلاتر معرفة في search_filters بعد.',
                              style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute),
                            ),
                          );
                        }

                        return Column(
                          children: controller.dynamicFilters.map(_dynamicRow).toList(),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Obx(() {
                  return SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: controller.saving.value ? null : controller.save,
                      icon: controller.saving.value
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: Text(
                        controller.saving.value ? 'جارِ الحفظ...' : 'حفظ الإعدادات',
                        style: AppUI.t(13.5, FontWeight.w900, Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppUI.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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