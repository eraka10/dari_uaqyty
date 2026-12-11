import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import '../widgets/medicine_card.dart';

// "Дәрілер" бөлімі: іздеу + сүзгі + тізім
class MedicinesTab extends StatefulWidget {
  final List<Medicine> medicines;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final void Function(Medicine) onToggle;
  final void Function(Medicine) onOpen;

  const MedicinesTab({
    super.key,
    required this.medicines,
    required this.filter,
    required this.onFilterChanged,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  State<MedicinesTab> createState() => _MedicinesTabState();
}

class _MedicinesTabState extends State<MedicinesTab> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final medicines = widget.medicines;
    if (medicines.isEmpty) {
      return const EmptyState(
        icon: Icons.medication_outlined,
        title: 'Дәрілер тізімі бос',
        subtitle: 'Төмендегі «Дәрі қосу» батырмасы арқылы\nбірінші дәріні қосыңыз',
      );
    }

    // Алдымен іздеу, содан кейін сүзгі
    final found = searchMedicines(medicines, query);
    final filtered = filterMedicines(found, widget.filter);
    final taken = takenCount(found);
    final counts = {
      'all': found.length,
      'taken': taken,
      'notTaken': found.length - taken,
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SearchField(
            controller: searchController,
            hint: 'Дәрі атауы, түрі немесе ескертпе...',
            onChanged: (value) => setState(() => query = value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PillSelector(
              options: medicineFilters.entries
                  .map((e) => PillOption(e.key, '${e.value} · ${counts[e.key]}'))
                  .toList(),
              selected: widget.filter,
              onSelected: widget.onFilterChanged,
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Ештеңе табылмады',
                  subtitle: query.isEmpty
                      ? 'Бұл сүзгі бойынша дәрі жоқ'
                      : '«$query» сұранысы бойынша дәрі жоқ',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final m = filtered[index];
                    return MedicineCard(
                      medicine: m,
                      onToggle: () => widget.onToggle(m),
                      onTap: () => widget.onOpen(m),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
