import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/vocab_providers.dart';
import '../themes/app_fonts.dart';
import '../themes/app_themes.dart';
import '../themes/theme_provider.dart';
import '../utils/web_transfer.dart';
import '../widgets/auth_sheet.dart';

/// Commercial-grade Settings screen:
/// Account & Firebase/Cloudflare status, Data Backup (Export/Import/Reset/Clear), Appearance, and Study Slips.
class SettingsScreen extends ConsumerWidget {
  final bool embeddedInShell;

  const SettingsScreen({super.key, this.embeddedInShell = false});

  void _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    ThemeState themeState,
  ) {
    final theme = Theme.of(context);
    final currentThemes = AppThemes.getThemes(themeState.isDark);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Theme accent',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: currentThemes.map((name) {
                  final color =
                      AppThemes.getAccentColor(name, themeState.isDark);
                  final isSelected =
                      themeState.themeName.toLowerCase() == name.toLowerCase();

                  return Tooltip(
                    message: name,
                    child: InkWell(
                      onTap: () {
                        ref.read(themeProvider.notifier).setTheme(name);
                        Navigator.of(ctx).pop();
                      },
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 24,
                                color: ThemeData.estimateBrightnessForColor(
                                            color) ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTypographyPicker(
    BuildContext context,
    WidgetRef ref,
    ThemeState themeState,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Slip typography',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              for (final preset in AppFonts.presets) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    tileColor: preset.id == themeState.fontId
                        ? colorScheme.primaryContainer.withValues(alpha: 0.5)
                        : colorScheme.surfaceContainerLow,
                    title: Text(
                      preset.name,
                      style: preset.displayWordStyle(
                        fontSize: 20,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      preset.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: preset.id == themeState.fontId
                        ? Icon(Icons.check_circle_rounded,
                            color: colorScheme.primary)
                        : null,
                    onTap: () {
                      ref.read(themeProvider.notifier).setFont(preset.id);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref,
      {required bool asJson}) async {
    final notifier = ref.read(delveProvider.notifier);
    final content =
        asJson ? notifier.exportJsonString() : notifier.exportPlainTextString();
    final ext = asJson ? 'json' : 'txt';
    final downloaded = await downloadTextFile(
      filename: 'delve-slips-backup.$ext',
      content: content,
      mimeType: asJson ? 'application/json' : 'text/plain',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloaded
              ? 'Downloaded delve-slips-backup.$ext'
              : 'Export copied to clipboard.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showImportDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    bool replaceExisting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final colorScheme = Theme.of(dialogCtx).colorScheme;
          return AlertDialog(
            backgroundColor: colorScheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Text('Import slips or backup'),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: ctrl,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Paste JSON backup or "word: meaning" lines',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await pickTextFile();
                          if (picked != null && picked.isNotEmpty) {
                            ctrl.text = picked;
                          }
                        },
                        icon: const Icon(Icons.upload_file_outlined, size: 18),
                        label: const Text('Choose file'),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Checkbox(
                            value: replaceExisting,
                            onChanged: (v) => setDialogState(
                              () => replaceExisting = v ?? false,
                            ),
                          ),
                          Text(
                            'Replace all',
                            style: GoogleFonts.inter(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  final count = await ref
                      .read(delveProvider.notifier)
                      .importFromString(
                        ctrl.text,
                        replaceExisting: replaceExisting,
                      );
                  if (!context.mounted) return;
                  Navigator.of(dialogCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        count > 0
                            ? 'Imported $count ${count == 1 ? 'slip' : 'slips'}.'
                            : 'Nothing imported — check format.',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('Import'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmClearData(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Clear all slips?'),
        content: const Text(
          'This removes all slips, packets, and Archive history from this browser. Export a JSON backup first if you want to keep them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () async {
              await ref.read(delveProvider.notifier).clearAllData();
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeState = ref.watch(themeProvider);
    final auth = ref.watch(authProvider);
    final prefs = ref.watch(studyPrefsProvider);
    final delveState = ref.watch(delveProvider);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final useTwoCol = embeddedInShell && screenWidth >= 1040;

    final accountAndData = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel('ACCOUNT & CLOUD'),
        const SizedBox(height: 10),
        _SettingsGroup(
          children: [
            ListTile(
              leading: Icon(
                auth.isSignedIn
                    ? Icons.verified_user_outlined
                    : Icons.login_rounded,
                color: colorScheme.primary,
              ),
              title: Text(
                auth.isSignedIn
                    ? (auth.displayName ?? 'Signed in')
                    : 'Sign in',
              ),
              subtitle: Text(
                auth.isSignedIn
                    ? '${auth.email ?? ''} • Synced with superwave-delve'
                    : 'Firebase Auth & Firestore sync (superwave-delve)',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showAuthSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionLabel(
            'DATA & BACKUP (${delveState.slips.length} SLIPS)'),
        const SizedBox(height: 10),
        _SettingsGroup(
          children: [
            ListTile(
              leading: Icon(Icons.download_rounded, color: colorScheme.primary),
              title: const Text('Export JSON backup'),
              subtitle: const Text(
                  'Full backup of slips, packets, and Archive'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _exportBackup(context, ref, asJson: true),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: Icon(Icons.notes_rounded, color: colorScheme.primary),
              title: const Text('Export plain text'),
              subtitle: const Text('Simple "word: meaning" list'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _exportBackup(context, ref, asJson: false),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: Icon(Icons.upload_rounded, color: colorScheme.primary),
              title: const Text('Import slips or JSON'),
              subtitle: const Text(
                  'Restore a backup or batch-add words into 6-word packets'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showImportDialog(context, ref),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading:
                  Icon(Icons.delete_sweep_outlined, color: colorScheme.error),
              title: Text(
                'Clear all data',
                style: TextStyle(color: colorScheme.error),
              ),
              subtitle: const Text('Start completely fresh with an empty table'),
              onTap: () => _confirmClearData(context, ref),
            ),
          ],
        ),
      ],
    );

    final appearanceAndStudy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel('APPEARANCE'),
        const SizedBox(height: 10),
        _SettingsGroup(
          children: [
            SwitchListTile(
              secondary: Icon(
                themeState.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: colorScheme.primary,
              ),
              title: const Text('Dark mode'),
              subtitle: const Text('Switch between light and dark surface'),
              value: themeState.isDark,
              onChanged: (_) => ref.read(themeProvider.notifier).toggleMode(),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppThemes.getAccentColor(
                    themeState.themeName,
                    themeState.isDark,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              title: const Text('Theme accent'),
              subtitle: Text(themeState.themeName),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showThemePicker(context, ref, themeState),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading:
                  Icon(Icons.text_format_rounded, color: colorScheme.primary),
              title: const Text('Slip typography'),
              subtitle: Text(themeState.fontPreset.name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showTypographyPicker(context, ref, themeState),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionLabel('STUDY SLIPS'),
        const SizedBox(height: 10),
        _SettingsGroup(
          children: [
            SwitchListTile(
              secondary: Icon(Icons.record_voice_over_outlined,
                  color: colorScheme.primary),
              title: const Text('Show phonetic IPA'),
              subtitle: const Text('Display pronunciation guide on slip front'),
              value: prefs.showPhonetics,
              onChanged: (v) =>
                  ref.read(studyPrefsProvider.notifier).setShowPhonetics(v),
            ),
            const Divider(height: 1, indent: 56),
            SwitchListTile(
              secondary:
                  Icon(Icons.history_edu_rounded, color: colorScheme.primary),
              title: const Text('Show origin & roots'),
              subtitle: const Text('Include etymology on the back of slips'),
              value: prefs.showEtymology,
              onChanged: (v) =>
                  ref.read(studyPrefsProvider.notifier).setShowEtymology(v),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: useTwoCol ? 1140 : 740),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                embeddedInShell ? 36 : 24,
                embeddedInShell ? 32 : 20,
                embeddedInShell ? 36 : 24,
                48,
              ),
              children: [
                Row(
                  children: [
                    if (!embeddedInShell) ...[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: colorScheme.surfaceContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Text(
                      'Settings',
                      style: GoogleFonts.inter(
                        fontSize: embeddedInShell ? 30 : 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.9,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                if (useTwoCol)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: accountAndData),
                      const SizedBox(width: 24),
                      Expanded(child: appearanceAndStudy),
                    ],
                  )
                else ...[
                  accountAndData,
                  const SizedBox(height: 24),
                  appearanceAndStudy,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.robotoMono(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(
              alpha: 0.7,
            ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
