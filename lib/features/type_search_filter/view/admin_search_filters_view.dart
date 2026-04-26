import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui.dart';
import '../controller/admin_search_filters_controller.dart';
import '../model/search_filter_model.dart';
import '../model/type_filter_link_model.dart';

class AdminSearchFiltersView extends GetView<AdminSearchFiltersController> {
  const AdminSearchFiltersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('إدارة فلاتر البحث', style: AppUI.t(16.5, FontWeight.w900, AppUI.textDark)),
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.loading.value && controller.types.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              children: [
                // ====== type dropdown ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('اختر نوع العقار', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: controller.selectedTypeId.value ?? (controller.types.isNotEmpty ? (controller.types.first['id'] ?? '').toString() : null),
                        items: controller.types.map((t) {
                          final id = (t['id'] ?? '').toString();
                          final name = (t['name'] ?? '').toString();
                          return DropdownMenuItem<String>(
                            value: id,
                            child: Text(name, style: AppUI.t(13, FontWeight.w900, AppUI.textDark)),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          controller.setSelectedType(v);
                        },
                        decoration: InputDecoration(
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

                // ====== linked filters for this type ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('فلاتر هذا النوع (تفعيل/ترتيب/إعدادات)', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),

                      Obx(() {
                        if (controller.linked.isEmpty) {
                          return Text('لا يوجد فلاتر مرتبطة بهذا النوع', style: AppUI.t(12, FontWeight.w800, AppUI.textMute));
                        }

                        return Column(
                          children: controller.linked.map((l) => _LinkedRow(l: l)).toList(),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ====== all filters + add button ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('كل الفلاتر (إضافة/تعديل/حذف)', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                          ),
                          IconButton(
                            onPressed: () {
                              controller.startCreateFilter();
                              _openFilterForm(context, isEdit: false);
                            },
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      Obx(() {
                        return Column(
                          children: controller.allFilters.map((f) => _FilterRow(f: f)).toList(),
                        );
                      }),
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

  void _openFilterForm(BuildContext context, {required bool isEdit}) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        child: SingleChildScrollView(
          child: Obx(() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEdit ? 'تعديل فلتر' : 'إضافة فلتر', style: AppUI.t(14.5, FontWeight.w900, AppUI.textDark)),
                const SizedBox(height: 10),

                TextField(
                  controller: controller.keyCtrl,
                  decoration: InputDecoration(
                    labelText: 'key (مثال: event_type, guests)',
                    filled: true,
                    fillColor: const Color(0xFFF6F8FF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: controller.labelCtrl,
                  decoration: InputDecoration(
                    labelText: 'العنوان (Label)',
                    filled: true,
                    fillColor: const Color(0xFFF6F8FF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  value: controller.fieldType.value,
                  items: const [
                    DropdownMenuItem(value: 'text', child: Text('text')),
                    DropdownMenuItem(value: 'number', child: Text('number')),
                    DropdownMenuItem(value: 'single_date', child: Text('single_date')),
                    DropdownMenuItem(value: 'date_range', child: Text('date_range')),
                    DropdownMenuItem(value: 'select', child: Text('select')),
                    DropdownMenuItem(value: 'multi_select', child: Text('multi_select')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    controller.fieldType.value = v;
                  },
                  decoration: InputDecoration(
                    labelText: 'نوع الحقل',
                    filled: true,
                    fillColor: const Color(0xFFF6F8FF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),

                SwitchListTile(
                  value: controller.isActive.value,
                  onChanged: (v) => controller.isActive.value = v,
                  title: Text('نشط', style: AppUI.t(13, FontWeight.w900, AppUI.textDark)),
                ),

                TextField(
                  controller: controller.optionsCtrl,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: 'options_json (JSON) - للـ select',
                    hintText: 'مثال: ["عقد قران","فرح","اجتماع"]',
                    filled: true,
                    fillColor: const Color(0xFFF6F8FF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: controller.defaultCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'default_json (JSON) اختياري',
                    filled: true,
                    fillColor: const Color(0xFFF6F8FF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: controller.saving.value ? null : () async {
                      await controller.saveFilter();
                      Get.back();
                    },
                    icon: controller.saving.value
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save),
                    label: Text(controller.saving.value ? 'جارِ الحفظ...' : 'حفظ', style: AppUI.t(13.5, FontWeight.w900, Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppUI.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _FilterRow extends GetView<AdminSearchFiltersController> {
  final SearchFilterModel f;
  const _FilterRow({required this.f});

  @override
  Widget build(BuildContext context) {
    final linked = controller.isLinked(f.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${f.label}  (${f.keyName})', style: AppUI.t(13, FontWeight.w900, AppUI.textDark)),
              ),
              if (!linked)
                IconButton(
                  onPressed: () => controller.addFilterToType(f.id),
                  icon: const Icon(Icons.add_link),
                  tooltip: 'إضافة لهذا النوع',
                ),
              IconButton(
                onPressed: () {
                  controller.startEditFilter(f);
                  // ignore: invalid_use_of_protected_member
                  (context.findAncestorWidgetOfExactType<AdminSearchFiltersView>() as dynamic)._openFilterForm(context, isEdit: true);
                },
                icon: const Icon(Icons.edit),
              ),
              IconButton(
                onPressed: () => controller.deleteFilter(f.id),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('type: ${f.fieldType} • active: ${f.isActive}', style: AppUI.t(12, FontWeight.w800, AppUI.textMute)),
        ],
      ),
    );
  }
}

class _LinkedRow extends GetView<AdminSearchFiltersController> {
  final TypeFilterLinkModel l;
  const _LinkedRow({required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('${l.filter.label} (${l.filter.keyName})', style: AppUI.t(13, FontWeight.w900, AppUI.textDark))),
              IconButton(
                onPressed: () => controller.deleteLink(l.id),
                icon: const Icon(Icons.link_off, color: Colors.red),
                tooltip: 'حذف من النوع',
              ),
            ],
          ),

          Row(
            children: [
              Expanded(
                child: SwitchListTile(
                  value: l.isEnabled,
                  onChanged: (v) async {
                    controller.openLinkEditor(l);
                    await controller.updateLink(l, enabled: v);
                  },
                  title: Text('مفعل', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: SwitchListTile(
                  value: l.isRequired,
                  onChanged: (v) async {
                    controller.openLinkEditor(l);
                    await controller.updateLink(l, required: v);
                  },
                  title: Text('إلزامي', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.linkOrderCtrl..text = '${l.sortOrder}',
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'ترتيب sort_order',
                    filled: true,
                    fillColor: const Color(0xFFF6F8FF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.saving.value
                      ? null
                      : () async {
                          controller.openLinkEditor(l);
                          await controller.updateLink(l);
                        },
                  icon: const Icon(Icons.save),
                  label: const Text('حفظ'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppUI.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          TextField(
            controller: controller.linkConfigCtrl..text = (l.configJson == null ? '' : controller.linkConfigCtrl.text),
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'config_json (JSON) خاص بهذا النوع',
              hintText: 'مثال: {"min":1,"max":10} أو {"placeholder":"ابحث..."}',
              filled: true,
              fillColor: const Color(0xFFF6F8FF),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onTap: () => controller.openLinkEditor(l),
          ),
        ],
      ),
    );
  }
}