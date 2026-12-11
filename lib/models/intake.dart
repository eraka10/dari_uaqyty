// Қабылдау тарихының жазбасы: қай дәрі, қашан ішілді
class Intake {
  final String id; // "<medicineId>_<күн>"
  final String medicineId;
  final String medicineName;
  final String dosage;
  final String form;
  final String date; // "2026-11-18"
  final DateTime takenAt; // Нақты уақыты

  Intake({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.form,
    required this.date,
    required this.takenAt,
  });

  factory Intake.fromJson(Map<String, dynamic> json) {
    return Intake(
      id: json['id'] as String,
      medicineId: json['medicineId'] as String? ?? '',
      medicineName: json['medicineName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      form: json['form'] as String? ?? 'Таблетка',
      date: json['date'] as String? ?? '',
      takenAt: DateTime.parse(json['takenAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'dosage': dosage,
      'form': form,
      'date': date,
      'takenAt': takenAt.toIso8601String(),
    };
  }
}
