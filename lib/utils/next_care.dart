import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../models/vaccine.dart';

class NextCareItem {
  const NextCareItem({
    required this.title,
    required this.at,
    required this.icon,
    required this.isDateOnly,
  });

  final String title;
  final DateTime at;
  final IconData icon;
  final bool isDateOnly;
}

/// Soonest ungiven vaccine [Vaccine.scheduledDate] or future [Appointment.at].
NextCareItem? pickNextCare({
  required List<Vaccine> vaccines,
  required List<Appointment> appointments,
  required DateTime now,
}) {
  NextCareItem? next;

  void consider(NextCareItem candidate) {
    if (next == null || candidate.at.isBefore(next!.at)) {
      next = candidate;
    }
  }

  for (final vaccine in vaccines) {
    if (vaccine.givenDate != null) continue;
    consider(
      NextCareItem(
        title: vaccine.name,
        at: vaccine.scheduledDate,
        icon: Icons.vaccines,
        isDateOnly: true,
      ),
    );
  }

  for (final appointment in appointments) {
    if (appointment.at.isBefore(now)) continue;
    consider(
      NextCareItem(
        title: appointment.title,
        at: appointment.at,
        icon: Icons.event,
        isDateOnly: false,
      ),
    );
  }

  return next;
}
