import 'package:get_storage/get_storage.dart';

class StorageService {
  final _box = GetStorage();

  static const _kToken = 'admin_token';

  String? get token => _box.read<String>(_kToken);

  Future<void> setToken(String? t) async {
    if (t == null || t.isEmpty) {
      await _box.remove(_kToken);
    } else {
      await _box.write(_kToken, t);
    }
  }
}
