// No import needed for enum or classes

enum IdeaStatus { unplanned, planned, posted }

class IdeaMetrics {
  final int likes;
  final int comments;
  final int views;
  final DateTime updatedAt;

  IdeaMetrics({
    this.likes = 0,
    this.comments = 0,
    this.views = 0,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'likes': likes,
      'comments': comments,
      'views': views,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory IdeaMetrics.fromMap(Map<dynamic, dynamic> map) {
    return IdeaMetrics(
      likes: map['likes'] ?? 0,
      comments: map['comments'] ?? 0,
      views: map['views'] ?? 0,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }
}

class PlannedDetails {
  final DateTime scheduleDate;
  final String? scheduleTime;
  final String? reminderSetting;

  PlannedDetails({
    required this.scheduleDate,
    this.scheduleTime,
    this.reminderSetting,
  });

  Map<String, dynamic> toMap() {
    return {
      'scheduleDate': scheduleDate.toIso8601String(),
      'scheduleTime': scheduleTime,
      'reminderSetting': reminderSetting,
    };
  }

  factory PlannedDetails.fromMap(Map<dynamic, dynamic> map) {
    return PlannedDetails(
      scheduleDate: map['scheduleDate'] != null
          ? DateTime.parse(map['scheduleDate'])
          : DateTime.now(),
      scheduleTime: map['scheduleTime'],
      reminderSetting: map['reminderSetting'],
    );
  }
}

class ChecklistItem {
  final String title;
  final bool isDone;

  ChecklistItem({required this.title, this.isDone = false});

  Map<String, dynamic> toMap() {
    return {'title': title, 'isDone': isDone};
  }

  factory ChecklistItem.fromMap(Map<dynamic, dynamic> map) {
    return ChecklistItem(
      title: map['title'] ?? '',
      isDone: map['isDone'] ?? false,
    );
  }

  ChecklistItem copyWith({String? title, bool? isDone}) {
    return ChecklistItem(
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}

class Idea {
  final String id;
  final String title;
  final String text;
  final String? voiceUrl;
  final String? platform;
  final String? contentType;
  final IdeaStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isReused;
  final String? originalIdeaId;
  final List<IdeaMetrics>? metricsHistory;
  final PlannedDetails? plannedDetails;
  final List<String> tags;
  final String? duration;
  final String? language;
  final List<ChecklistItem> checklist;
  final String? thumbnailUrl;
  final bool skipPerformanceUpdate;

  final String? postUrl;

  Idea({
    required this.id,
    this.title = '',
    required this.text,
    this.voiceUrl,
    this.platform,
    this.contentType,
    this.status = IdeaStatus.unplanned,
    required this.createdAt,
    required this.updatedAt,
    this.isReused = false,
    this.originalIdeaId,
    this.metricsHistory,
    this.plannedDetails,
    this.tags = const [],
    this.duration,
    this.language,
    this.checklist = const [],
    this.thumbnailUrl,
    this.skipPerformanceUpdate = false,
    this.postUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'text': text,
      'voiceUrl': voiceUrl,
      'platform': platform,
      'contentType': contentType,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isReused': isReused,
      'originalIdeaId': originalIdeaId,
      'metricsHistory': metricsHistory?.map((x) => x.toMap()).toList(),
      'plannedDetails': plannedDetails?.toMap(),
      'tags': tags,
      'duration': duration,
      'language': language,
      'checklist': checklist.map((x) => x.toMap()).toList(),
      'thumbnailUrl': thumbnailUrl,
      'skipPerformanceUpdate': skipPerformanceUpdate,
      'postUrl': postUrl,
    };
  }

  factory Idea.fromMap(Map<dynamic, dynamic> map, String id) {
    IdeaStatus parseStatus(String? statusStr) {
      if (statusStr == null) return IdeaStatus.unplanned;
      try {
        return IdeaStatus.values.firstWhere(
          (e) => e.name == statusStr,
          orElse: () => IdeaStatus.unplanned,
        );
      } catch (_) {
        return IdeaStatus.unplanned;
      }
    }

    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      try {
        if (date is String) return DateTime.parse(date);
        if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
        return DateTime.now();
      } catch (_) {
        return DateTime.now();
      }
    }

    return Idea(
      id: id,
      title: map['title'] ?? '',
      text: map['text'] ?? '',
      voiceUrl: map['voiceUrl'],
      platform: map['platform'],
      contentType: map['contentType'],
      status: parseStatus(map['status']),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      isReused: map['isReused'] ?? false,
      originalIdeaId: map['originalIdeaId'],
      metricsHistory: map['metricsHistory'] != null
          ? (map['metricsHistory'] as List)
                .map((x) => IdeaMetrics.fromMap(x as Map))
                .toList()
          : null,
      plannedDetails: map['plannedDetails'] != null
          ? PlannedDetails.fromMap(map['plannedDetails'] as Map)
          : null,
      tags: List<String>.from(map['tags'] ?? []),
      duration: map['duration'],
      language: map['language'],
      checklist: map['checklist'] != null
          ? (map['checklist'] as List)
                .map((x) => ChecklistItem.fromMap(x as Map))
                .toList()
          : [],
      thumbnailUrl: map['thumbnailUrl'],
      skipPerformanceUpdate: map['skipPerformanceUpdate'] ?? false,
      postUrl: map['postUrl'],
    );
  }

  Idea copyWith({
    String? title,
    String? text,
    String? voiceUrl,
    String? platform,
    String? contentType,
    IdeaStatus? status,
    DateTime? updatedAt,
    bool? isReused,
    String? originalIdeaId,
    List<IdeaMetrics>? metricsHistory,
    PlannedDetails? plannedDetails,
    List<String>? tags,
    String? duration,
    String? language,
    List<ChecklistItem>? checklist,
    String? thumbnailUrl,
    bool? skipPerformanceUpdate,
    String? postUrl,
  }) {
    return Idea(
      id: id,
      title: title ?? this.title,
      text: text ?? this.text,
      voiceUrl: voiceUrl ?? this.voiceUrl,
      platform: platform ?? this.platform,
      contentType: contentType ?? this.contentType,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isReused: isReused ?? this.isReused,
      originalIdeaId: originalIdeaId ?? this.originalIdeaId,
      metricsHistory: metricsHistory ?? this.metricsHistory,
      plannedDetails: plannedDetails ?? this.plannedDetails,
      tags: tags ?? this.tags,
      duration: duration ?? this.duration,
      language: language ?? this.language,
      checklist: checklist ?? this.checklist,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      skipPerformanceUpdate:
          skipPerformanceUpdate ?? this.skipPerformanceUpdate,
      postUrl: postUrl ?? this.postUrl,
    );
  }

  /// Creates a new [Idea] specifically for reuse on a different platform/format.
  /// It maintains the link to the original root idea.
  Idea createReusedVersion({
    required String newId,
    required String newTitle,
    required String newText,
    required String? newPlatform,
    required String? newContentType,
    List<String>? newTags,
    List<ChecklistItem>? newChecklist,
  }) {
    final now = DateTime.now();
    return Idea(
      id: newId,
      title: newTitle,
      text: newText,
      platform: newPlatform,
      contentType: newContentType,
      createdAt: now,
      updatedAt: now,
      status: IdeaStatus.unplanned,
      isReused: true,
      originalIdeaId: originalIdeaId ?? id, // Keep track of the root idea
      tags: newTags ?? List.from(tags),
      checklist:
          newChecklist ??
          checklist.map((e) => ChecklistItem(title: e.title)).toList(),
      duration: duration,
      language: language,
      thumbnailUrl: thumbnailUrl,
      voiceUrl: voiceUrl,
    );
  }
}
