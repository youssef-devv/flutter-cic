class Booking {
  final int? id;
  final int sessionId;
  final String attendeeName;
  final String attendeeEmail;
  final int seatsCount;
  final String status;

  const Booking({
    this.id,
    required this.sessionId,
    required this.attendeeName,
    required this.attendeeEmail,
    required this.seatsCount,
    required this.status,
  });

  Booking copyWith({
    int? id,
    int? sessionId,
    String? attendeeName,
    String? attendeeEmail,
    int? seatsCount,
    String? status,
  }) {
    return Booking(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      attendeeName: attendeeName ?? this.attendeeName,
      attendeeEmail: attendeeEmail ?? this.attendeeEmail,
      seatsCount: seatsCount ?? this.seatsCount,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'session_id': sessionId,
      'attendee_name': attendeeName,
      'attendee_email': attendeeEmail,
      'seats_count': seatsCount,
      'status': status,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Booking.fromMap(Map<String, Object?> map) {
    return Booking(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int,
      attendeeName: map['attendee_name'] as String,
      attendeeEmail: map['attendee_email'] as String,
      seatsCount: map['seats_count'] as int,
      status: map['status'] as String,
    );
  }
}