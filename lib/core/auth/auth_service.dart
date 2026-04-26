import 'package:get/get.dart';
import '../storage/storage_service.dart';

class AuthService extends GetxService {
  final StorageService _storage = Get.find();

  final RxnString token = RxnString();

  @override
  void onInit() {
    token.value = _storage.token;
    super.onInit();
  }

  Future<void> saveToken(String t) async {
    token.value = t;
    await _storage.setToken(t);
  }

  Future<void> logout() async {
    token.value = null;
    await _storage.setToken(null);
  }

  bool get isAuthed => (token.value != null && token.value!.isNotEmpty);
}
