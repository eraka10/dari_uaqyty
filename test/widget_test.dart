import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:dari_uaqyty/models/appointment.dart';
import 'package:dari_uaqyty/models/drug_info.dart';
import 'package:dari_uaqyty/models/medicine.dart';
import 'package:dari_uaqyty/utils/helpers.dart';

// Модельдер мен бизнес-логиканы тексеру (Firebase қажет емес)
void main() {
  Medicine med(String id, String time, {bool taken = false, String name = ''}) => Medicine(
        id: id,
        name: name.isEmpty ? 'Дәрі $id' : name,
        dosage: '1 таблетка',
        form: 'Таблетка',
        time: time,
        isTaken: taken,
        takenDate: taken ? todayKey() : '',
      );

  test('Medicine: toJson -> jsonEncode -> jsonDecode -> fromJson', () {
    final original = med('1', '08:30', taken: true);
    final restored = Medicine.fromJson(jsonDecode(jsonEncode(original.toJson())));
    expect(restored.name, original.name);
    expect(restored.minutes, 510);
    expect(restored.takenToday, true);
  });

  test('Кешегі белгі бүгін есептелмейді', () {
    final m = med('1', '08:00')
      ..isTaken = true
      ..takenDate = '2000-01-01';
    expect(m.takenToday, false);
  });

  test('Appointment: күн мен уақыт JSON арқылы сақталады', () {
    final a = Appointment(
      id: '1',
      doctor: 'Ахметова Г.С.',
      specialty: 'Терапевт',
      clinic: '№3 емхана',
      dateTime: DateTime(2026, 12, 1, 10, 30),
    );
    final restored = Appointment.fromJson(jsonDecode(jsonEncode(a.toJson())));
    expect(restored.dateTime, DateTime(2026, 12, 1, 10, 30));
  });

  test('Сұрыптау, санау, сүзгі', () {
    final list = [med('a', '20:00'), med('b', '08:00', taken: true), med('c', '13:00')];
    expect(sortByTime(list).map((m) => m.time).toList(), ['08:00', '13:00', '20:00']);
    expect(takenCount(list), 1);
    expect(filterMedicines(list, 'notTaken').length, 2);
    expect(nextMedicine(list)!.time, '13:00');
  });

  test('Іздеу', () {
    final list = [med('a', '08:00', name: 'Парацетамол'), med('b', '09:00', name: 'Ибупрофен')];
    expect(searchMedicines(list, 'пара').length, 1);
    expect(searchMedicines(list, '').length, 2);
  });

  test('Валидация: email және латын әріптері', () {
    expect(isValidEmail('test@mail.com'), true);
    expect(isValidEmail('test@'), false);
    expect(isLatin('ibuprofen'), true);
    expect(isLatin('ибупрофен'), false);
  });

  test('DrugInfo: openFDA JSON жауабын оқу', () {
    final json = {
      'openfda': {
        'brand_name': ['Advil'],
        'generic_name': ['IBUPROFEN'],
      },
      'purpose': ['Pain reliever'],
    };
    final info = DrugInfo.fromJson(json);
    expect(info.brandName, 'Advil');
    expect(info.purpose, 'Pain reliever');
    expect(info.warnings, '');
  });
}
