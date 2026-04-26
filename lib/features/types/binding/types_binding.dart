import 'package:get/get.dart';
import '../controller/types_controller.dart';

class TypesBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(TypesController());
  }
}
