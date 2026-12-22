import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/tokens.dart';

/// 电脑上预览时套一层 375×812 的手机画框，看到的就是真机比例。
/// 手机上（Android/iOS）直接返回原界面，不做任何包裹。
class WDeviceFrame extends StatelessWidget {
  const WDeviceFrame({super.key, required this.child});

  final Widget child;

  bool get _isDesktop => !kIsWeb
      ? defaultTargetPlatform == TargetPlatform.windows
      : true;

  @override
  Widget build(BuildContext context) {
    if (!_isDesktop) return child;

    final size = MediaQuery.sizeOf(context);
    // 窗口比手机大不了多少时不套框，避免把内容压扁。
    if (size.width < 640) return child;

    return ColoredBox(
      color: const Color(0xFF2B2723),
      child: Center(
        child: Container(
          width: WSize.canvasW,
          height: WSize.canvasH,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(color: Color(0x66000000), blurRadius: 32, offset: Offset(0, 12)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
