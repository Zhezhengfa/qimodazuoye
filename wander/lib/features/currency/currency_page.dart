import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/tokens.dart';

/// p8 · 汇率换算
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P8:START --> 段。
class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  static const route = '/p8';

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  static const _keys = [
    ['7', '8', '9', '⌫'],
    ['4', '5', '6', 'C'],
    ['1', '2', '3', '＝'],
  ];

  double _rate = 21.42;
  DateTime? _updatedAt;
  bool _loading = false;
  bool _hasError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadRequested) {
      _loadRequested = true;
      _loadRate();
    }
  }

  bool _loadRequested = false;

  Future<void> _loadRate() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });

    try {
      final result =
          await ServicesScope.of(context).currency.latestCnyToJpy();
      if (!mounted) return;
      setState(() {
        _rate = result.rate;
        _updatedAt = result.updatedAt;
      });
    } on Object {
      if (!mounted) return;
      setState(() => _hasError = true);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _formatTime() {
    final time = _updatedAt ?? DateTime.now();
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _raw = '1280';

  void _onKey(String key) {
    setState(() {
      if (key == 'C') {
        _raw = '';
      } else if (key == '⌫') {
        if (_raw.isNotEmpty) {
          _raw = _raw.substring(0, _raw.length - 1);
        }
      } else if (key == '＝') {
        // 已实时换算，无需额外处理。
      } else if (key == '.') {
        if (!_raw.contains('.')) {
          _raw = _raw.isEmpty ? '0.' : '$_raw.';
        }
      } else if (key == '00') {
        _raw = _raw.isEmpty || _raw == '0' ? '0' : '${_raw}00';
      } else {
        _raw = _raw == '0' ? key : '$_raw$key';
      }
    });
  }

  String get _srcText {
    if (_raw.isEmpty) return '0';
    final parts = _raw.split('.');
    final buf = StringBuffer();
    final head = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    for (var i = 0; i < head.length; i++) {
      if (i > 0 && (head.length - i) % 3 == 0) buf.write(',');
      buf.write(head[i]);
    }
    return parts.length > 1 ? '$buf.${parts[1]}' : buf.toString();
  }

  String get _dstText {
    final value = (double.tryParse(_raw.isEmpty ? '0' : _raw) ?? 0) * _rate;
    final digits = value.toStringAsFixed(0);
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  String _label(BuildContext context, String key) {
    if (key == 'C') return context.tr('k_clear');
    if (key == '＝') return context.tr('k_eq');
    return key;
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
        title: Text(context.tr('p8_title')),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadRate,
            icon: _loading
                ? const SizedBox(
                    width: WSpace.x4,
                    height: WSpace.x4,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
          const SizedBox(width: WSpace.x2),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding, WSpace.x2, WSize.pagePadding, WSpace.x5),
        child: Column(
          children: [
            _AmountCard(
              label: context.tr('from'),
              currency: context.tr('cur_cny'),
              amount: _srcText,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: WSpace.x2),
              child: IconButton(
                onPressed: () {},
                style: IconButton.styleFrom(
                  backgroundColor: scheme.surface,
                  side: BorderSide(color: scheme.outline),
                  foregroundColor: scheme.primary,
                ),
                icon: const Icon(Icons.swap_vert),
              ),
            ),
            _AmountCard(
              label: context.tr('to'),
              currency: context.tr('cur_jpy'),
              amount: _dstText,
              amountColor: scheme.secondary,
            ),
            const SizedBox(height: WSpace.x3),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '1 CNY = ${_rate.toStringAsFixed(2)} JPY',
                    style:
                        WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                Flexible(
                  child: Text(
                    _updatedAt == null
                        ? '${context.tr('updated')} ${context.tr('updated_val')}'
                        : '${context.tr('updated')} ${_formatTime()}',
                    style:
                        WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            if (_hasError) ...[
              const SizedBox(height: WSpace.x1),
              Row(
                children: [
                  Icon(Icons.wifi_off_outlined,
                      size: WSpace.x4, color: scheme.error),
                  const SizedBox(width: WSpace.x1),
                  Expanded(
                    child: Text(
                      context.tr('error_msg'),
                      style: WType.caption.copyWith(color: scheme.error),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: _loading ? null : _loadRate,
                    child: Text(context.tr('retry')),
                  ),
                ],
              ),
            ],
            const SizedBox(height: WSpace.x4),
            for (final row in _keys) ...[
              Row(
                children: [
                  for (var i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: WSpace.x2),
                    Expanded(
                      child: _KeyButton(
                        label: _label(context, row[i]),
                        outlined: i == 3,
                        onTap: () => _onKey(row[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: WSpace.x2),
            ],
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _KeyButton(label: '0', onTap: () => _onKey('0')),
                ),
                const SizedBox(width: WSpace.x2),
                Expanded(
                  child: _KeyButton(
                    label: context.tr('k_dot'),
                    onTap: () => _onKey('.'),
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                Expanded(
                  child: _KeyButton(
                    label: context.tr('k_00'),
                    onTap: () => _onKey('00'),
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

class _AmountCard extends StatelessWidget {
  const _AmountCard({
    required this.label,
    required this.currency,
    required this.amount,
    this.amountColor,
  });

  final String label;
  final String currency;
  final String amount;
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
                    label,
                    style: WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                _CurrencyChip(text: currency),
              ],
            ),
            const SizedBox(height: WSpace.x3),
            Text(
              amount,
              style: WType.h1.copyWith(
                color: amountColor ?? scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(
            horizontal: WSpace.x3, vertical: WSpace.x1),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: scheme.onSurface,
        backgroundColor: scheme.surfaceContainerHighest,
        shape: const StadiumBorder(),
        textStyle: WType.caption,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.expand_more, size: WSpace.x4, color: scheme.outline),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      type: outlined ? MaterialType.transparency : MaterialType.canvas,
      color: outlined ? null : scheme.surfaceContainerHighest,
      shape: outlined
          ? StadiumBorder(side: BorderSide(color: scheme.outline))
          : const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: WSize.tab,
          child: Center(
            child: Text(
              label,
              style: WType.title.copyWith(color: scheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
