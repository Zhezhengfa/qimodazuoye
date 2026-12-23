import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';

/// 用户协议与隐私政策共用的长文页面。
class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({
    super.key,
    required this.titleKey,
    required this.paragraphKeys,
  });

  final String titleKey;
  final List<String> paragraphKeys;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(titleKey))),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding,
          WSpace.x3,
          WSize.pagePadding,
          WSpace.x5,
        ),
        itemCount: paragraphKeys.length,
        separatorBuilder: (_, __) => const SizedBox(height: WSpace.x3),
        itemBuilder: (context, index) => Text(
          context.tr(paragraphKeys[index]),
          style: WType.body.copyWith(color: scheme.onSurface, height: 1.6),
        ),
      ),
    );
  }
}

/// P16 · 用户协议。
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  static const route = '/terms';

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentPage(
      titleKey: 'a_terms',
      paragraphKeys: ['terms_1', 'terms_2', 'terms_3'],
    );
  }
}

/// P17 · 隐私政策。
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const route = '/privacy';

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentPage(
      titleKey: 'a_privacy',
      paragraphKeys: ['privacy_1', 'privacy_2', 'privacy_3'],
    );
  }
}
