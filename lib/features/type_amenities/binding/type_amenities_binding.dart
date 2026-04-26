import 'package:get/get.dart';
import '../controller/type_amenities_controller.dart';

class TypeAmenitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(TypeAmenitiesController());
  }
}
