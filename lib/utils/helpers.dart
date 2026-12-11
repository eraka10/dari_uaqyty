import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/medicine.dart';

// ================== Анықтамалық тізімдер ==================

const List<String> medicineForms = ['Таблетка', 'Капсула', 'Сироп', 'Тамшы', 'Укол'];

const List<String> specialties = [
  'Терапевт',
  'Педиатр',
  'Кардиолог',
  'Стоматолог',
  'Невролог',
  'Окулист',
  'Хирург',
  'Басқа',
];

// Дәрілер тізімінің сүзгілері: кілт -> жазу
const Map<String, String> medicineFilters = {
  'all': 'Барлығы',
  'taken': 'Қабылданды',
  'notTaken': 'Қабылданбады',
};

// Дәрі түрінің стилі: белгіше + түс + фон түсі
class MedStyle {
  final IconData icon;
  final Color color;
  final Color background;

  const MedStyle(this.icon, this.color, this.background);
}

MedStyle medStyle(String form) {
  switch (form) {
    case 'Капсула':
      return const MedStyle(Icons.medication_rounded, Color(0xFF9333EA), Color(0xFFF3E8FF));
    case 'Сироп':
      return const MedStyle(Icons.medication_liquid_rounded, Color(0xFFD97706), Color(0xFFFEF3C7));
    case 'Тамшы':
      return const MedStyle(Icons.water_drop_rounded, Color(0xFF0284C7), Color(0xFFE0F2FE));
    case 'Укол':
      return const MedStyle(Icons.vaccines_rounded, Color(0xFFE11D48), Color(0xFFFFE4E6));
    default: // Таблетка
      return const MedStyle(Icons.medication_outlined, Color(0xFF4F46E5), Color(0xFFEEF2FF));
  }
}

IconData formIcon(String form) => medStyle(form).icon;

const List<String> monthsShort = [
  'ҚАҢ', 'АҚП', 'НАУ', 'СӘУ', 'МАМ', 'МАУ', 'ШІЛ', 'ТАМ', 'ҚЫР', 'ҚАЗ', 'ҚАР', 'ЖЕЛ',
];

const List<String> monthsLong = [
  'қаңтар', 'ақпан', 'наурыз', 'сәуір', 'мамыр', 'маусым',
  'шілде', 'тамыз', 'қыркүйек', 'қазан', 'қараша', 'желтоқсан',
];

const List<String> weekdays = [
  'Дүйсенбі', 'Сейсенбі', 'Сәрсенбі', 'Бейсенбі', 'Жұма', 'Сенбі', 'Жексенбі',
];

// "Сәрсенбі, 18 қараша"
String formatLongDate(DateTime d) =>
    '${weekdays[d.weekday - 1]}, ${d.day} ${monthsLong[d.month - 1]}';

// ================== Күн мен уақыт ==================

String two(int n) => n.toString().padLeft(2, '0');

// Бүгінгі күннің кілті: "2026-11-18"
String todayKey() {
  final now = DateTime.now();
  return '${now.year}-${two(now.month)}-${two(now.day)}';
}

String formatDate(DateTime d) => '${two(d.day)}.${two(d.month)}.${d.year}';

String formatTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

String formatDateTime(DateTime d) => '${formatDate(d)}, ${formatTime(d)}';

String timeToString(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';

TimeOfDay stringToTime(String s) {
  final parts = s.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

// Кездесуге дейін қанша күн қалды
String daysLeftText(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'Бүгін';
  if (diff == 1) return 'Ертең';
  if (diff > 1) return '$diff күннен кейін';
  return 'Өтіп кетті';
}

// ================== Бизнес-логика (№7 практика) ==================

// Дәрілерді уақыт бойынша сұрыптау: sort() + compareTo()
List<Medicine> sortByTime(List<Medicine> list) {
  final sorted = [...list];
  sorted.sort((a, b) => a.minutes.compareTo(b.minutes));
  return sorted;
}

// Қабылданған дәрілер саны: fold()
int takenCount(List<Medicine> list) {
  return list.fold<int>(0, (sum, m) => sum + (m.takenToday ? 1 : 0));
}

// Сүзгі бойынша дәрілер: where()
List<Medicine> filterMedicines(List<Medicine> list, String filter) {
  final sorted = sortByTime(list);
  if (filter == 'taken') return sorted.where((m) => m.takenToday).toList();
  if (filter == 'notTaken') return sorted.where((m) => !m.takenToday).toList();
  return sorted;
}

// Келесі қабылданатын дәрі
Medicine? nextMedicine(List<Medicine> list) {
  final notTaken = sortByTime(list).where((m) => !m.takenToday);
  return notTaken.isEmpty ? null : notTaken.first;
}

// Дәрі уақыты өтіп кетті ме (бүгін әлі қабылданбаған)
bool isOverdue(Medicine m) {
  final now = DateTime.now();
  return !m.takenToday && m.minutes < now.hour * 60 + now.minute;
}

// Алдағы кездесулер (жақыны бірінші)
List<Appointment> upcomingAppointments(List<Appointment> list) {
  final now = DateTime.now();
  final result = list.where((a) => !a.isDone && a.dateTime.isAfter(now)).toList();
  result.sort((a, b) => a.dateTime.compareTo(b.dateTime));
  return result;
}

// Өткен немесе орындалған кездесулер (соңғысы бірінші)
List<Appointment> pastAppointments(List<Appointment> list) {
  final now = DateTime.now();
  final result = list.where((a) => a.isDone || !a.dateTime.isAfter(now)).toList();
  result.sort((a, b) => b.dateTime.compareTo(a.dateTime));
  return result;
}

// ================== Іздеу (№8 талап: іздеу және сүзгілеу) ==================

// Дәрілерді атауы, халықаралық атауы, түрі немесе ескертпесі бойынша іздеу
List<Medicine> searchMedicines(List<Medicine> list, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return list;
  return list.where((m) {
    return m.name.toLowerCase().contains(q) ||
        m.latinName.toLowerCase().contains(q) ||
        m.form.toLowerCase().contains(q) ||
        m.note.toLowerCase().contains(q);
  }).toList();
}

// Кездесулерді дәрігер, мамандық немесе емхана бойынша іздеу
List<Appointment> searchAppointments(List<Appointment> list, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return list;
  return list.where((a) {
    return a.doctor.toLowerCase().contains(q) ||
        a.specialty.toLowerCase().contains(q) ||
        a.clinic.toLowerCase().contains(q);
  }).toList();
}

// ================== Ескертулер ==================

// Уақыты өтіп кеткен, бірақ әлі қабылданбаған дәрілер
List<Medicine> overdueMedicines(List<Medicine> list) {
  return sortByTime(list).where(isOverdue).toList();
}

// Бүгін немесе ертең болатын кездесулер
List<Appointment> soonAppointments(List<Appointment> list) {
  return upcomingAppointments(list).where((a) {
    final text = daysLeftText(a.dateTime);
    return text == 'Бүгін' || text == 'Ертең';
  }).toList();
}

// Латын әріптерін тексеру (халықаралық атау үшін)
bool isLatin(String text) => RegExp(r"^[a-zA-Z\s\-]+$").hasMatch(text);

// Email форматын тексеру
bool isValidEmail(String text) => RegExp(r"^[\w.+\-]+@[\w\-]+\.[\w.\-]+$").hasMatch(text);
