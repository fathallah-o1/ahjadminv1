import 'package:get/get.dart';

class HomeController extends GetxController {
  final tab = 0.obs;

  void setTab(int i) => tab.value = i;

  // ✅ زر Dashboard يفتح تبويب الطلبات
  void goPending() => tab.value = 3;

  // ✅ NEW: زر Dashboard يفتح تبويب فلتر البحث
  void goSearchFilter() => tab.value = 4;
}