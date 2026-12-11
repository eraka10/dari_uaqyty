import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../utils/helpers.dart';
import '../widgets/appointment_card.dart';
import '../widgets/common.dart';

// "Кездесулер" бөлімі: іздеу + алдағы және өткен кездесулер
class AppointmentsTab extends StatefulWidget {
  final List<Appointment> appointments;
  final void Function(Appointment) onToggle;
  final void Function(Appointment) onOpen;

  const AppointmentsTab({
    super.key,
    required this.appointments,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appointments.isEmpty) {
      return const EmptyState(
        icon: Icons.event_note_rounded,
        title: 'Кездесулер жоқ',
        subtitle: 'Төмендегі «Жазылу» батырмасы арқылы\nдәрігерге жазылыңыз',
      );
    }

    final found = searchAppointments(widget.appointments, query);
    final upcoming = upcomingAppointments(found);
    final past = pastAppointments(found);

    Widget buildCard(Appointment a) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppointmentCard(
            appointment: a,
            onToggle: () => widget.onToggle(a),
            onTap: () => widget.onOpen(a),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
      children: [
        SearchField(
          controller: searchController,
          hint: 'Дәрігер, мамандық немесе емхана...',
          onChanged: (value) => setState(() => query = value),
        ),
        if (found.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Ештеңе табылмады',
            subtitle: '«$query» сұранысы бойынша кездесу жоқ',
          )
        else ...[
          SectionHeader(title: 'Алдағы', trailing: '${upcoming.length}', top: 20),
          if (upcoming.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Алдағы кездесу жоқ'),
            ),
          ...upcoming.map(buildCard),
          if (past.isNotEmpty) ...[
            SectionHeader(title: 'Өткен', trailing: '${past.length}', top: 16),
            ...past.map(buildCard),
          ],
        ],
      ],
    );
  }
}
