import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/data/packs.dart';
import '../../core/tokens.dart';

/// P13 · 离线城市包管理（在 P12 进入）。
class OfflinePacksPage extends StatefulWidget {
  const OfflinePacksPage({super.key});

  static const route = '/packs';
  static const tokyoPackId = 'tokyo';

  @override
  State<OfflinePacksPage> createState() => _OfflinePacksPageState();
}

class _OfflinePacksPageState extends State<OfflinePacksPage> {
  late PackController _packs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _packs = ServicesScope.of(context).packs;
    _packs.addListener(_onPackChanged);
    if (_packs.manifests.isEmpty && !_packs.loadingManifest) {
      _packs.loadManifest();
    }
  }

  @override
  void dispose() {
    _packs.removeListener(_onPackChanged);
    super.dispose();
  }

  void _onPackChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _confirmDelete(CityPackManifest manifest) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('pack_delete_title')),
        content: Text(dialogContext.tr('pack_delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.tr('pack_delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) await _packs.remove(manifest.id);
  }

  String _formatDate(DateTime time) {
    final month = time.month.toString().padLeft(2, '0');
    final day = time.day.toString().padLeft(2, '0');
    return '${time.year}-$month-$day';
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('packs_title')),
      ),
      body: AnimatedBuilder(
        animation: _packs,
        builder: (context, _) {
          if (_packs.loadingManifest && _packs.manifests.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_packs.manifests.isEmpty) {
            return _PackErrorState(
              message: context.tr('pack_manifest_error'),
              onRetry: () => _packs.loadManifest(force: true),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              WSize.pagePadding,
              WSpace.x2,
              WSize.pagePadding,
              WSpace.x5,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: WSpace.x3),
                child: Text(
                  context.tr('packs_desc'),
                  style: WType.body.copyWith(color: scheme.outline),
                ),
              ),
              for (final manifest in _packs.manifests)
                Padding(
                  padding: const EdgeInsets.only(bottom: WSpace.x3),
                  child: _PackCard(
                    manifest: manifest,
                    state: _packs.state(manifest.id),
                    formatDate: _formatDate,
                    formatSize: _formatSize,
                    onDownload: () => _packs.download(manifest.id),
                    onDelete: () => _confirmDelete(manifest),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PackErrorState extends StatelessWidget {
  const _PackErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WSize.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined,
                size: WSpace.x6, color: scheme.outline),
            const SizedBox(height: WSpace.x3),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WType.body.copyWith(color: scheme.outline),
            ),
            const SizedBox(height: WSpace.x4),
            SizedBox(
              width: 160,
              child: FilledButton(
                onPressed: onRetry,
                child: Text(
                  context.tr('retry'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.manifest,
    required this.state,
    required this.formatDate,
    required this.formatSize,
    required this.onDownload,
    required this.onDelete,
  });

  final CityPackManifest manifest;
  final PackState state;
  final String Function(DateTime) formatDate;
  final String Function(int) formatSize;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metadata = state.metadata;
    final isDownloading = state.status == PackStatus.downloading;
    final isInstalled = state.status == PackStatus.installed;
    final isFailed = state.status == PackStatus.failed;
    final sizeBytes = metadata?.sizeBytes ?? manifest.sizeBytes;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(WSpace.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr(manifest.cityKey),
                    style: WType.title.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _StatusPill(status: state.status),
              ],
            ),
            const SizedBox(height: WSpace.x2),
            _MetaLine(
              label: context.tr('pack_version'),
              value: manifest.version,
            ),
            const SizedBox(height: WSpace.x1),
            _MetaLine(
              label: context.tr('pack_size'),
              value: sizeBytes > 0 ? formatSize(sizeBytes) : '--',
            ),
            const SizedBox(height: WSpace.x1),
            _MetaLine(
              label: context.tr('pack_updated'),
              value: formatDate(manifest.updatedAt),
            ),
            if (metadata != null) ...[
              const SizedBox(height: WSpace.x1),
              _MetaLine(
                label: context.tr('pack_downloaded_at'),
                value: formatDate(metadata.downloadedAt),
              ),
              const SizedBox(height: WSpace.x1),
              _MetaLine(
                label: context.tr('pack_storage_file'),
                value: context.tr(
                  metadata.storage == 'cache'
                      ? 'pack_storage_cache'
                      : 'pack_storage_file',
                ),
              ),
            ],
            if (isDownloading) ...[
              const SizedBox(height: WSpace.x3),
              LinearProgressIndicator(
                value: state.progress,
                minHeight: 6,
                borderRadius: BorderRadius.circular(WRadius.pill),
              ),
              const SizedBox(height: WSpace.x1),
              Text(
                state.progress == null
                    ? context.tr('pack_downloading')
                    : '${(state.progress! * 100).round()}%',
                style: WType.caption.copyWith(color: scheme.primary),
              ),
            ],
            if (isFailed) ...[
              const SizedBox(height: WSpace.x2),
              Text(
                context.tr('error_msg'),
                style: WType.caption.copyWith(color: scheme.error),
              ),
            ],
            const SizedBox(height: WSpace.x3),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isInstalled)
                  Flexible(
                    child: TextButton.icon(
                      onPressed: isDownloading ? null : onDelete,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(
                        context.tr('pack_delete'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                const SizedBox(width: WSpace.x2),
                Flexible(
                  child: FilledButton.icon(
                    onPressed: isDownloading ? null : onDownload,
                    icon: Icon(
                      isFailed
                          ? Icons.refresh
                          : isInstalled
                              ? Icons.download_done
                              : Icons.download_outlined,
                      size: 18,
                    ),
                    label: Text(
                      isDownloading
                          ? context.tr('pack_downloading')
                          : isFailed
                              ? context.tr('pack_retry')
                              : isInstalled
                                  ? context.tr('pack_redownload')
                                  : context.tr('pack_download'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: WType.caption.copyWith(color: scheme.outline),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: WType.caption.copyWith(color: scheme.onSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final PackStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (text, color) = switch (status) {
      PackStatus.downloading => (
          context.tr('pack_downloading'),
          scheme.primary,
        ),
      PackStatus.installed => (
          context.tr('pack_installed'),
          scheme.secondary,
        ),
      PackStatus.failed => (
          context.tr('pack_failed'),
          scheme.error,
        ),
      PackStatus.idle => (
          context.tr('pack_available'),
          scheme.outline,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WSpace.x2,
        vertical: WSpace.x1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(color: color),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
