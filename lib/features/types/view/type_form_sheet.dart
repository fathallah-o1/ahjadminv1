import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/ui.dart';
import '../controller/types_controller.dart';
import '../data/property_type_model.dart';

class TypeFormSheet extends StatefulWidget {
  final PropertyTypeModel? edit;
  const TypeFormSheet({super.key, this.edit});

  @override
  State<TypeFormSheet> createState() => _TypeFormSheetState();
}

class _TypeFormSheetState extends State<TypeFormSheet> {
  final c = Get.find<TypesController>();
  late final TextEditingController name;
  late final TextEditingController slug;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.edit?.name ?? '');
    slug = TextEditingController(text: widget.edit?.slug ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    slug.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.edit != null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 14,
          bottom: 14 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEdit ? 'تعديل نوع' : 'إضافة نوع', style: AppUI.t(15, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 12),

              Text('الاسم', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 6),
              _Input(hint: 'مثال: فندق', controller: name),

              const SizedBox(height: 12),
              Text('Slug (إنجليزي)', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 6),
              _Input(hint: 'مثال: hotel', controller: slug),

              const SizedBox(height: 14),
              Obx(() => PrimaryButton(
                    text: isEdit ? 'حفظ التعديل' : 'إضافة',
                    loading: c.loading.value,
                    onPressed: () async {
                      final n = name.text.trim();
                      final s = slug.text.trim();
                      if (n.isEmpty || s.isEmpty) {
                        appSnack('أدخل الاسم و الـ slug');
                        return;
                      }
                      if (isEdit) {
                        await c.updateType(widget.edit!.id, name: n, slug: s);
                      } else {
                        await c.createType(name: n, slug: s);
                      }
                      if (Get.isBottomSheetOpen == true) Get.back();
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  const _Input({required this.hint, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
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
