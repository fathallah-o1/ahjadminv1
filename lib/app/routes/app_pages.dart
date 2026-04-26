import 'package:get/get.dart';

import '../../features/auth/binding/auth_binding.dart';
import '../../features/auth/view/login_view.dart';
import '../../features/home/binding/home_binding.dart';
import '../../features/home/view/admin_home_view.dart';
import '../../features/types/binding/types_binding.dart';
import '../../features/types/view/types_list_view.dart';
import '../../features/amenities/binding/amenities_binding.dart';
import '../../features/amenities/view/amenities_list_view.dart';
import '../../features/type_amenities/binding/type_amenities_binding.dart';
import '../../features/type_amenities/view/type_amenities_view.dart';

// ✅ NEW
import '../../features/review/binding/pending_properties_binding.dart';
import '../../features/review/view/pending_properties_view.dart';
import '../../features/review/binding/pending_property_details_binding.dart';
import '../../features/review/view/pending_property_details_view.dart';

// ✅ NEW (Search Filter Config)
import '../../features/type_search_filter/binding/type_search_filter_binding.dart';
import '../../features/type_search_filter/view/admin_search_filters_view.dart';

import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const AdminHomeView(),
      binding: HomeBinding(),
    ),

    GetPage(
      name: AppRoutes.typeAmenities,
      page: () => const TypeAmenitiesView(),
      binding: TypeAmenitiesBinding(),
    ),

    GetPage(
      name: AppRoutes.amenities,
      page: () => const AmenitiesListView(),
      binding: AmenitiesBinding(),
    ),

    GetPage(
      name: AppRoutes.types,
      page: () => const TypesListView(),
      binding: TypesBinding(),
    ),

    // ===============================
    // ✅ Pending Review Pages
    // ===============================
    GetPage(
      name: AppRoutes.pendingProperties,
      page: () => const PendingPropertiesView(),
      binding: PendingPropertiesBinding(),
    ),
    GetPage(
      name: AppRoutes.pendingPropertyDetails,
      page: () => const PendingPropertyDetailsView(),
      binding: PendingPropertyDetailsBinding(),
    ),

    // ===============================
    // ✅ NEW: Type Search Filter Page
    // ===============================
    GetPage(
      name: AppRoutes.typeSearchFilter,
      page: () => const AdminSearchFiltersView(),
      binding: TypeSearchFilterBinding(),
    ),
  ];
}