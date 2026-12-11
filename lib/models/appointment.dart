// Дәрігерге жазылу (медициналық кездесу) моделі
class Appointment {
  final String id; // Бірегей идентификатор
  String doctor; // Дәрігердің аты-жөні
  String specialty; // Мамандығы: Терапевт, Стоматолог...
  String clinic; // Емхана / кабинет
  DateTime dateTime; // Кездесу күні мен уақыты
  String note; // Ескертпе: "анализ нәтижесін алу"
  bool isDone; // Кездесу өтті ме

  Appointment({
    required this.id,
    required this.doctor,
    required this.specialty,
    required this.clinic,
    required this.dateTime,
    this.note = '',
    this.isDone = false,
  });

  // JSON -> Dart объектісі
  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as String,
      doctor: json['doctor'] as String,
      specialty: json['specialty'] as String? ?? 'Терапевт',
      clinic: json['clinic'] as String? ?? '',
      dateTime: DateTime.parse(json['dateTime'] as String),
      note: json['note'] as String? ?? '',
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  // Dart объектісі -> JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor': doctor,
      'specialty': specialty,
      'clinic': clinic,
      'dateTime': dateTime.toIso8601String(),
      'note': note,
      'isDone': isDone,
    };
  }
}
