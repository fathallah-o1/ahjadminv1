import 'package:get/get.dart';
import '../controller/pending_properties_controller.dart';

class PendingPropertiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PendingPropertiesController>(() => PendingPropertiesController(), fenix: true);
  }
}
