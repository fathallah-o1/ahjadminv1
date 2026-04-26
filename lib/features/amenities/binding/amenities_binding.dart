import 'package:get/get.dart';
import '../controller/amenities_controller.dart';

class AmenitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AmenitiesController());
  }
}
