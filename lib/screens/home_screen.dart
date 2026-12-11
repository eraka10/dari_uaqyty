import 'dart:async'; // StreamSubscription
import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/medicine.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import 'appointment_detail_screen.dart';
import 'appointment_form_screen.dart';
import 'appointments_tab.dart';
import 'history_screen.dart';
import 'medicine_detail_screen.dart';
import 'medicine_form_screen.dart';
import 'medicines_tab.dart';
import 'profile_tab.dart';
import 'today_tab.dart';

// Басты экран: Firestore деректерін тыңдап, күйді setState арқылы жаңартады
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final auth = AuthService();
  final storage = StorageService(); // Жергілікті параметрлер
  late final FirestoreService db; // Бұлттағы деректер

  StreamSubscription<SyncedList<Medicine>>? _medicinesSub;
  StreamSubscription<SyncedList<Appointment>>? _appointmentsSub;

  List<Medicine> medicines = [];
  List<Appointment> appointments = [];
  bool medicinesLoaded = false;
  bool appointmentsLoaded = false;
  bool medicinesOffline = false;
  bool appointmentsOffline = false;
  String filter = 'all';
  int tabIndex = 0;

  bool get isLoading => !medicinesLoaded || !appointmentsLoaded;
  bool get isOffline => medicinesOffline || appointmentsOffline;

  static const titles = ['', 'Менің дәрілерім', 'Дәрігерге жазылу', 'Профиль'];

  @override
  void initState() {
    super.initState();
    db = FirestoreService(auth.currentUser!.uid);

    // READ: Firestore-дағы өзгерістерді нақты уақытта тыңдау
    _medicinesSub = db.watchMedicines().listen(
      (data) {
        if (!mounted) return;
        setState(() {
          medicines = data.items;
          medicinesOffline = data.fromCache;
          medicinesLoaded = true;
        });
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => medicinesLoaded = true);
        showMessage('Дәрілерді жүктеу қатесі. Интернетті тексеріңіз');
      },
    );

    _appointmentsSub = db.watchAppointments().listen(
      (data) {
        if (!mounted) return;
        setState(() {
          appointments = data.items;
          appointmentsOffline = data.fromCache;
          appointmentsLoaded = true;
        });
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => appointmentsLoaded = true);
        showMessage('Кездесулерді жүктеу қатесі. Интернетті тексеріңіз');
      },
    );

    loadFilter();
  }

  Future<void> loadFilter() async {
    try {
      final saved = await storage.loadFilter();
      if (mounted) setState(() => filter = saved);
    } catch (_) {}
  }

  @override
  void dispose() {
    _medicinesSub?.cancel();
    _appointmentsSub?.cancel();
    super.dispose();
  }

  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Firestore-ға жазу. Интернет жоқ болса, өзгеріс кэште сақталып,
  // байланыс қалпына келгенде жіберіледі. Қате болса — хабарлама.
  Future<void> safeWrite(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      showMessage('Сақтау қатесі: деректер серверге жазылмады');
    }
  }

  Future<bool> confirm(String title, String text, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.help_outline_rounded, color: AppColors.danger, size: 32),
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Жоқ'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ================== Дәрілер: CRUD ==================

  Future<void> addMedicine() async {
    final result = await Navigator.push<Medicine>(
      context,
      MaterialPageRoute(builder: (_) => const MedicineFormScreen()),
    );
    if (result == null || !mounted) return;
    showMessage('«${result.name}» кестеге қосылды');
    safeWrite(() => db.saveMedicine(result)); // CREATE
  }

  Future<void> editMedicine(Medicine medicine) async {
    final result = await Navigator.push<Medicine>(
      context,
      MaterialPageRoute(builder: (_) => MedicineFormScreen(medicine: medicine)),
    );
    if (result == null || !mounted) return;
    showMessage('Өзгерістер сақталды');
    safeWrite(() => db.saveMedicine(result)); // UPDATE
  }

  void toggleMedicine(Medicine medicine) {
    safeWrite(() => db.setTaken(medicine, !medicine.takenToday)); // UPDATE + тарих
  }

  Future<void> deleteMedicine(Medicine medicine) async {
    final ok = await confirm('Жою', '«${medicine.name}» жойылсын ба?', 'Иә, жою');
    if (!ok || !mounted) return;
    showMessage('Дәрі жойылды');
    safeWrite(() => db.deleteMedicine(medicine.id)); // DELETE
  }

  Future<void> openMedicine(Medicine medicine) async {
    final action = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => MedicineDetailScreen(medicine: medicine)),
    );
    if (!mounted) return;
    if (action == 'edit') await editMedicine(medicine);
    if (action == 'delete') await deleteMedicine(medicine);
  }

  Future<void> changeFilter(String value) async {
    setState(() => filter = value);
    try {
      await storage.saveFilter(value); // Соңғы сүзгіні есте сақтау
    } catch (error) {
      showMessage('Сүзгіні сақтау қатесі');
    }
  }

  // ================== Кездесулер: CRUD ==================

  Future<void> addAppointment() async {
    final result = await Navigator.push<Appointment>(
      context,
      MaterialPageRoute(builder: (_) => const AppointmentFormScreen()),
    );
    if (result == null || !mounted) return;
    showMessage('Кездесу жоспарланды: ${formatDateTime(result.dateTime)}');
    safeWrite(() => db.saveAppointment(result));
  }

  Future<void> editAppointment(Appointment appointment) async {
    final result = await Navigator.push<Appointment>(
      context,
      MaterialPageRoute(builder: (_) => AppointmentFormScreen(appointment: appointment)),
    );
    if (result == null || !mounted) return;
    showMessage('Өзгерістер сақталды');
    safeWrite(() => db.saveAppointment(result));
  }

  void toggleAppointment(Appointment appointment) {
    safeWrite(() => db.setAppointmentDone(appointment, !appointment.isDone));
  }

  Future<void> deleteAppointment(Appointment appointment) async {
    final ok = await confirm('Жою', '«${appointment.doctor}» кездесуі жойылсын ба?', 'Иә, жою');
    if (!ok || !mounted) return;
    showMessage('Кездесу жойылды');
    safeWrite(() => db.deleteAppointment(appointment.id));
  }

  Future<void> openAppointment(Appointment appointment) async {
    final action = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => AppointmentDetailScreen(appointment: appointment)),
    );
    if (!mounted) return;
    if (action == 'edit') await editAppointment(appointment);
    if (action == 'delete') await deleteAppointment(appointment);
  }

  // ================== Профиль ==================

  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HistoryScreen(db: db)),
    );
  }

  Future<void> resetPassword() async {
    final email = auth.currentUser?.email ?? '';
    try {
      await auth.resetPassword(email);
      showMessage('Құпиясөзді өзгерту сілтемесі $email поштасына жіберілді');
    } catch (error) {
      showMessage(authErrorMessage(error));
    }
  }

  Future<void> logout() async {
    final ok = await confirm('Жүйеден шығу', 'Аккаунттан шығасыз ба?', 'Шығу');
    if (!ok) return;
    try {
      await auth.logout(); // AuthGate кіру экранын өзі көрсетеді
    } catch (error) {
      showMessage(authErrorMessage(error));
    }
  }

  // ================== Интерфейс ==================

  Widget buildTab() {
    switch (tabIndex) {
      case 1:
        return MedicinesTab(
          medicines: medicines,
          filter: filter,
          onFilterChanged: changeFilter,
          onToggle: toggleMedicine,
          onOpen: openMedicine,
        );
      case 2:
        return AppointmentsTab(
          appointments: appointments,
          onToggle: toggleAppointment,
          onOpen: openAppointment,
        );
      case 3:
        final user = auth.currentUser;
        return ProfileTab(
          email: user?.email ?? '',
          createdAt: user?.metadata.creationTime,
          medicinesCount: medicines.length,
          appointmentsCount: appointments.length,
          takenToday: takenCount(medicines),
          onOpenHistory: openHistory,
          onResetPassword: resetPassword,
          onLogout: logout,
        );
      default:
        return TodayTab(
          medicines: medicines,
          appointments: appointments,
          onToggle: toggleMedicine,
          onOpenMedicine: openMedicine,
          onOpenAppointment: openAppointment,
          onOpenHistory: openHistory,
        );
    }
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        if (isOffline) const OfflineBanner(),
        Expanded(child: buildTab()),
      ],
    );
  }

  Widget? buildFab() {
    if (isLoading) return null;
    if (tabIndex == 1) {
      return FloatingActionButton.extended(
        onPressed: addMedicine,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Дәрі қосу', style: TextStyle(fontWeight: FontWeight.w700)),
      );
    }
    if (tabIndex == 2) {
      return FloatingActionButton.extended(
        onPressed: addAppointment,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Жазылу', style: TextStyle(fontWeight: FontWeight.w700)),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // "Бүгін" бөлімінің өз тақырыбы бар, сондықтан AppBar көрсетілмейді
      appBar: tabIndex == 0
          ? null
          : AppBar(
              title: Text(titles[tabIndex]),
              toolbarHeight: 64,
            ),
      body: buildBody(),
      floatingActionButton: buildFab(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: tabIndex,
          onDestinationSelected: (index) => setState(() => tabIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today_rounded),
              label: 'Бүгін',
            ),
            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
              selectedIcon: Icon(Icons.medication_rounded),
              label: 'Дәрілер',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event_rounded),
              label: 'Кездесулер',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Профиль',
            ),
          ],
        ),
      ),
    );
  }
}
