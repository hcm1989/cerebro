import 'dart:io';

import 'package:cerebro/models/milestone.dart';
import 'package:cerebro/providers/milestone_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_');
    await HiveService.initForTest(tempDir.path);
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  test('Milestone adapter typeId is 9', () {
    expect(MilestoneAdapter().typeId, 9);
  });

  test('initForTest opens milestones box', () {
    expect(Hive.isBoxOpen(HiveService.milestonesBox), isTrue);
  });

  test('Milestone add+update same id', () {
    const id = 'milestone-1';
    final originalAt = DateTime(2026, 5, 1, 8, 15);
    final updatedAt = DateTime(2026, 5, 1, 10, 45);
    final milestone = Milestone(
      id: id,
      title: 'First smile',
      at: originalAt,
      notes: 'sleepy',
      category: MilestoneCategory.social,
    );

    final notifier = container.read(milestoneListProvider.notifier);
    notifier.add(milestone);
    notifier.update(
      milestone.copyWith(
        at: updatedAt,
        title: 'Sat up',
        notes: 'steady',
        category: MilestoneCategory.motor,
        photoPath: '/tmp/milestones/sat-up.jpg',
      ),
    );

    final box = HiveBoxes.milestones;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
    expect(stored.title, 'Sat up');
    expect(stored.notes, 'steady');
    expect(stored.category, MilestoneCategory.motor);
    expect(stored.photoPath, '/tmp/milestones/sat-up.jpg');
  });

  test('update with unknown id does not create a row', () {
    final at = DateTime(2026, 5, 5, 12);

    container.read(milestoneListProvider.notifier).update(
      Milestone(
        id: 'missing-milestone',
        title: 'Crawled',
        at: at,
        category: MilestoneCategory.motor,
      ),
    );

    expect(HiveBoxes.milestones.length, 0);
  });

  test('update with empty id does not create a row', () {
    final at = DateTime(2026, 5, 5, 12);

    container.read(milestoneListProvider.notifier).update(
      Milestone(
        id: '',
        title: 'Walked',
        at: at,
        category: MilestoneCategory.motor,
      ),
    );

    expect(HiveBoxes.milestones.length, 0);
  });

  test('photoPath is optional', () {
    const id = 'milestone-optional';
    final at = DateTime(2026, 5, 6, 14);

    container.read(milestoneListProvider.notifier).add(
      Milestone(
        id: id,
        title: 'First word',
        at: at,
        notes: 'mama',
        category: MilestoneCategory.language,
      ),
    );

    final stored = HiveBoxes.milestones.get(id)!;
    expect(stored.photoPath, isNull);
    expect(stored.title, 'First word');
    expect(stored.notes, 'mama');
    expect(stored.category, MilestoneCategory.language);
  });

  test('copyWith can clear photoPath', () {
    final at = DateTime(2026, 5, 8, 10);
    final milestone = Milestone(
      id: 'm-clear',
      title: 'First smile',
      at: at,
      photoPath: '/tmp/smile.jpg',
      category: MilestoneCategory.social,
    );

    expect(milestone.copyWith(photoPath: null).photoPath, isNull);
  });
}
