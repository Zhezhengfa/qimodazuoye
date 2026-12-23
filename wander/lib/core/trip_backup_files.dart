import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:share_plus/share_plus.dart';

/// 行程 JSON 文件的选择与系统分享。
class TripBackupFiles {
  const TripBackupFiles();

  static const String mimeType = 'application/json';
  static const String fileExtension = 'json';

  String fileName(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}';
    return 'wander-trip-$stamp.json';
  }

  /// 打开系统文件选择器并读取 JSON 文本；用户取消时返回 null。
  Future<String?> pickJson() async {
    final group = XTypeGroup(
      label: 'JSON',
      extensions: const [fileExtension],
      mimeTypes: const [mimeType],
    );
    final file = await openFile(acceptedTypeGroups: [group]);
    if (file == null) return null;
    return file.readAsString();
  }

  /// 以 JSON 文件形式调起系统分享。
  Future<void> shareJson(String content, {DateTime? now}) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    final name = fileName(now ?? DateTime.now());
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            name: name,
            mimeType: mimeType,
          ),
        ],
        subject: name,
      ),
    );
  }
}
