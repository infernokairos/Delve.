import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/vocab_models.dart';
import '../providers/vocab_providers.dart';
import '../services/dictionary_service.dart';
import '../themes/app_themes.dart';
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
  final _notesCtrl = TextEditingController();
  final _bulkCtrl = TextEditingController();
  final _wordFocus = FocusNode();

  String _partOfSpeech = 'noun';
  bool _manualPosSelected = false;
  bool _isLookingUp = false;
  String? _autoDetectedPos;
  WordLookupResult? _lookupResult;
  Timer? _lookupDebounce;
  int _lookupSeq = 0;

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
  void initState() {
    super.initState();
    _wordCtrl.addListener(_onWordChanged);
  }

  void _onWordChanged() {
    final text = _wordCtrl.text.trim();
    _lookupDebounce?.cancel();

    if (text.isEmpty) {
      _lookupSeq++;
      setState(() {
        _manualPosSelected = false;
        _isLookingUp = false;
        _autoDetectedPos = null;
        _lookupResult = null;
      });
      return;
    }

    final quickPos = DictionaryService.guessPartOfSpeech(text);
    if (quickPos != null && !_manualPosSelected) {
      setState(() {
        _partOfSpeech = quickPos;
        _autoDetectedPos = quickPos;
      });
    }

    if (text.length < 2) {
      setState(() {
        _lookupResult = null;
        _isLookingUp = false;
      });
      return;
    }

    _lookupDebounce = Timer(const Duration(milliseconds: 420), () {
      _runLookup(text);
    });
  }

  Future<void> _runLookup(String query) async {
    final seq = ++_lookupSeq;
    if (!mounted) return;
    setState(() => _isLookingUp = true);

    final result = await DictionaryService.lookupWord(query);
    if (!mounted || seq != _lookupSeq) return;

    setState(() {
      _isLookingUp = false;
      _lookupResult = result;
      if (result.detectedPartOfSpeech != null) {
        _autoDetectedPos = result.detectedPartOfSpeech;
        if (!_manualPosSelected) {
          _partOfSpeech = result.detectedPartOfSpeech!;
        }
      }
    });
  }

  void _applySuggestion(WordMeaningSuggestion suggestion) {
    setState(() {
      _partOfSpeech = suggestion.partOfSpeech;
      _meaningCtrl.text = suggestion.meaning;
      final ex = suggestion.example ??
          (_lookupResult?.exampleSuggestions.isNotEmpty == true
              ? _lookupResult!.exampleSuggestions.first
              : null);
      if (ex != null && ex.isNotEmpty) {
        _exampleCtrl.text = ex;
      }
    });
  }

  @override
  void dispose() {
    _lookupDebounce?.cancel();
    _wordCtrl.removeListener(_onWordChanged);
    _wordCtrl.dispose();
    _meaningCtrl.dispose();
    _exampleCtrl.dispose();
    _notesCtrl.dispose();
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
          notes: _notesCtrl.text.trim(),
        );

    _lookupDebounce?.cancel();
    _lookupSeq++;
    _wordCtrl.clear();
    _meaningCtrl.clear();
    _exampleCtrl.clear();
    _notesCtrl.clear();
    setState(() {
      _manualPosSelected = false;
      _isLookingUp = false;
      _autoDetectedPos = null;
      _lookupResult = null;
    });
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
                    decoration: InputDecoration(
                      hintText: 'Word',
                      suffixIcon: _isLookingUp
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : _wordCtrl.text.trim().length >= 2
                              ? IconButton(
                                  tooltip: 'Suggest meaning & example',
                                  onPressed: () =>
                                      _runLookup(_wordCtrl.text.trim()),
                                  icon: Icon(
                                    Icons.auto_awesome_outlined,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                )
                              : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _partsOfSpeech.map((pos) {
                      final active = _partOfSpeech == pos;
                      final isDetected = _autoDetectedPos == pos;
                      final label =
                          pos[0].toUpperCase() + pos.substring(1);
                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _partOfSpeech = pos;
                            _manualPosSelected = true;
                          }),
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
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
                                if (isDetected && active) ...[
                                  const SizedBox(width: 5),
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 12,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (_lookupResult != null &&
                      _lookupResult!.suggestions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colorScheme.toneContainer(0.28),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Meaning suggestions',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final s in _lookupResult!.suggestions) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _applySuggestion(s),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: colorScheme
                                                    .primaryContainer
                                                    .withValues(alpha: 0.7),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                s.partOfSpeech,
                                                style: GoogleFonts.inter(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: colorScheme
                                                      .onPrimaryContainer,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                s.meaning,
                                                style: GoogleFonts.inter(
                                                  fontSize: 13.5,
                                                  color: colorScheme.onSurface,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (s.example != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            '"${s.example}"',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontStyle: FontStyle.italic,
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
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
                  if (_lookupResult != null &&
                      _lookupResult!.exampleSuggestions.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _lookupResult!.exampleSuggestions.map((ex) {
                        return ActionChip(
                          avatar: Icon(
                            Icons.format_quote_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          label: Text(
                            ex,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 12.5),
                          ),
                          backgroundColor: colorScheme.toneSurface(0.08),
                          side: BorderSide.none,
                          onPressed: () =>
                              setState(() => _exampleCtrl.text = ex),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesCtrl,
                    style: GoogleFonts.inter(fontSize: 14.5),
                    decoration: const InputDecoration(
                      hintText: 'Notes (optional, e.g. Telugu word)',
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
