import 'learning.dart';

/// Subject groups for learner feedback sent from the account area.
enum FeedbackCategory { general, content, bug, feature }

extension FeedbackCategoryLabel on FeedbackCategory {
  LocalizedText get categoryLabel {
    switch (this) {
      case FeedbackCategory.general:
        return const LocalizedText('General', 'பொது');
      case FeedbackCategory.content:
        return const LocalizedText('Lesson content', 'பாட உள்ளடக்கம்');
      case FeedbackCategory.bug:
        return const LocalizedText('Something broken', 'செயலிழப்பு');
      case FeedbackCategory.feature:
        return const LocalizedText('Feature idea', 'புதிய அம்ச யோசனை');
    }
  }
}

/// Triage state managed from the admin panel.
enum FeedbackStatus { newFeedback, reviewing, resolved }

/// One piece of local learner feedback stored on this device.
class FeedbackEntry {
  const FeedbackEntry({
    required this.id,
    required this.category,
    required this.message,
    required this.createdAt,
    this.authorEmail,
    this.status = FeedbackStatus.newFeedback,
    this.adminNote,
  });

  final String id;
  final FeedbackCategory category;
  final String message;
  final DateTime createdAt;
  final String? authorEmail;
  final FeedbackStatus status;
  final String? adminNote;

  FeedbackEntry copyWith({
    FeedbackStatus? status,
    String? adminNote,
    bool clearAdminNote = false,
  }) {
    return FeedbackEntry(
      id: id,
      category: category,
      message: message,
      createdAt: createdAt,
      authorEmail: authorEmail,
      status: status ?? this.status,
      adminNote: clearAdminNote ? null : (adminNote ?? this.adminNote),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.name,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
    'authorEmail': authorEmail,
    'status': status.name,
    'adminNote': adminNote,
  };

  static FeedbackEntry? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final categoryName = json['category'];
    final message = json['message'];
    final createdAtRaw = json['createdAt'];
    if (id is! String ||
        id.isEmpty ||
        categoryName is! String ||
        message is! String ||
        message.trim().isEmpty ||
        createdAtRaw is! String) {
      return null;
    }
    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) return null;

    FeedbackCategory? category;
    for (final value in FeedbackCategory.values) {
      if (value.name == categoryName) category = value;
    }
    if (category == null) return null;

    var status = FeedbackStatus.newFeedback;
    final statusName = json['status'];
    for (final value in FeedbackStatus.values) {
      if (value.name == statusName) status = value;
    }

    final author = json['authorEmail'];
    final note = json['adminNote'];
    return FeedbackEntry(
      id: id,
      category: category,
      message: message,
      createdAt: createdAt,
      authorEmail: author is String && author.trim().isNotEmpty
          ? author.trim()
          : null,
      status: status,
      adminNote: note is String && note.trim().isNotEmpty ? note.trim() : null,
    );
  }

  LocalizedText get categoryLabel {
    switch (category) {
      case FeedbackCategory.general:
        return const LocalizedText('General', 'பொது');
      case FeedbackCategory.content:
        return const LocalizedText('Lesson content', 'பாட உள்ளடக்கம்');
      case FeedbackCategory.bug:
        return const LocalizedText('Something broken', 'செயலிழப்பு');
      case FeedbackCategory.feature:
        return const LocalizedText('Feature idea', 'புதிய அம்ச யோசனை');
    }
  }
}
