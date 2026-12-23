import 'pack_file_backend.dart';

class PackFileBackendImpl implements PackFileBackend {
  PackFileBackendImpl({String? rootPath});

  @override
  Future<void> write(String id, List<int> bytes) async {
    throw UnsupportedError('Web 端使用 SharedPreferences 保存城市包。');
  }

  @override
  Future<List<int>?> read(String id) async {
    throw UnsupportedError('Web 端使用 SharedPreferences 保存城市包。');
  }

  @override
  Future<void> delete(String id) async {
    throw UnsupportedError('Web 端使用 SharedPreferences 保存城市包。');
  }
}
