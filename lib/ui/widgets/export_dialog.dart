import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/studio_controller.dart';

class ExportDialog extends StatefulWidget {
  const ExportDialog({
    super.key,
    required this.controller,
  });

  final StudioController controller;

  @override
  State<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<ExportDialog> {
  ExportFormatType? _busyFormat;

  Future<void> _handleExport(ExportFormatType format) async {
    if (_busyFormat != null) return;
    setState(() => _busyFormat = format);

    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final messenger = ScaffoldMessenger.of(context);

    try {
      final outcome = await widget.controller.exportFile(
        format,
        languageCode: langCode,
      );
      if (!mounted) return;
      if (outcome.saved) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.exportSuccess(outcome.savedLocation ?? format.name),
            ),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.exportCancelled)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportFailed(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() => _busyFormat = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.exportTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.exportSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ExportGroupHeader(
                title: l10n.exportMachineSection,
                icon: Icons.precision_manufacturing_outlined,
              ),
              _ExportItemTile(
                format: ExportFormatType.bmp8Bit,
                title: l10n.expBmp8Title,
                description: l10n.expBmp8Desc,
                badge: 'BMP',
                busy: _busyFormat == ExportFormatType.bmp8Bit,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.bmp8Bit),
              ),
              _ExportItemTile(
                format: ExportFormatType.loomCsv,
                title: l10n.expLoomCsvTitle,
                description: l10n.expLoomCsvDesc,
                badge: 'CSV',
                busy: _busyFormat == ExportFormatType.loomCsv,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.loomCsv),
              ),
              const SizedBox(height: 12),

              _ExportGroupHeader(
                title: l10n.exportHandSection,
                icon: Icons.grid_4x4_rounded,
              ),
              _ExportItemTile(
                format: ExportFormatType.weaveRleTxt,
                title: l10n.expWeaveTxtTitle,
                description: l10n.expWeaveTxtDesc,
                badge: 'TXT',
                busy: _busyFormat == ExportFormatType.weaveRleTxt,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.weaveRleTxt),
              ),
              _ExportItemTile(
                format: ExportFormatType.gridPng,
                title: l10n.expGridPngTitle,
                description: l10n.expGridPngDesc,
                badge: 'PNG',
                busy: _busyFormat == ExportFormatType.gridPng,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.gridPng),
              ),
              _ExportItemTile(
                format: ExportFormatType.gridJpg,
                title: l10n.expGridJpgTitle,
                description: l10n.expGridJpgDesc,
                badge: 'JPG',
                busy: _busyFormat == ExportFormatType.gridJpg,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.gridJpg),
              ),
              const SizedBox(height: 12),

              _ExportGroupHeader(
                title: l10n.exportTuftingSection,
                icon: Icons.polyline_rounded,
              ),
              _ExportItemTile(
                format: ExportFormatType.tuftingSvg,
                title: l10n.expTuftSvgTitle,
                description: l10n.expTuftSvgDesc,
                badge: 'SVG',
                busy: _busyFormat == ExportFormatType.tuftingSvg,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.tuftingSvg),
              ),
              const SizedBox(height: 12),

              _ExportGroupHeader(
                title: l10n.exportReportSection,
                icon: Icons.analytics_outlined,
              ),
              _ExportItemTile(
                format: ExportFormatType.pdfReport,
                title: l10n.expPdfReportTitle,
                description: l10n.expPdfReportDesc,
                badge: 'PDF',
                busy: _busyFormat == ExportFormatType.pdfReport,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.pdfReport),
              ),
              _ExportItemTile(
                format: ExportFormatType.htmlReport,
                title: '${l10n.reportTitle} (HTML / Print)',
                description: l10n.expPdfReportDesc,
                badge: 'HTML',
                busy: _busyFormat == ExportFormatType.htmlReport,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.htmlReport),
              ),
              _ExportItemTile(
                format: ExportFormatType.jsonReport,
                title: l10n.expJsonReportTitle,
                description: l10n.expJsonReportDesc,
                badge: 'JSON',
                busy: _busyFormat == ExportFormatType.jsonReport,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.jsonReport),
              ),
              _ExportItemTile(
                format: ExportFormatType.csvReport,
                title: l10n.expCsvReportTitle,
                description: l10n.expCsvReportDesc,
                badge: 'CSV',
                busy: _busyFormat == ExportFormatType.csvReport,
                disabled: _busyFormat != null,
                onTap: () => _handleExport(ExportFormatType.csvReport),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

class _ExportGroupHeader extends StatelessWidget {
  const _ExportGroupHeader({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportItemTile extends StatelessWidget {
  const _ExportItemTile({
    required this.format,
    required this.title,
    required this.description,
    required this.badge,
    required this.busy,
    required this.disabled,
    required this.onTap,
  });

  final ExportFormatType format;
  final String title;
  final String description;
  final String badge;
  final bool busy;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        enabled: !disabled,
        onTap: onTap,
        dense: true,
        leading: Container(
          width: 44,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            badge,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          description,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_rounded, size: 20),
      ),
    );
  }
}
