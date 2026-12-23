import 'package:share_plus/share_plus.dart';

/// 行程系统分享；平台不支持或调用失败时由页面回退到复制文本。
class TripShareService {
  TripShareService._();

  static Future<bool> share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
      return true;
    } on Object {
      return false;
    }
  }
}
