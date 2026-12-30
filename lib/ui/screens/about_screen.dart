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
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                DarNegarTheme.lapisBlue,
                                DarNegarTheme.madderCrimson,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Text(
                            'د',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              onTap: () => _openUrl(
                                'mailto:${AboutInfo.ideaAuthorEmail}',
                              ),
                              leading: Icon(
                                Icons.email_outlined,
                                color: accentColor,
                              ),
                              title: const Text(
                                'Email',
                                style: TextStyle(fontSize: 12),
                              ),
                              subtitle: Text(
                                AboutInfo.ideaAuthorEmail,
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  color: accentColor,
                                  decoration: TextDecoration.underline,
                                  decorationColor: accentColor,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Open Email',
                                    icon: const Icon(
                                      Icons.open_in_new_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () => _openUrl(
                                      'mailto:${AboutInfo.ideaAuthorEmail}',
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Copy Email',
                                    icon: const Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () => _copyField(
                                      context,
                                      'Email',
                                      AboutInfo.ideaAuthorEmail,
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
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              onTap: entry.launchTarget != null
                                  ? () => _openUrl(entry.launchTarget!)
                                  : null,
                              leading: Icon(entry.icon, color: accentColor),
                              title: Text(
                                entry.label,
                                style: const TextStyle(fontSize: 12),
                              ),
                              subtitle: Text(
                                entry.value,
                                textDirection: TextDirection.ltr,
                                style: entry.launchTarget != null
                                    ? TextStyle(
                                        color: accentColor,
                                        decoration: TextDecoration.underline,
                                        decorationColor: accentColor,
                                      )
                                    : null,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (entry.launchTarget != null)
                                    IconButton(
                                      tooltip: 'Open ${entry.label}',
                                      icon: const Icon(
                                        Icons.open_in_new_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          _openUrl(entry.launchTarget!),
                                    ),
                                  IconButton(
                                    tooltip: 'Copy ${entry.label}',
                                    icon: const Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () => _copyField(
                                      context,
                                      entry.label,
                                      entry.value,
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
