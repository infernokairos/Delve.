import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/vocab_models.dart';
import '../providers/vocab_providers.dart';
import '../utils/web_transfer.dart';

enum _CaptureMode { singleSlip, bulkImport }

/// Fast, friction-free Slip Capture screen (Interceptor JetScreen style):
/// Just Word, Meaning, optional Example — no nested preview boxes or field bloat.
class AddWordScreen extends ConsumerStatefulWidget {
  final bool isDesktopShell;

  const AddWordScreen({super.key, this.isDesktopShell = false});

  @override
  ConsumerState<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends ConsumerState<AddWordScreen> {
  _CaptureMode _mode = _CaptureMode.singleSlip;

  final _wordCtrl = TextEditingController();
  final _meaningCtrl = TextEditingController();
  final _exampleCtrl = TextEditingController();
  final _bulkCtrl = TextEditingController();
  final _wordFocus = FocusNode();

  String _partOfSpeech = 'noun';

  static const List<String> _partsOfSpeech = [
    'noun',
    'verb',
    'adjective',
    'adverb',
    'idiom',
    'phrase',
    'preposition',
    'conjunction',
    'pronoun',
    'interjection',
  ];

  @override
  void dispose() {
    _wordCtrl.dispose();
    _meaningCtrl.dispose();
    _exampleCtrl.dispose();
    _bulkCtrl.dispose();
    _wordFocus.dispose();
    super.dispose();
  }

  Future<void> _saveSlip() async {
    final word = _wordCtrl.text.trim();
    final meaning = _meaningCtrl.text.trim();
    if (word.isEmpty || meaning.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter both a word and its meaning.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await ref.read(delveProvider.notifier).addSlip(
          word: word,
          meaning: meaning,
          partOfSpeech: _partOfSpeech,
          example: _exampleCtrl.text.trim(),
        );

    _wordCtrl.clear();
    _meaningCtrl.clear();
    _exampleCtrl.clear();
    _wordFocus.requestFocus();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved "$word"'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _importBulk() async {
    final raw = _bulkCtrl.text.trim();
    if (raw.isEmpty) return;

    final count = await ref.read(delveProvider.notifier).importFromString(raw);
    _bulkCtrl.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Imported $count ${count == 1 ? 'slip' : 'slips'}.'
              : 'No slips found. Use "word: meaning" per line or JSON.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final state = ref.watch(delveProvider);
    final openDeck = state.openPacket;
    final openCount =
        openDeck == null ? 0 : state.slipsInPacket(openDeck.id).length;

    final bottomInset = math.max(
      MediaQuery.viewPaddingOf(context).bottom,
      MediaQuery.paddingOf(context).bottom,
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: widget.isDesktopShell ? 680 : 640),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                widget.isDesktopShell ? 40 : 24,
                widget.isDesktopShell ? 40 : 28,
                widget.isDesktopShell ? 40 : 24,
                widget.isDesktopShell ? 48 : bottomInset + 108,
              ),
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'New Slip',
                            style: GoogleFonts.inter(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -1.0,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${openDeck?.displayTitle ?? 'Deck'} • $openCount of $kDefaultPacketCapacity slips',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _ModePillSwitch(
                      selected: _mode,
                      onChanged: (m) => setState(() => _mode = m),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                if (_mode == _CaptureMode.singleSlip) ...[
                  TextField(
                    controller: _wordCtrl,
                    focusNode: _wordFocus,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Word',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _partsOfSpeech.map((pos) {
                      final active = _partOfSpeech == pos;
                      final label =
                          pos[0].toUpperCase() + pos.substring(1);
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => setState(() => _partOfSpeech = pos),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              label,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: active
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _meaningCtrl,
                    maxLines: 3,
                    style: GoogleFonts.inter(fontSize: 16),
                    decoration: const InputDecoration(
                      hintText: 'Meaning',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _exampleCtrl,
                    style: GoogleFonts.inter(fontSize: 14.5),
                    decoration: const InputDecoration(
                      hintText: 'Example sentence (optional)',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: _saveSlip,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Save Slip'),
                    ),
                  ),
                ] else ...[
                  TextField(
                    controller: _bulkCtrl,
                    maxLines: 9,
                    autofocus: true,
                    style: GoogleFonts.inter(fontSize: 14.5, height: 1.55),
                    decoration: const InputDecoration(
                      hintText:
                          'ephemeral: lasting for a very short time\nlaconic: using very few words\n\nAlso supports "-", "=", ",", or Delve JSON',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await pickTextFile();
                          if (picked != null && picked.isNotEmpty) {
                            _bulkCtrl.text = picked;
                          }
                        },
                        icon: const Icon(Icons.folder_open_outlined, size: 18),
                        label: const Text('Choose file'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _importBulk,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Import'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModePillSwitch extends StatelessWidget {
  final _CaptureMode selected;
  final ValueChanged<_CaptureMode> onChanged;

  const _ModePillSwitch({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildItem(context, _CaptureMode.singleSlip, 'Write'),
          const SizedBox(width: 4),
          _buildItem(context, _CaptureMode.bulkImport, 'Bulk'),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    _CaptureMode mode,
    String label,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final active = selected == mode;
    final fg = active
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(mode),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? colorScheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            softWrap: false,
            maxLines: 1,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
