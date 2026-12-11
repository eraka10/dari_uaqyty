import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';
import '../models/intake.dart';
import '../models/medicine.dart';
import '../utils/helpers.dart';

// Тізім + деректер қайдан келгені (кэш = интернетсіз режим)
class SyncedList<T> {
  final List<T> items;
  final bool fromCache;

  const SyncedList(this.items, this.fromCache);
}

// Cloud Firestore: негізгі деректерді бұлтта сақтау және CRUD
// Құрылым: users/{uid}/medicines, users/{uid}/appointments, users/{uid}/history
class FirestoreService {
  final String uid;

  FirestoreService(this.uid);

  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _user => _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _medicines => _user.collection('medicines');
  CollectionReference<Map<String, dynamic>> get _appointments =>
      _user.collection('appointments');
  CollectionReference<Map<String, dynamic>> get _history => _user.collection('history');

  // ---------- READ: нақты уақыттағы ағындар ----------

  Stream<SyncedList<Medicine>> watchMedicines() {
    return _medicines.snapshots(includeMetadataChanges: true).map(
          (snap) => SyncedList(
            snap.docs.map((d) => Medicine.fromJson({...d.data(), 'id': d.id})).toList(),
            snap.metadata.isFromCache,
          ),
        );
  }

  Stream<SyncedList<Appointment>> watchAppointments() {
    return _appointments.snapshots(includeMetadataChanges: true).map(
          (snap) => SyncedList(
            snap.docs.map((d) => Appointment.fromJson({...d.data(), 'id': d.id})).toList(),
            snap.metadata.isFromCache,
          ),
        );
  }

  Stream<List<Intake>> watchHistory() {
    return _history
        .orderBy('takenAt', descending: true)
        .limit(300)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Intake.fromJson({...d.data(), 'id': d.id})).toList());
  }

  // ---------- CREATE / UPDATE ----------

  // Жаңа дәріні қосу немесе бар дәріні өзгерту
  Future<void> saveMedicine(Medicine m) => _medicines.doc(m.id).set(m.toJson());

  Future<void> saveAppointment(Appointment a) => _appointments.doc(a.id).set(a.toJson());

  Future<void> setAppointmentDone(Appointment a, bool done) {
    return _appointments.doc(a.id).update({'isDone': done});
  }

  // "Қабылдадым" белгісі + тарихқа жазу (бір мезетте, batch арқылы)
  Future<void> setTaken(Medicine m, bool taken) {
    final today = todayKey();
    final batch = _db.batch();
    batch.update(_medicines.doc(m.id), {
      'isTaken': taken,
      'takenDate': taken ? today : '',
    });
    final historyRef = _history.doc('${m.id}_$today');
    if (taken) {
      final record = Intake(
        id: historyRef.id,
        medicineId: m.id,
        medicineName: m.name,
        dosage: m.dosage,
        form: m.form,
        date: today,
        takenAt: DateTime.now(),
      );
      batch.set(historyRef, record.toJson());
    } else {
      batch.delete(historyRef);
    }
    return batch.commit();
  }

  // ---------- DELETE ----------

  Future<void> deleteMedicine(String id) => _medicines.doc(id).delete();

  Future<void> deleteAppointment(String id) => _appointments.doc(id).delete();
}
