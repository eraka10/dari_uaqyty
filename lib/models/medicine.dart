// Дәрі моделі (№10 практика: class, fromJson, toJson)
class Medicine {
  final String id; // Бірегей идентификатор (Firestore құжатының id-і)
  String name; // Дәрі атауы
  String latinName; // Халықаралық атауы (REST API үшін): "ibuprofen"
  String dosage; // Мөлшері: "1 таблетка", "5 мл"
  String form; // Түрі: Таблетка, Капсула, Сироп, Тамшы, Укол
  String time; // Қабылдау уақыты "08:00"
  String note; // Ескертпе: "тамақтан кейін"
  bool isTaken; // Соңғы белгі
  String takenDate; // Қай күні қабылданғаны "2026-11-18"

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.form,
    required this.time,
    this.latinName = '',
    this.note = '',
    this.isTaken = false,
    this.takenDate = '',
  });

  // JSON -> Dart объектісі (десериализация)
  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] as String,
      name: json['name'] as String,
      latinName: json['latinName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      form: json['form'] as String? ?? 'Таблетка',
      time: json['time'] as String? ?? '08:00',
      note: json['note'] as String? ?? '',
      isTaken: json['isTaken'] as bool? ?? false,
      takenDate: json['takenDate'] as String? ?? '',
    );
  }

  // Dart объектісі -> JSON (сериализация)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latinName': latinName,
      'dosage': dosage,
      'form': form,
      'time': time,
      'note': note,
      'isTaken': isTaken,
      'takenDate': takenDate,
    };
  }

  // Бүгін қабылданды ма (жаңа күн басталса, белгі өздігінен жойылады)
  bool get takenToday => isTaken && takenDate == _todayKey();

  // Уақытты минутқа айналдыру (сұрыптау үшін): "08:30" -> 510
  int get minutes {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}

String _todayKey() {
  final now = DateTime.now();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '${now.year}-$m-$d';
}
