import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';
import '../../core/theme.dart';
import '../../core/trip_image_share.dart';
import '../../core/trips.dart';
import 'widgets/trip_share_card.dart';

/// P14 行程长图预览与系统分享。
class TripImagePreviewPage extends StatefulWidget {
  const TripImagePreviewPage({
    super.key,
    required this.entries,
    required this.lang,
    this.imageService = const TripImageShareService(),
  });

  static const route = '/trips/image';

  final List<TripEntry> entries;
  final String lang;
  final TripImageShareService imageService;

  @override
  State<TripImagePreviewPage> createState() => _TripImagePreviewPageState();
}

class _TripImagePreviewPageState extends State<TripImagePreviewPage> {
  final _cardKey = GlobalKey();
  bool _sharing = false;

  Future<void> _shareImage() async {
    if (_sharing) return;
    setState(() => _sharing = true);

    try {
      final bytes = await widget.imageService.capture(_cardKey);
      if (bytes == null) {
        if (!mounted) return;
        _showFailure();
        return;
      }

      final shared = await widget.imageService.sharePng(
        bytes,
        fileName: widget.imageService.fileName(DateTime.now()),
      );
      if (!mounted) return;
      if (!shared) _showFailure();
    } on Object {
      if (!mounted) return;
      _showFailure();
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _showFailure() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('trip_image_failed'),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('trip_image_preview')),
        actions: [
          IconButton(
            tooltip: context.tr('trip_image_share'),
            onPressed: _sharing ? null : _shareImage,
            icon: _sharing
                ? const SizedBox(
                    width: WSpace.x4,
                    height: WSpace.x4,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(WSize.pagePadding),
        children: [
          Center(
            child: Theme(
              data: WTheme.light(),
              child: RepaintBoundary(
                key: _cardKey,
                child: TripShareCard(
                  entries: widget.entries,
                  lang: widget.lang,
                ),
              ),
            ),
          ),
          const SizedBox(height: WSpace.x4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WSpace.x2),
            child: Text(
              context.tr('trip_image_hint'),
              textAlign: TextAlign.center,
              style: WType.caption.copyWith(color: scheme.outline),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
