import 'package:get/get.dart';
import '../controller/pending_property_details_controller.dart';

class PendingPropertyDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PendingPropertyDetailsController>(() => PendingPropertyDetailsController(), fenix: true);
  }
}
