import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ticks so Home copy (age, overdue) updates while the tab stays mounted.
class AppClockNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final timer = Timer.periodic(const Duration(seconds: 30), (_) {
      state = DateTime.now();
    });
    ref.onDispose(timer.cancel);
    return DateTime.now();
  }
}

final appClockProvider = NotifierProvider<AppClockNotifier, DateTime>(
  AppClockNotifier.new,
);
