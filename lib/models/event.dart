class Event {
  final String eventId;
  final String title;
  final String description;
  final String eventType;
  final DateTime eventDate;
  final String startTime;
  final double coverCharge;
  final String status;

  Event({
    required this.eventId,
    required this.title,
    required this.description,
    required this.eventType,
    required this.eventDate,
    required this.startTime,
    required this.coverCharge,
    required this.status,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      eventId: json['event_id'],
      title: json['title'],
      description: json['description'] ?? '',
      eventType: json['event_type'],
      eventDate: DateTime.parse(json['event_date']),
      startTime: json['start_time'],
      coverCharge: double.parse(json['cover_charge'].toString()),
      status: json['status'],
    );
  }
}
