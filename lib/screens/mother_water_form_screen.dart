import 'package:flutter/material.dart';

import 'water_form_screen.dart';

class MotherWaterFormScreen extends StatelessWidget {
  const MotherWaterFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  Widget build(BuildContext context) {
    return WaterFormScreen(entryId: entryId, forMother: true);
  }
}
