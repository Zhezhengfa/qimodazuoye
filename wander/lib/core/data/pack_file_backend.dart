import 'pack_file_io.dart' if (dart.library.html) 'pack_file_web.dart';

/// 城市包二进制文件的读写抽象。Web 端不会真正使用文件实现。
abstract class PackFileBackend {
  factory PackFileBackend({String? rootPath}) = PackFileBackendImpl;

  Future<void> write(String id, List<int> bytes);

  Future<List<int>?> read(String id);

  Future<void> delete(String id);
}
