import 'package:get/get.dart';

import '../../core/api/api_service.dart';
import '../../core/auth/auth_service.dart';
import '../../core/storage/storage_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(StorageService(), permanent: true);
    Get.put(AuthService(), permanent: true);
    Get.put(ApiService(), permanent: true);
  }
}
