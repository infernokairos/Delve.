import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vocab_models.dart';

/// Primary navigation index:
/// - Mobile: 0 = Today, 1 = Decks, 2 = New Slip
/// - Desktop: 0 = Today, 1 = Decks, 2 = New Slip, 3 = Archive, 4 = Settings
final currentTabProvider = StateProvider<int>((ref) => 0);

/// Persisted study & UI preferences.
class StudyPrefs {
  final bool showPhonetics;
  final bool showEtymology;
  final bool showOnboardingBanner;

  const StudyPrefs({
    this.showPhonetics = true,
    this.showEtymology = true,
    this.showOnboardingBanner = true,
  });

  StudyPrefs copyWith({
    bool? showPhonetics,
    bool? showEtymology,
    bool? showOnboardingBanner,
  }) {
    return StudyPrefs(
      showPhonetics: showPhonetics ?? this.showPhonetics,
      showEtymology: showEtymology ?? this.showEtymology,
      showOnboardingBanner: showOnboardingBanner ?? this.showOnboardingBanner,
    );
  }
}

class StudyPrefsNotifier extends StateNotifier<StudyPrefs> {
  static const _kPhonetics = 'delve_pref_phonetics';
  static const _kEtymology = 'delve_pref_etymology';
  static const _kBanner = 'delve_pref_banner';

  StudyPrefsNotifier() : super(const StudyPrefs()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      state = StudyPrefs(
        showPhonetics: p.getBool(_kPhonetics) ?? true,
        showEtymology: p.getBool(_kEtymology) ?? true,
        showOnboardingBanner: p.getBool(_kBanner) ?? true,
      );
    } catch (_) {}
  }

  Future<void> setShowPhonetics(bool value) async {
    state = state.copyWith(showPhonetics: value);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kPhonetics, value);
    } catch (_) {}
  }

  Future<void> setShowEtymology(bool value) async {
    state = state.copyWith(showEtymology: value);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kEtymology, value);
    } catch (_) {}
  }

  Future<void> dismissOnboardingBanner() async {
    state = state.copyWith(showOnboardingBanner: false);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kBanner, false);
    } catch (_) {}
  }
}

final studyPrefsProvider =
    StateNotifierProvider<StudyPrefsNotifier, StudyPrefs>(
  (ref) => StudyPrefsNotifier(),
);

class DelveState {
  final List<VocabSlip> slips;
  final List<StudyPacket> packets;
  final Set<String> achievedDates; // "yyyy-MM-dd" days when a deck was completed
  final String archiveDrawDate; // YYYY-MM-DD
  final List<String> archiveDrawSlipIds;
  final List<String> archiveCheckedIds;
  final int streakDays;
  final String lastStudyDate; // YYYY-MM-DD
  final int totalReviewsCompleted;
  final bool isLoaded;

  const DelveState({
    this.slips = const [],
    this.packets = const [],
    this.achievedDates = const {},
    this.archiveDrawDate = '',
    this.archiveDrawSlipIds = const [],
    this.archiveCheckedIds = const [],
    this.streakDays = 0,
    this.lastStudyDate = '',
    this.totalReviewsCompleted = 0,
    this.isLoaded = false,
  });

  List<VocabSlip> get archivedSlips =>
      slips.where((s) => s.isArchived).toList();

  List<VocabSlip> slipsInPacket(String packetId) =>
      slips.where((s) => !s.isArchived && s.packetId == packetId).toList();

  StudyPacket? get openPacket {
    for (final p in packets) {
      if (p.isOpen) return p;
    }
    return null;
  }

  /// Strict 1-deck-per-day rule: returns at most ONE deck scheduled for today (oldest due first).
  StudyPacket? todayDueDeck(DateTime now) {
    final due = packets
        .where((p) => p.isDueOn(now) && slipsInPacket(p.id).isNotEmpty)
        .toList()
      ..sort((a, b) {
        final aDate = a.nextReviewAt ?? a.createdAt;
        final bDate = b.nextReviewAt ?? b.createdAt;
        return aDate.compareTo(bDate);
      });
    return due.isNotEmpty ? due.first : null;
  }

  /// Sealed deck already reviewed earlier today (so the user can still view today's deck).
  StudyPacket? todayReviewedDeck(DateTime now) {
    final reviewed = packets.where((p) {
      final rev = p.lastReviewedAt;
      if (p.isOpen || rev == null || slipsInPacket(p.id).isEmpty) return false;
      return rev.year == now.year &&
          rev.month == now.month &&
          rev.day == now.day;
    }).toList()
      ..sort((a, b) => b.lastReviewedAt!.compareTo(a.lastReviewedAt!));
    return reviewed.isNotEmpty ? reviewed.first : null;
  }

  /// Nearest upcoming sealed deck.
  StudyPacket? nextScheduledDeck(DateTime now) {
    final list = scheduledDecks(now);
    return list.isNotEmpty ? list.first : null;
  }

  /// All active sealed decks sorted by next review date (excluding today's chosen 1 deck if desired, or all).
  List<StudyPacket> scheduledDecks(DateTime now) {
    final list = packets
        .where((p) => !p.isOpen && slipsInPacket(p.id).isNotEmpty)
        .toList()
      ..sort((a, b) => a.daysUntilDue(now).compareTo(b.daysUntilDue(now)));
    return list;
  }

  List<VocabSlip> get remainingArchiveDrawSlips {
    final map = {for (final s in slips) s.id: s};
    return [
      for (final id in archiveDrawSlipIds)
        if (!archiveCheckedIds.contains(id) &&
            map[id] != null &&
            map[id]!.isArchived)
          map[id]!,
    ];
  }

  List<VocabSlip> get todayArchiveDrawSlips {
    final map = {for (final s in slips) s.id: s};
    return [
      for (final id in archiveDrawSlipIds)
        if (map[id] != null) map[id]!,
    ];
  }

  DelveState copyWith({
    List<VocabSlip>? slips,
    List<StudyPacket>? packets,
    Set<String>? achievedDates,
    String? archiveDrawDate,
    List<String>? archiveDrawSlipIds,
    List<String>? archiveCheckedIds,
    int? streakDays,
    String? lastStudyDate,
    int? totalReviewsCompleted,
    bool? isLoaded,
  }) {
    return DelveState(
      slips: slips ?? this.slips,
      packets: packets ?? this.packets,
      achievedDates: achievedDates ?? this.achievedDates,
      archiveDrawDate: archiveDrawDate ?? this.archiveDrawDate,
      archiveDrawSlipIds: archiveDrawSlipIds ?? this.archiveDrawSlipIds,
      archiveCheckedIds: archiveCheckedIds ?? this.archiveCheckedIds,
      streakDays: streakDays ?? this.streakDays,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      totalReviewsCompleted:
          totalReviewsCompleted ?? this.totalReviewsCompleted,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  Map<String, dynamic> toJson() {
    final sortedAchieved = achievedDates.toList()..sort();
    return {
      'version': 3,
      'exportedAt': DateTime.now().toIso8601String(),
      'slips': slips.map((s) => s.toJson()).toList(),
      'packets': packets.map((p) => p.toJson()).toList(),
      'achievedDates': sortedAchieved,
      'archiveDrawDate': archiveDrawDate,
      'archiveDrawSlipIds': archiveDrawSlipIds,
      'archiveCheckedIds': archiveCheckedIds,
      'streakDays': streakDays,
      'lastStudyDate': lastStudyDate,
      'totalReviewsCompleted': totalReviewsCompleted,
    };
  }

  factory DelveState.fromJson(Map<String, dynamic> json) {
    final rawSlips = (json['slips'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(VocabSlip.fromJson)
        .where((s) => s.word.isNotEmpty)
        .toList();
    final rawPackets = (json['packets'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(StudyPacket.fromJson)
        .toList();
    final rawAchieved = Set<String>.from(
      json['achievedDates'] as List<dynamic>? ?? const [],
    );

    return DelveState(
      slips: rawSlips,
      packets: rawPackets,
      achievedDates: rawAchieved,
      archiveDrawDate: json['archiveDrawDate'] as String? ?? '',
      archiveDrawSlipIds: List<String>.from(
        json['archiveDrawSlipIds'] as List<dynamic>? ?? const [],
      ),
      archiveCheckedIds: List<String>.from(
        json['archiveCheckedIds'] as List<dynamic>? ?? const [],
      ),
      streakDays: json['streakDays'] as int? ?? 0,
      lastStudyDate: json['lastStudyDate'] as String? ?? '',
      totalReviewsCompleted: json['totalReviewsCompleted'] as int? ?? 0,
      isLoaded: true,
    );
  }
}

class DelveNotifier extends StateNotifier<DelveState> {
  static const _prefsKey = 'delve_workspace_v2';
  late final Future<void> _loadFuture;
  StreamSubscription<User?>? _authSub;

  DelveNotifier() : super(_buildEmptyWorkspaceState()) {
    _loadFuture = _loadFromPrefs();
    if (Firebase.apps.isNotEmpty) {
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          syncWithCloud();
        }
      });
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  static String _dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static DateTime _dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Finds the nearest calendar day >= desiredDay that has NO other scheduled deck.
  /// Enforces "only 1 deck will come for any day".
  static DateTime _findNextFreeReviewDay(
    DateTime desiredDay,
    List<StudyPacket> packets, {
    String? excludePacketId,
  }) {
    final occupied = <String>{
      for (final p in packets)
        if (!p.isOpen && p.id != excludePacketId && p.nextReviewAt != null)
          _dateKey(p.nextReviewAt!),
    };
    var candidate = _dayOnly(desiredDay);
    while (occupied.contains(_dateKey(candidate))) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  static DelveState _buildEmptyWorkspaceState() {
    final today = _dayOnly(DateTime.now());
    return DelveState(
      slips: const [],
      packets: [
        StudyPacket(
          id: 'pkt_1',
          number: 1,
          isOpen: true,
          stage: 0,
          createdAt: today,
        ),
      ],
      achievedDates: const {},
      archiveDrawDate: _dateKey(today),
      archiveDrawSlipIds: const [],
      archiveCheckedIds: const [],
      streakDays: 0,
      lastStudyDate: '',
      totalReviewsCompleted: 0,
      isLoaded: true,
    );
  }

  /// "if i missed one day, reset the deck totally":
  /// Any scheduled deck whose review date is strictly before today resets to stage 0 (Day 2)
  /// and is placed on the nearest free calendar day >= today (maintaining 1 deck/day).
  static ({DelveState state, bool changed}) _resetMissedDecksIfNeeded(
    DelveState current,
    DateTime now,
  ) {
    final today = _dayOnly(now);
    bool changed = false;
    var updatedPackets = List<StudyPacket>.from(current.packets);

    // First identify all missed decks
    final missedIds = <String>[];
    for (final p in updatedPackets) {
      if (!p.isOpen &&
          p.nextReviewAt != null &&
          current.slipsInPacket(p.id).isNotEmpty) {
        final dueDay = _dayOnly(p.nextReviewAt!);
        if (dueDay.isBefore(today)) {
          missedIds.add(p.id);
        }
      }
    }

    if (missedIds.isEmpty) {
      return (state: current, changed: false);
    }

    // Clear old overdue dates first so free-day allocation doesn't collide with them
    updatedPackets = [
      for (final p in updatedPackets)
        if (missedIds.contains(p.id)) p.copyWith(clearNextReviewAt: true) else p,
    ];

    for (final id in missedIds) {
      final freeDay = _findNextFreeReviewDay(
        today,
        updatedPackets,
        excludePacketId: id,
      );
      updatedPackets = [
        for (final p in updatedPackets)
          if (p.id == id)
            p.copyWith(
              stage: 0,
              nextReviewAt: freeDay,
            )
          else
            p,
      ];
      changed = true;
    }

    return (
      state: current.copyWith(packets: updatedPackets),
      changed: changed,
    );
  }

  static DelveState _ensureDailyArchiveDraw(DelveState current, DateTime now) {
    final todayKey = _dateKey(now);
    final archived = current.archivedSlips;

    if (archived.isEmpty) {
      return current.copyWith(
        archiveDrawDate: todayKey,
        archiveDrawSlipIds: const [],
        archiveCheckedIds: const [],
      );
    }

    if (current.archiveDrawDate == todayKey &&
        current.archiveDrawSlipIds.isNotEmpty) {
      return current;
    }

    final rng = math.Random(now.year * 10000 + now.month * 100 + now.day);
    final pool = List<VocabSlip>.from(archived)..shuffle(rng);
    pool.sort((a, b) {
      final aTime = a.lastReviewedAt ?? a.archivedAt ?? a.createdAt;
      final bTime = b.lastReviewedAt ?? b.archivedAt ?? b.createdAt;
      return aTime.compareTo(bTime);
    });

    final drawIds = pool.take(2).map((s) => s.id).toList();
    return current.copyWith(
      archiveDrawDate: todayKey,
      archiveDrawSlipIds: drawIds,
      archiveCheckedIds: const [],
    );
  }

  DelveState _bumpStreak(
    DelveState current,
    DateTime now,
    int reviewIncrement, {
    bool markDeckAchieved = true,
  }) {
    final todayKey = _dateKey(now);
    final yesterdayKey = _dateKey(now.subtract(const Duration(days: 1)));

    int nextStreak = current.streakDays;
    if (current.lastStudyDate == todayKey) {
      nextStreak = math.max(1, current.streakDays);
    } else if (current.lastStudyDate == yesterdayKey) {
      nextStreak = current.streakDays + 1;
    } else {
      nextStreak = 1;
    }

    final nextAchieved = markDeckAchieved
        ? {...current.achievedDates, todayKey}
        : current.achievedDates;

    return current.copyWith(
      achievedDates: nextAchieved,
      streakDays: nextStreak,
      lastStudyDate: todayKey,
      totalReviewsCompleted: current.totalReviewsCompleted + reviewIncrement,
    );
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = DelveState.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        final now = DateTime.now();
        final resetResult = _resetMissedDecksIfNeeded(decoded, now);
        final refreshed = _ensureDailyArchiveDraw(resetResult.state, now);
        state = refreshed;
        if (resetResult.changed ||
            refreshed.archiveDrawDate != decoded.archiveDrawDate) {
          await _saveToPrefs();
        }
        return;
      }
      await _saveToPrefs();
    } catch (_) {}
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = state.toJson();
      await prefs.setString(_prefsKey, jsonEncode(payload));
      await _pushToCloudIfSignedIn(payload);
    } catch (_) {}
  }

  Future<void> _pushToCloudIfSignedIn([Map<String, dynamic>? payload]) async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('workspace')
          .doc('state')
          .set({
        ...(payload ?? state.toJson()),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  /// Syncs local workspace state with Cloud Firestore for the signed-in user.
  Future<void> syncWithCloud() async {
    await _loadFuture;
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('workspace')
          .doc('state');
      final snap = await docRef.get();
      if (snap.exists && snap.data() != null) {
        final cloud = DelveState.fromJson(snap.data()!);
        if (cloud.slips.isNotEmpty || cloud.achievedDates.isNotEmpty) {
          final now = DateTime.now();
          final resetResult = _resetMissedDecksIfNeeded(cloud, now);
          final refreshed = _ensureDailyArchiveDraw(resetResult.state, now);
          state = refreshed;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_prefsKey, jsonEncode(refreshed.toJson()));
          return;
        }
      }
      if (state.slips.isNotEmpty || state.achievedDates.isNotEmpty) {
        await _pushToCloudIfSignedIn();
      }
    } catch (_) {}
  }

  ({StudyPacket openPacket, List<StudyPacket> packets}) _getOrCreateOpenPacket(
    List<StudyPacket> packets,
    DateTime now,
  ) {
    for (final p in packets) {
      if (p.isOpen) return (openPacket: p, packets: packets);
    }
    final nextNum = packets.isEmpty
        ? 1
        : packets.map((p) => p.number).reduce(math.max) + 1;
    final created = StudyPacket(
      id: 'pkt_${DateTime.now().microsecondsSinceEpoch}',
      number: nextNum,
      isOpen: true,
      stage: 0,
      createdAt: _dayOnly(now),
    );
    return (openPacket: created, packets: [...packets, created]);
  }

  Future<void> addSlip({
    required String word,
    required String meaning,
    String phonetic = '',
    String partOfSpeech = 'word',
    String example = '',
    String? notes,
    String? etymology,
    String? tag,
  }) async {
    final now = DateTime.now();
    final today = _dayOnly(now);

    final ensured = _getOrCreateOpenPacket(state.packets, now);
    final targetPacket = ensured.openPacket;
    var packets = ensured.packets;

    final newSlip = VocabSlip(
      id: 's_${DateTime.now().microsecondsSinceEpoch}',
      word: word.trim(),
      phonetic: phonetic.trim(),
      partOfSpeech: partOfSpeech.trim(),
      meaning: meaning.trim(),
      example: example.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      etymology: etymology?.trim().isEmpty == true ? null : etymology?.trim(),
      tag: tag?.trim().isEmpty == true ? null : tag?.trim(),
      packetId: targetPacket.id,
      status: SlipStatus.inPacket,
      createdAt: now,
    );

    final updatedSlips = [newSlip, ...state.slips];
    final countInOpen = updatedSlips
        .where((s) => !s.isArchived && s.packetId == targetPacket.id)
        .length;

    if (countInOpen >= kDefaultPacketCapacity) {
      final nextDay = _findNextFreeReviewDay(
        today.add(Duration(days: kPacketIntervalsDays[0])),
        packets,
        excludePacketId: targetPacket.id,
      );
      packets = [
        for (final p in packets)
          if (p.id == targetPacket.id)
            p.copyWith(
              isOpen: false,
              stage: 0,
              nextReviewAt: nextDay,
            )
          else
            p,
      ];
      final nextNum = packets.map((p) => p.number).reduce(math.max) + 1;
      packets.add(
        StudyPacket(
          id: 'pkt_${DateTime.now().microsecondsSinceEpoch + 1}',
          number: nextNum,
          isOpen: true,
          stage: 0,
          createdAt: today,
        ),
      );
    }

    state = state.copyWith(slips: updatedSlips, packets: packets);
    await _saveToPrefs();
  }

  Future<void> updateSlip(VocabSlip updated) async {
    state = state.copyWith(
      slips: [
        for (final s in state.slips)
          if (s.id == updated.id) updated else s,
      ],
    );
    await _saveToPrefs();
  }

  Future<void> restoreSlip(VocabSlip slip) async {
    if (state.slips.any((s) => s.id == slip.id)) return;
    state = _ensureDailyArchiveDraw(
      state.copyWith(slips: [slip, ...state.slips]),
      DateTime.now(),
    );
    await _saveToPrefs();
  }

  Future<void> moveSlipToArchive(String slipId) async {
    final now = DateTime.now();
    state = _ensureDailyArchiveDraw(
      state.copyWith(
        slips: [
          for (final s in state.slips)
            if (s.id == slipId)
              s.copyWith(
                status: SlipStatus.archived,
                clearPacketId: true,
                archivedAt: now,
              )
            else
              s,
        ],
      ),
      now,
    );
    await _saveToPrefs();
  }

  Future<void> renamePacket(String packetId, String newLabel) async {
    state = state.copyWith(
      packets: [
        for (final p in state.packets)
          if (p.id == packetId) p.copyWith(label: newLabel.trim()) else p,
      ],
    );
    await _saveToPrefs();
  }

  Future<void> sealOpenPacketNow(String packetId, {bool dueNow = true}) async {
    final now = DateTime.now();
    final today = _dayOnly(now);
    final hasSlips = state.slipsInPacket(packetId).isNotEmpty;
    if (!hasSlips) return;

    final desired = dueNow
        ? today
        : today.add(Duration(days: kPacketIntervalsDays[0]));
    final nextDay = _findNextFreeReviewDay(
      desired,
      state.packets,
      excludePacketId: packetId,
    );

    var packets = [
      for (final p in state.packets)
        if (p.id == packetId)
          p.copyWith(
            isOpen: false,
            stage: 0,
            nextReviewAt: nextDay,
          )
        else
          p,
    ];

    final ensured = _getOrCreateOpenPacket(packets, now);
    packets = ensured.packets;

    state = state.copyWith(packets: packets);
    await _saveToPrefs();
  }

  /// Completes a review pass on a Deck:
  /// - During Day 2 / Day 3 / Day 5: the deck stays together and advances to the next stage on a free calendar day.
  /// - Only AFTER cycle completion (Day 9): "Got it" slips graduate to Archive; any remaining "Not yet" slips roll into the Open Deck for another cycle.
  Future<({int graduatedCount, int rolledBackCount, int? nextIntervalDays})>
      completePacketReview(
    String packetId, {
    required Set<String> gotItIds,
    required Set<String> missedIds,
  }) async {
    final now = DateTime.now();
    final today = _dayOnly(now);
    final packet = state.packets.firstWhere(
      (p) => p.id == packetId,
      orElse: () => StudyPacket(
        id: packetId,
        number: 1,
        isOpen: false,
        stage: 0,
        createdAt: today,
      ),
    );

    final isFinalStage = packet.stage >= kPacketIntervalsDays.length - 1;
    var packets = List<StudyPacket>.from(state.packets);

    if (!isFinalStage) {
      // Mid-cycle (Day 2, Day 3, Day 5): keep the whole deck together until cycle completes.
      final nextStage = packet.stage + 1;
      final desiredDays = kPacketIntervalsDays[nextStage];
      final nextDay = _findNextFreeReviewDay(
        today.add(Duration(days: desiredDays)),
        packets,
        excludePacketId: packetId,
      );
      final actualDays = nextDay.difference(today).inDays;

      final updatedSlips = [
        for (final s in state.slips)
          if (s.packetId == packetId && !s.isArchived)
            s.copyWith(lastReviewedAt: now)
          else
            s,
      ];

      packets = [
        for (final p in packets)
          if (p.id == packetId)
            p.copyWith(
              stage: nextStage,
              lastReviewedAt: now,
              nextReviewAt: nextDay,
            )
          else
            p,
      ];

      var nextState = _ensureDailyArchiveDraw(
        state.copyWith(slips: updatedSlips, packets: packets),
        now,
      );
      nextState =
          _bumpStreak(nextState, now, gotItIds.length + missedIds.length);
      state = nextState;
      await _saveToPrefs();

      return (
        graduatedCount: 0,
        rolledBackCount: 0,
        nextIntervalDays: actualDays,
      );
    }

    // Cycle completed (Day 9): "Got it" slips graduate to Archive; missed slips roll into Open Deck.
    StudyPacket? openPacket;
    if (missedIds.isNotEmpty) {
      final ensured = _getOrCreateOpenPacket(packets, now);
      openPacket = ensured.openPacket;
      packets = ensured.packets;
    }

    int graduatedCount = 0;
    int rolledBackCount = 0;

    final updatedSlips = <VocabSlip>[];
    for (final slip in state.slips) {
      if (slip.packetId == packetId && !slip.isArchived) {
        if (missedIds.contains(slip.id)) {
          rolledBackCount++;
          updatedSlips.add(
            slip.copyWith(
              packetId: openPacket!.id,
              lastReviewedAt: now,
            ),
          );
        } else {
          graduatedCount++;
          updatedSlips.add(
            slip.copyWith(
              clearPacketId: true,
              status: SlipStatus.archived,
              lastReviewedAt: now,
              archivedAt: now,
            ),
          );
        }
      } else {
        updatedSlips.add(slip);
      }
    }

    // Retire completed deck.
    packets.removeWhere((p) => p.id == packetId);

    // Auto-seal Open Deck if rolled-back slips filled it to capacity.
    if (openPacket != null) {
      final openId = openPacket.id;
      final openCount = updatedSlips
          .where((s) => !s.isArchived && s.packetId == openId)
          .length;
      if (openCount >= kDefaultPacketCapacity) {
        final nextDay = _findNextFreeReviewDay(
          today.add(Duration(days: kPacketIntervalsDays[0])),
          packets,
          excludePacketId: openId,
        );
        packets = [
          for (final p in packets)
            if (p.id == openId)
              p.copyWith(
                isOpen: false,
                stage: 0,
                nextReviewAt: nextDay,
              )
            else
              p,
        ];
      }
    }

    var nextState = _ensureDailyArchiveDraw(
      state.copyWith(slips: updatedSlips, packets: packets),
      now,
    );
    nextState =
        _bumpStreak(nextState, now, gotItIds.length + missedIds.length);
    state = nextState;
    await _saveToPrefs();

    return (
      graduatedCount: graduatedCount,
      rolledBackCount: rolledBackCount,
      nextIntervalDays: null,
    );
  }

  Future<void> recordArchiveDrawResult(
    String slipId, {
    required bool remembered,
  }) async {
    final now = DateTime.now();
    var packets = List<StudyPacket>.from(state.packets);
    StudyPacket? openPacket;
    if (!remembered) {
      final ensured = _getOrCreateOpenPacket(packets, now);
      openPacket = ensured.openPacket;
      packets = ensured.packets;
    }

    final updatedSlips = [
      for (final s in state.slips)
        if (s.id == slipId)
          remembered
              ? s.copyWith(lastReviewedAt: now)
              : s.copyWith(
                  status: SlipStatus.inPacket,
                  packetId: openPacket!.id,
                  clearArchivedAt: true,
                  lastReviewedAt: now,
                )
        else
          s,
    ];

    final checked = {...state.archiveCheckedIds, slipId}.toList();
    var nextState = state.copyWith(
      slips: updatedSlips,
      packets: packets,
      archiveCheckedIds: checked,
    );
    nextState =
        _bumpStreak(nextState, now, 1, markDeckAchieved: false);
    state = nextState;
    await _saveToPrefs();
  }

  Future<void> deleteSlip(String slipId) async {
    final updatedSlips = state.slips.where((s) => s.id != slipId).toList();
    final updatedChecked =
        state.archiveCheckedIds.where((id) => id != slipId).toList();
    final updatedDraw =
        state.archiveDrawSlipIds.where((id) => id != slipId).toList();

    state = state.copyWith(
      slips: updatedSlips,
      archiveCheckedIds: updatedChecked,
      archiveDrawSlipIds: updatedDraw,
    );
    await _saveToPrefs();
  }

  String exportJsonString() =>
      const JsonEncoder.withIndent('  ').convert(state.toJson());

  String exportPlainTextString() {
    final lines = <String>[];
    for (final s in state.slips) {
      final statusTag = s.isArchived ? '[Archive]' : '[Deck]';
      lines.add('${s.word}: ${s.meaning} $statusTag');
    }
    return lines.join('\n');
  }

  Future<int> importFromString(String raw, {bool replaceExisting = false}) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 0;

    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic> && decoded.containsKey('slips')) {
          final incoming = DelveState.fromJson(decoded);
          if (replaceExisting) {
            state = _ensureDailyArchiveDraw(incoming, DateTime.now());
            await _saveToPrefs();
            return incoming.slips.length;
          } else {
            final existingWords = {
              for (final s in state.slips) s.word.toLowerCase(),
            };
            int added = 0;
            for (final s in incoming.slips) {
              if (existingWords.contains(s.word.toLowerCase())) continue;
              if (s.isArchived) {
                state = state.copyWith(slips: [s, ...state.slips]);
              } else {
                await addSlip(
                  word: s.word,
                  meaning: s.meaning,
                  phonetic: s.phonetic,
                  partOfSpeech: s.partOfSpeech,
                  example: s.example,
                  notes: s.notes,
                  etymology: s.etymology,
                  tag: s.tag,
                );
              }
              added++;
            }
            state = _ensureDailyArchiveDraw(state, DateTime.now());
            await _saveToPrefs();
            return added;
          }
        }
      } catch (_) {}
    }

    final lines = trimmed
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty);

    int imported = 0;
    for (final line in lines) {
      final match =
          RegExp(r'^(.+?)\s*(?:—|--|-|:|=|,|\t|\|)\s*(.+)$').firstMatch(line);
      if (match == null) continue;
      final w = match.group(1)!.trim();
      final m = match.group(2)!.trim();
      if (w.isEmpty || m.isEmpty) continue;
      await addSlip(word: w, meaning: m);
      imported++;
    }
    return imported;
  }

  Future<void> clearAllData() async {
    final today = _dayOnly(DateTime.now());
    state = DelveState(
      slips: const [],
      packets: [
        StudyPacket(
          id: 'pkt_${DateTime.now().microsecondsSinceEpoch}',
          number: 1,
          isOpen: true,
          stage: 0,
          createdAt: today,
        ),
      ],
      achievedDates: const {},
      archiveDrawDate: _dateKey(today),
      archiveDrawSlipIds: const [],
      archiveCheckedIds: const [],
      streakDays: 0,
      lastStudyDate: '',
      totalReviewsCompleted: 0,
      isLoaded: true,
    );
    await _saveToPrefs();
  }

  /// Checks and resets any decks whose scheduled day was missed.
  Future<void> applyMissedDayResets([DateTime? now]) async {
    await _loadFuture;
    final effectiveNow = now ?? DateTime.now();
    final res = _resetMissedDecksIfNeeded(state, effectiveNow);
    if (res.changed) {
      state = res.state;
      await _saveToPrefs();
    }
  }
}

final delveProvider = StateNotifierProvider<DelveNotifier, DelveState>(
  (ref) => DelveNotifier(),
);
