class Event {
  final int? id;
  final String title;
  final String venue;
  final String eventDate;
  final String category;

  const Event({
    this.id,
    required this.title,
    required this.venue,
    required this.eventDate,
    required this.category,
  });

  Event copyWith({
    int? id,
    String? title,
    String? venue,
    String? eventDate,
    String? category,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      venue: venue ?? this.venue,
      eventDate: eventDate ?? this.eventDate,
      category: category ?? this.category,
    );
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'title': title,
      'venue': venue,
      'event_date': eventDate,
      'category': category,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Event.fromMap(Map<String, Object?> map) {
    return Event(
      id: map['id'] as int?,
      title: map['title'] as String,
      venue: map['venue'] as String,
      eventDate: map['event_date'] as String,
      category: map['category'] as String,
    );
  }
}