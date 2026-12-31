import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/about_info.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final TapGestureRecognizer _storyLinkRecognizer;

  @override
  void initState() {
    super.initState();
    _storyLinkRecognizer = TapGestureRecognizer()
      ..onTap = () => _openUrl(AboutInfo.storyLinkUrl);
  }

  @override
  void dispose() {
    _storyLinkRecognizer.dispose();
    super.dispose();
  }

  void _copyField(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label copied to clipboard'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildStoryText(ThemeData theme, Color accentColor) {
    final baseStyle = theme.textTheme.bodyMedium?.copyWith(height: 1.8);
    const story = AboutInfo.appStoryFa;
    const linkLabel = AboutInfo.storyLinkLabelFa;
    final linkIndex =
        AboutInfo.storyLinkUrl.isNotEmpty && linkLabel.isNotEmpty
            ? story.indexOf(linkLabel)
            : -1;

    if (linkIndex == -1) {
      return Text(story, style: baseStyle);
    }

    final before = story.substring(0, linkIndex);
    final after = story.substring(linkIndex + linkLabel.length);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: before),
          TextSpan(
            text: linkLabel,
            style: baseStyle?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: accentColor,
            ),
            recognizer: _storyLinkRecognizer,
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final accentColor = theme.colorScheme.primary;
    final borderColor = theme.colorScheme.outlineVariant;

    final contactEntries =
        <({IconData icon, String label, String value, String? launchTarget})>[
      if (AboutInfo.email.isNotEmpty)
        (
          icon: Icons.email_outlined,
          label: 'Email',
          value: AboutInfo.email,
          launchTarget: 'mailto:${AboutInfo.email}',
        ),
      if (AboutInfo.website.isNotEmpty)
        (
          icon: Icons.language_rounded,
          label: 'Website',
          value: AboutInfo.website,
          launchTarget: AboutInfo.website,
        ),
      if (AboutInfo.github.isNotEmpty)
        (
          icon: Icons.code_rounded,
          label: 'GitHub',
          value: AboutInfo.github,
          launchTarget: AboutInfo.github,
        ),
      if (AboutInfo.linkedin.isNotEmpty)
        (
          icon: Icons.work_outline_rounded,
          label: 'LinkedIn',
          value: AboutInfo.linkedin,
          launchTarget: AboutInfo.linkedin,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aboutTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  elevation: 0,
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.55),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: DarNegarTheme.saffronGold
                                  .withValues(alpha: 0.8),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              'assets/images/darnegar_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          AboutInfo.appName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AboutInfo.appSubtitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: accentColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Chip(
                          label: Text('Version ${AboutInfo.appVersion}'),
                          visualDensity: VisualDensity.compact,
                        ),
                        if (AboutInfo.appDescription.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            AboutInfo.appDescription,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (AboutInfo.appStoryFa.isNotEmpty) ...[
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: borderColor),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'داستان شکل‌گیری',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildStoryText(theme, accentColor),
                            if (AboutInfo.storyLinkUrl.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Divider(height: 1),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                onTap: () => _openUrl(AboutInfo.storyLinkUrl),
                                leading: Icon(
                                  Icons.link_rounded,
                                  color: accentColor,
                                ),
                                title: Text(
                                  AboutInfo.storyLinkLabelFa.isNotEmpty
                                      ? AboutInfo.storyLinkLabelFa
                                      : 'Link',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                subtitle: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    AboutInfo.storyLinkUrl,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      color: accentColor,
                                      decoration: TextDecoration.underline,
                                      decorationColor: accentColor,
                                    ),
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Open link',
                                      icon: const Icon(
                                        Icons.open_in_new_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          _openUrl(AboutInfo.storyLinkUrl),
                                    ),
                                    IconButton(
                                      tooltip: 'Copy link',
                                      icon: const Icon(
                                        Icons.copy_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () => _copyField(
                                        context,
                                        AboutInfo.storyLinkLabelFa.isNotEmpty
                                            ? AboutInfo.storyLinkLabelFa
                                            : 'Link',
                                        AboutInfo.storyLinkUrl,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (AboutInfo.ideaAuthorName.isNotEmpty) ...[
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: borderColor),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Original Idea · ایده‌پرداز',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: DarNegarTheme.saffronGold
                                    .withValues(alpha: 0.2),
                                foregroundColor: DarNegarTheme.madderCrimson,
                                child: const Icon(Icons.lightbulb_outline_rounded),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AboutInfo.ideaAuthorName,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    if (AboutInfo.ideaAuthorRole.isNotEmpty)
                                      Text(
                                        AboutInfo.ideaAuthorRole,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (AboutInfo.ideaAuthorEmail.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            _ContactLinkRow(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: AboutInfo.ideaAuthorEmail,
                              accentColor: accentColor,
                              onOpen: () => _openUrl(
                                'mailto:${AboutInfo.ideaAuthorEmail}',
                              ),
                              onCopy: () => _copyField(
                                context,
                                'Email',
                                AboutInfo.ideaAuthorEmail,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: borderColor),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Developer',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  accentColor.withValues(alpha: 0.14),
                              foregroundColor: accentColor,
                              child: const Icon(Icons.person_rounded),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AboutInfo.authorName,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (AboutInfo.authorRole.isNotEmpty)
                                    Text(
                                      AboutInfo.authorRole,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (AboutInfo.authorBio.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            AboutInfo.authorBio,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        if (contactEntries.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          for (final entry in contactEntries)
                            _ContactLinkRow(
                              icon: entry.icon,
                              label: entry.label,
                              value: entry.value,
                              accentColor: accentColor,
                              onOpen: entry.launchTarget != null
                                  ? () => _openUrl(entry.launchTarget!)
                                  : null,
                              onCopy: () => _copyField(
                                context,
                                entry.label,
                                entry.value,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    Text(
                      '${AboutInfo.license} · ${AboutInfo.copyright}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: () {
                        showLicensePage(
                          context: context,
                          applicationName: AboutInfo.appName,
                          applicationVersion: AboutInfo.appVersion,
                          applicationLegalese: AboutInfo.copyright,
                        );
                      },
                      child: const Text('Open-Source Licenses'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactLinkRow extends StatelessWidget {
  const _ContactLinkRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.onCopy,
    this.onOpen,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final VoidCallback? onOpen;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: accentColor, size: 20),
            const SizedBox(width: 10),
            SizedBox(
              width: 64,
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: onOpen != null
                      ? TextStyle(
                          fontSize: 13,
                          color: accentColor,
                          decoration: TextDecoration.underline,
                          decorationColor: accentColor,
                        )
                      : const TextStyle(fontSize: 13),
                ),
              ),
            ),
            if (onOpen != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                tooltip: 'Open $label',
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                onPressed: onOpen,
              ),
            IconButton(
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              padding: EdgeInsets.zero,
              tooltip: 'Copy $label',
              icon: const Icon(Icons.copy_rounded, size: 18),
              onPressed: onCopy,
            ),
          ],
        ),
      ),
    );
  }
}