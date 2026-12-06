class Session {
  final int? id;
  final int eventId;
  final String topic;
  final String speaker;
  final int capacity;
  final double ticketPrice;

  const Session({
    this.id,
    required this.eventId,
    required this.topic,
    required this.speaker,
    required this.capacity,
    required this.ticketPrice,
  });

  Session copyWith({
    int? id,
    int? eventId,
    String? topic,
    String? speaker,
    int? capacity,
    double? ticketPrice,
  }) {
    return Session(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      topic: topic ?? this.topic,
      speaker: speaker ?? this.speaker,
      capacity: capacity ?? this.capacity,
      ticketPrice: ticketPrice ?? this.ticketPrice,
    );
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'event_id': eventId,
      'topic': topic,
      'speaker': speaker,
      'capacity': capacity,
      'ticket_price': ticketPrice,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Session.fromMap(Map<String, Object?> map) {
    return Session(
      id: map['id'] as int?,
      eventId: map['event_id'] as int,
      topic: map['topic'] as String,
      speaker: map['speaker'] as String,
      capacity: map['capacity'] as int,
      ticketPrice: (map['ticket_price'] as num).toDouble(),
    );
  }
}