import 'package:equatable/equatable.dart';

class Reminder extends Equatable {
  const Reminder({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    required this.enabled,
  });

  final int id;
  final String type;
  final String title;
  final String body;
  final int hour;
  final int minute;
  final bool enabled;

  /// Stable notification id so re-scheduling a reminder replaces the
  /// previous pending notification instead of stacking a new one.
  int get notificationId => 5000 + id;

  Reminder copyWith({
    String? title,
    String? body,
    int? hour,
    int? minute,
    bool? enabled,
  }) {
    return Reminder(
      id: id,
      type: type,
      title: title ?? this.title,
      body: body ?? this.body,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  List<Object?> get props => [id, type, title, body, hour, minute, enabled];
}
