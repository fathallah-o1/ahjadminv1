import 'package:get/get.dart';
import '../controller/home_controller.dart';

// ✅ NEW
import '../../review/controller/pending_properties_controller.dart';
import '../../type_search_filter/controller/type_search_filter_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(HomeController());

    Get.lazyPut<PendingPropertiesController>(
      () => PendingPropertiesController(),
      fenix: true,
    );

    // ✅ NEW: لأن TypeSearchFilterView تظهر داخل Tab
    Get.lazyPut<TypeSearchFilterController>(
      () => TypeSearchFilterController(),
      fenix: true,
    );
  }
}