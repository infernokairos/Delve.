/// Core interval ladder matching the user's paper-slip cadence: 2 -> 3 -> 5 -> 9 days.
const List<int> kPacketIntervalsDays = [2, 3, 5, 9];

/// Target packet size (5-6 slips per deck).
const int kDefaultPacketCapacity = 6;

enum SlipStatus {
  inPacket,
  archived;

  static SlipStatus fromString(String? value) {
    return value == 'archived' ? SlipStatus.archived : SlipStatus.inPacket;
  }
}

class VocabSlip {
  final String id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String meaning;
  final String example;
  final String? notes;
  final String? etymology;
  final String? tag;
  final String? packetId;
  final SlipStatus status;
  final DateTime createdAt;
  final DateTime? lastReviewedAt;
  final DateTime? archivedAt;

  const VocabSlip({
    required this.id,
    required this.word,
    this.phonetic = '',
    this.partOfSpeech = 'word',
    required this.meaning,
    this.example = '',
    this.notes,
    this.etymology,
    this.tag,
    this.packetId,
    this.status = SlipStatus.inPacket,
    required this.createdAt,
    this.lastReviewedAt,
    this.archivedAt,
  });

  bool get isArchived => status == SlipStatus.archived;

  VocabSlip copyWith({
    String? id,
    String? word,
    String? phonetic,
    String? partOfSpeech,
    String? meaning,
    String? example,
    String? notes,
    bool clearNotes = false,
    String? etymology,
    bool clearEtymology = false,
    String? tag,
    bool clearTag = false,
    String? packetId,
    bool clearPacketId = false,
    SlipStatus? status,
    DateTime? createdAt,
    DateTime? lastReviewedAt,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
  }) {
    return VocabSlip(
      id: id ?? this.id,
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      meaning: meaning ?? this.meaning,
      example: example ?? this.example,
      notes: clearNotes ? null : (notes ?? this.notes),
      etymology: clearEtymology ? null : (etymology ?? this.etymology),
      tag: clearTag ? null : (tag ?? this.tag),
      packetId: clearPacketId ? null : (packetId ?? this.packetId),
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'word': word,
        'phonetic': phonetic,
        'partOfSpeech': partOfSpeech,
        'meaning': meaning,
        'example': example,
        'notes': notes,
        'etymology': etymology,
        'tag': tag,
        'packetId': packetId,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'lastReviewedAt': lastReviewedAt?.toIso8601String(),
        'archivedAt': archivedAt?.toIso8601String(),
      };

  factory VocabSlip.fromJson(Map<String, dynamic> json) {
    return VocabSlip(
      id: json['id'] as String? ?? 's_${DateTime.now().microsecondsSinceEpoch}',
      word: (json['word'] as String? ?? '').trim(),
      phonetic: (json['phonetic'] as String? ?? '').trim(),
      partOfSpeech: (json['partOfSpeech'] as String? ?? 'word').trim(),
      meaning: (json['meaning'] as String? ?? json['definition'] as String? ?? '').trim(),
      example: (json['example'] as String? ?? '').trim(),
      notes: (json['notes'] as String?)?.trim(),
      etymology: (json['etymology'] as String?)?.trim(),
      tag: (json['tag'] as String?)?.trim(),
      packetId: json['packetId'] as String?,
      status: SlipStatus.fromString(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      lastReviewedAt:
          DateTime.tryParse(json['lastReviewedAt'] as String? ?? ''),
      archivedAt: DateTime.tryParse(json['archivedAt'] as String? ?? ''),
    );
  }
}

/// A 5-6 word study packet progressing through [2, 3, 5, 9] day intervals.
class StudyPacket {
  final String id;
  final int number;
  final String? label;
  /// `isOpen == true` while collecting slips (up to 6).
  /// Once sealed, `stage` steps 0 -> 1 -> 2 -> 3 for intervals 2d, 3d, 5d, 9d.
  final bool isOpen;
  final int stage;
  final DateTime? nextReviewAt;
  final DateTime createdAt;
  final DateTime? lastReviewedAt;

  const StudyPacket({
    required this.id,
    required this.number,
    this.label,
    this.isOpen = true,
    this.stage = 0,
    this.nextReviewAt,
    required this.createdAt,
    this.lastReviewedAt,
  });

  String get displayTitle =>
      (label != null && label!.trim().isNotEmpty) ? label! : 'Deck #$number';

  int get currentIntervalDays =>
      kPacketIntervalsDays[stage.clamp(0, kPacketIntervalsDays.length - 1)];

  String get stageBadge {
    if (isOpen) return 'Filling';
    return 'Day $currentIntervalDays';
  }

  bool isDueOn(DateTime now) {
    if (isOpen) return false;
    if (nextReviewAt == null) return true;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(
      nextReviewAt!.year,
      nextReviewAt!.month,
      nextReviewAt!.day,
    );
    return !dueDay.isAfter(today);
  }

  int daysUntilDue(DateTime now) {
    if (nextReviewAt == null) return 0;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(
      nextReviewAt!.year,
      nextReviewAt!.month,
      nextReviewAt!.day,
    );
    return dueDay.difference(today).inDays;
  }

  String scheduleLabel(DateTime now) {
    if (isOpen) return 'Open';
    final diff = daysUntilDue(now);
    if (diff <= 0) return 'Due today';
    if (diff == 1) return 'Tomorrow';
    return 'In ${diff}d';
  }

  StudyPacket copyWith({
    String? id,
    int? number,
    String? label,
    bool? isOpen,
    int? stage,
    DateTime? nextReviewAt,
    bool clearNextReviewAt = false,
    DateTime? createdAt,
    DateTime? lastReviewedAt,
  }) {
    return StudyPacket(
      id: id ?? this.id,
      number: number ?? this.number,
      label: label ?? this.label,
      isOpen: isOpen ?? this.isOpen,
      stage: stage ?? this.stage,
      nextReviewAt:
          clearNextReviewAt ? null : (nextReviewAt ?? this.nextReviewAt),
      createdAt: createdAt ?? this.createdAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'label': label,
        'isOpen': isOpen,
        'stage': stage,
        'nextReviewAt': nextReviewAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'lastReviewedAt': lastReviewedAt?.toIso8601String(),
      };

  factory StudyPacket.fromJson(Map<String, dynamic> json) {
    return StudyPacket(
      id: json['id'] as String? ?? 'p_${DateTime.now().microsecondsSinceEpoch}',
      number: json['number'] as int? ?? 1,
      label: json['label'] as String?,
      isOpen: json['isOpen'] as bool? ?? true,
      stage: json['stage'] as int? ?? 0,
      nextReviewAt: DateTime.tryParse(json['nextReviewAt'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      lastReviewedAt:
          DateTime.tryParse(json['lastReviewedAt'] as String? ?? ''),
    );
  }
}

/// Active study session target in the Study tab.
enum StudySessionKind {
  archiveDraw,
  packet,
}

class ActiveStudySession {
  final StudySessionKind kind;
  final String? packetId;
  final String title;
  final List<String> slipIds;

  const ActiveStudySession({
    required this.kind,
    this.packetId,
    required this.title,
    required this.slipIds,
  });

  static String dateKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}
