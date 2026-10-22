import 'package:flutter/material.dart';

import 'sleep_form_screen.dart';

class MotherSleepFormScreen extends StatelessWidget {
  const MotherSleepFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  Widget build(BuildContext context) {
    return SleepFormScreen(entryId: entryId, forMother: true);
  }
}
