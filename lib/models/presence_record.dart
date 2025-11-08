import 'dart:convert';

class PresenceRecord {
  final String id;
  final String userId;
  final String userType;
  final String turma; // NOVO CAMPO ADICIONADO
  final DateTime timestamp;
  final String photoPath;
  final String? location;

  PresenceRecord({
    required this.id,
    required this.userId,
    required this.userType,
    required this.turma, // NOVO CAMPO ADICIONADO
    required this.timestamp,
    required this.photoPath,
    this.location,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userType': userType,
      'turma': turma, // NOVO CAMPO ADICIONADO
      'timestamp': timestamp.toIso8601String(),
      'photoPath': photoPath,
      'location': location,
    };
  }

  factory PresenceRecord.fromMap(Map<String, dynamic> map) {
    return PresenceRecord(
      id: map['id'],
      userId: map['userId'],
      userType: map['userType'],
      turma: map['turma'] ?? '', // NOVO CAMPO ADICIONADO (com valor padrão)
      timestamp: DateTime.parse(map['timestamp']),
      photoPath: map['photoPath'],
      location: map['location'],
    );
  }

  String toJson() => json.encode(toMap());

  factory PresenceRecord.fromJson(String source) => PresenceRecord.fromMap(json.decode(source));
}
