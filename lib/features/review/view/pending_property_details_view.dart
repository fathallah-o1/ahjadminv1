import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/ui.dart';
import '../controller/pending_property_details_controller.dart';

class PendingPropertyDetailsView extends GetView<PendingPropertyDetailsController> {
  const PendingPropertyDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('تفاصيل الطلب', style: AppUI.t(16, FontWeight.w900, AppUI.textDark)),
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.loading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              children: [
                if (controller.error.value != null) ...[
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        controller.error.value!,
                        style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // ====== بطاقة مختصرة ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(controller.title.value, style: AppUI.t(14.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 6),
                      Text('النوع: ${controller.typeName.value}', style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute)),
                      const SizedBox(height: 6),
                      Text('الحالة: ${controller.status.value}', style: AppUI.t(12.5, FontWeight.w900, AppUI.primary)),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ✅ ====== جميع التفاصيل (كل أعمدة الجدول) ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('جميع التفاصيل', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 10),

                      if (controller.pairs.isEmpty)
                        Text('لا توجد تفاصيل إضافية حالياً', style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute))
                      else
                        Column(
                          children: controller.pairs.map((e) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // label
                                  Expanded(
                                    flex: 4,
                                    child: Text(
                                      e.key,
                                      style: AppUI.t(12.5, FontWeight.w900, AppUI.textDark),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  // value
                                  Expanded(
                                    flex: 6,
                                    child: Text(
                                      e.value,
                                      textAlign: TextAlign.left,
                                      style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute, h: 1.35),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ====== الصور ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الصور', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),

                      if (controller.images.isEmpty)
                        Text('لا توجد صور في البيانات المعروضة حالياً', style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute))
                      else
                        Column(
                          children: controller.images.map((u) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              height: 180,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppUI.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.network(
                                u,
                                fit: BoxFit.cover,
                                // ✅ مهم: لا تخلي الصفحة تطيح لو الرابط غلط
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    color: const Color(0xFFF3F4F6),
                                    alignment: Alignment.center,
                                    child: Text('فشل تحميل الصورة', style: AppUI.t(12.5, FontWeight.w900, AppUI.textMute)),
                                  );
                                },
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const Center(child: CircularProgressIndicator());
                                },
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ====== المرافق ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المرافق', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),

                      if (controller.amenities.isEmpty)
                        Text('—', style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute))
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.amenities
                              .map((x) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE6F0FF),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: AppUI.border),
                                    ),
                                    child: Text(x, style: AppUI.t(12.2, FontWeight.w900, AppUI.primary)),
                                  ))
                              .toList(),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ====== ملاحظات ======
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ملاحظات', style: AppUI.t(13.5, FontWeight.w900, AppUI.textDark)),
                      const SizedBox(height: 8),
                      Text(
                        controller.notes.value.isEmpty ? '—' : controller.notes.value,
                        style: AppUI.t(12.5, FontWeight.w800, AppUI.textMute, h: 1.4),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppUI.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _rejectDialog(context),
                        child: Text('رفض', style: AppUI.t(13.5, FontWeight.w900, const Color(0xFFEF4444))),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppUI.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: controller.approve,
                        child: Text('موافقة', style: AppUI.t(13.5, FontWeight.w900, Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  void _rejectDialog(BuildContext context) {
    final ctrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: Text('سبب الرفض', style: AppUI.t(14, FontWeight.w900, AppUI.textDark)),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            hintText: 'اكتب السبب...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('إلغاء', style: AppUI.t(12.5, FontWeight.w900, AppUI.textMute)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () {
              final reason = ctrl.text.trim();
              Get.back();
              controller.reject(reason.isEmpty ? 'بدون سبب' : reason);
            },
            child: Text('تأكيد الرفض', style: AppUI.t(12.5, FontWeight.w900, Colors.white)),
          ),
        ],
      ),
    );
  }
}
