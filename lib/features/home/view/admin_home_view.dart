import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/ui.dart';

import '../../types/view/types_list_view.dart';
import '../../amenities/view/amenities_list_view.dart';
import '../../review/view/pending_properties_view.dart';

// ✅ NEW
import '../../type_search_filter/view/type_search_filter_view.dart';

import '../controller/home_controller.dart';
import 'dashboard_view.dart';

class AdminHomeView extends GetView<HomeController> {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('أدمن احجزلي', style: AppUI.t(18, FontWeight.w900, AppUI.textDark)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: AppUI.primary),
              onPressed: () async {
                await Get.find<AuthService>().logout();
                Get.offAllNamed(AppRoutes.login);
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Obx(() {
            switch (controller.tab.value) {
              case 1:
                return const TypesListView();
              case 2:
                return const AmenitiesListView();
              case 3:
                return const PendingPropertiesView();
              case 4:
                return const TypeSearchFilterView(); // ✅ NEW
              case 0:
              default:
                return const DashboardView();
            }
          }),
        ),
        bottomNavigationBar: Obx(
          () => BottomNavigationBar(
            currentIndex: controller.tab.value,
            selectedItemColor: AppUI.primary,
            unselectedItemColor: Colors.grey.shade500,
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: AppUI.t(12, FontWeight.w900, AppUI.primary),
            unselectedLabelStyle: AppUI.t(12, FontWeight.w800, AppUI.textMute),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'لوحة'),
              BottomNavigationBarItem(icon: Icon(Icons.category_outlined), label: 'الأنواع'),
              BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_outlined), label: 'مميزات'),
              BottomNavigationBarItem(icon: Icon(Icons.pending_actions_outlined), label: 'طلبات'),
              BottomNavigationBarItem(icon: Icon(Icons.tune), label: 'فلتر البحث'), // ✅ NEW
            ],
            onTap: controller.setTab,
          ),
        ),
      ),
    );
  }
}