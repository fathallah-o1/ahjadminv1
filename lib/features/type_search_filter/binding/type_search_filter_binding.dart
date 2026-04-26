import 'package:get/get.dart';
import '../controller/type_search_filter_controller.dart';

class TypeSearchFilterBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(TypeSearchFilterController());
  }
}