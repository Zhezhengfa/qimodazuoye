import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'pack_file_backend.dart';

class PackFileBackendImpl implements PackFileBackend {
  PackFileBackendImpl({String? rootPath}) : _rootPath = rootPath;

  final String? _rootPath;

  Future<Directory> _directory() async {
    final root =
        _rootPath ?? (await getApplicationDocumentsDirectory()).path;
    final dir = Directory('$root${Platform.pathSeparator}wander_packs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _file(String id) async {
    final dir = await _directory();
    return File('${dir.path}${Platform.pathSeparator}$id.json');
  }

  @override
  Future<void> write(String id, List<int> bytes) async {
    await (await _file(id)).writeAsBytes(bytes, flush: true);
  }

  @override
  Future<List<int>?> read(String id) async {
    final target = await _file(id);
    if (!await target.exists()) return null;
    return target.readAsBytes();
  }

  @override
  Future<void> delete(String id) async {
    final target = await _file(id);
    if (await target.exists()) await target.delete();
  }
}
