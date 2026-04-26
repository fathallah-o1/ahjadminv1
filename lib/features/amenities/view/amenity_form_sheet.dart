import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/ui.dart';
import '../controller/amenities_controller.dart';
import '../data/amenity_model.dart';

class AmenityFormSheet extends StatefulWidget {
  final AmenityModel? edit;
  const AmenityFormSheet({super.key, this.edit});

  @override
  State<AmenityFormSheet> createState() => _AmenityFormSheetState();
}

class _AmenityFormSheetState extends State<AmenityFormSheet> {
  final c = Get.find<AmenitiesController>();
  late final TextEditingController name;
  late final TextEditingController slug;
  late final TextEditingController icon;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.edit?.name ?? '');
    slug = TextEditingController(text: widget.edit?.slug ?? '');
    icon = TextEditingController(text: widget.edit?.icon ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    slug.dispose();
    icon.dispose();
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
              Text(isEdit ? 'تعديل ميزة' : 'إضافة ميزة', style: AppUI.t(15, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 12),

              Text('الاسم', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 6),
              _Input(hint: 'مثال: واي فاي', controller: name),

              const SizedBox(height: 12),
              Text('Slug (إنجليزي)', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 6),
              _Input(hint: 'مثال: wifi', controller: slug),

              const SizedBox(height: 12),
              Text('Icon (اختياري)', style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark)),
              const SizedBox(height: 6),
              _Input(hint: 'مثال: wifi', controller: icon),

              const SizedBox(height: 14),
              Obx(() => PrimaryButton(
                    text: isEdit ? 'حفظ التعديل' : 'إضافة',
                    loading: c.loading.value,
                    onPressed: () async {
                      final n = name.text.trim();
                      final s = slug.text.trim();
                      final i = icon.text.trim();

                      if (n.isEmpty || s.isEmpty) {
                        appSnack('أدخل الاسم و الـ slug');
                        return;
                      }

                      if (isEdit) {
                        await c.updateAmenity(widget.edit!.id, name: n, slug: s, icon: i.isEmpty ? null : i);
                      } else {
                        await c.createAmenity(name: n, slug: s, icon: i.isEmpty ? null : i);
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
