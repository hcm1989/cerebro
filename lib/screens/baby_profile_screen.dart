import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/baby_profile.dart';
import '../providers/baby_profile_provider.dart';
import '../services/hive_service.dart';
import '../services/photo_store.dart';
import '../theme/app_colors.dart';
import '../utils/anniversary.dart';
import '../utils/date_utils.dart';
import '../widgets/baby_avatar.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class BabyProfileScreen extends ConsumerStatefulWidget {
  const BabyProfileScreen({
    super.key,
    this.babyId,
    this.isNew = false,
  });

  final String? babyId;
  final bool isNew;

  @override
  ConsumerState<BabyProfileScreen> createState() => _BabyProfileScreenState();
}

class _BabyProfileScreenState extends ConsumerState<BabyProfileScreen> {
  static const _minWeeks = 24;
  static const _maxWeeks = 44;
  static const _defaultWeeks = 39;

  final _nameController = TextEditingController();

  DateTime _birthDate = startOfLocalDay(DateTime.now());
  BabySex _sex = BabySex.unspecified;
  DateTime? _dueDate;
  int _weeks = _defaultWeeks;
  int? _originalWeeks;
  var _weeksExplicit = false;
  String? _id;
  String? _photoPath;
  String? _originalPhotoPath;
  String? _pendingPhotoPath;
  var _removedPhoto = false;
  String? _familyId;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() {
      if (mounted) setState(() {});
    });
    if (widget.isNew) {
      _prefillFromFirst();
      return;
    }
    final existing = _existing();
    if (existing == null) return;
    _id = existing.id;
    _nameController.text = existing.name;
    _birthDate = startOfLocalDay(existing.birthDate.toLocal());
    _sex = existing.sex;
    _dueDate = existing.dueDate == null
        ? null
        : startOfLocalDay(existing.dueDate!.toLocal());
    _originalWeeks = existing.gestationalWeeks;
    if (existing.gestationalWeeks != null) {
      _weeks = existing.gestationalWeeks!;
      _weeksExplicit = true;
    }
    _photoPath = existing.photoPath;
    _originalPhotoPath = existing.photoPath;
    _familyId = existing.familyId;
  }

  BabyProfile? _existing() {
    final babies = ref.read(babyListProvider);
    final id = widget.babyId;
    if (id != null && id.isNotEmpty) {
      for (final baby in babies) {
        if (baby.id == id) return baby;
      }
    }
    return ref.read(babyProfileProvider);
  }

  void _prefillFromFirst() {
    final babies = ref.read(babyListProvider);
    BabyProfile? first;
    for (final baby in babies) {
      if (baby.id == HiveService.currentBabyProfileKey) {
        first = baby;
        break;
      }
    }
    first ??= babies.isEmpty ? null : babies.first;
    if (first == null) return;
    _birthDate = startOfLocalDay(first.birthDate.toLocal());
    _originalWeeks = first.gestationalWeeks;
    if (first.gestationalWeeks != null) {
      _weeks = first.gestationalWeeks!;
      _weeksExplicit = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  int get _weeksFloor {
    final original = _originalWeeks;
    if (original != null && original < _minWeeks) return original;
    return _minWeeks;
  }

  bool get _showDueDate {
    final due = _dueDate;
    if (due == null) return true;
    return !isSameLocalDay(due, _birthDate);
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/baby');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDueDate() async {
    final firstDate = DateTime(2010);
    final lastDate = DateTime.now().add(const Duration(days: 280));
    var initial = _dueDate ?? _birthDate;
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date == null || !mounted) return;
    setState(() => _dueDate = startOfLocalDay(date));
  }

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      requestFullMetadata: false,
    );
    if (file == null || !mounted) return;
    try {
      final path = await PhotoStore.copyPickedFile(
        file.path,
        replacePath: _pendingPhotoPath,
        folder: 'babies',
      );
      if (!mounted) {
        await PhotoStore.deleteFile(path);
        return;
      }
      setState(() {
        _pendingPhotoPath = path;
        _photoPath = path;
        _removedPhoto = false;
      });
    } on Object {
      if (!mounted) return;
      _showError(AppLocalizations.of(context).errorPhoto);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final birth = startOfLocalDay(_birthDate.toLocal());
    final today = startOfLocalDay(DateTime.now());
    if (birth.isAfter(today)) {
      _showError(l10n.errorBirthDateFuture);
      return;
    }
    int? weeks;
    if (_weeksExplicit || _originalWeeks != null) {
      weeks = _weeks;
      final allowedLow = _weeksFloor;
      if (weeks < allowedLow || weeks > _maxWeeks) {
        _showError(l10n.errorGestationalWeeks);
        return;
      }
    }
    var photoPath = _photoPath;
    if (_removedPhoto && _pendingPhotoPath == null) {
      await PhotoStore.deleteFile(_originalPhotoPath);
      photoPath = null;
    } else if (_pendingPhotoPath != null &&
        _pendingPhotoPath != _originalPhotoPath) {
      await PhotoStore.deleteFile(_originalPhotoPath);
      photoPath = _pendingPhotoPath;
    }
    final profile = BabyProfile(
      id: widget.isNew ? '' : (_id ?? ''),
      name: _nameController.text.trim(),
      birthDate: birth,
      sex: _sex,
      dueDate: _dueDate == null ? null : startOfLocalDay(_dueDate!.toLocal()),
      gestationalWeeks: weeks,
      photoPath: photoPath,
      familyId: _familyId,
    );
    ref.read(babyListProvider.notifier).save(profile);
    if (!mounted) return;
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dark = isDarkSurface(context);
    final muted = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return CompactRecordScaffold(
      title: widget.isNew ? l10n.addBaby : l10n.babyProfile,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        Center(
          child: BabyAvatar(
            name: _nameController.text,
            photoPath: _photoPath,
            radius: 36,
          ),
        ),
        const SizedBox(height: 10),
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.takePhoto,
              selected: false,
              fillWidth: true,
              onSelected: () => _pick(ImageSource.camera),
            ),
            CompactChoiceChip(
              label: l10n.pickPhoto,
              selected: false,
              fillWidth: true,
              onSelected: () => _pick(ImageSource.gallery),
            ),
          ],
        ),
        if (_photoPath != null) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                minimumSize: const Size(48, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              onPressed: () {
                setState(() {
                  _photoPath = null;
                  _removedPhoto = true;
                });
              },
              child: Text(
                l10n.removePhoto,
                style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 0.15,
                  color: muted,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        CompactField(
          controller: _nameController,
          hint: l10n.babyName,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.birthDate,
          value: _birthDate,
          dateOnly: true,
          compact: true,
          futureDays: 0,
          firstDate: DateTime(2010),
          onChanged: (value) => setState(
            () => _birthDate = startOfLocalDay(value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(
            l10n.nextMonthiversary(
              formatDayMonth(
                nextMonthiversaryDate(_birthDate, DateTime.now()),
              ),
            ),
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.15,
              color: muted,
            ),
          ),
        ),
        if (_showDueDate) ...[
          const SizedBox(height: 4),
          if (_dueDate == null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(48, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                onPressed: _pickDueDate,
                child: Text(
                  l10n.dueDateTapToSet,
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 0.15,
                    color: muted,
                  ),
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Text(
                l10n.dueDateShort,
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.15,
                  color: muted,
                ),
              ),
            ),
            DateTimePickerField(
              label: l10n.dueDateOptional,
              value: _dueDate!,
              dateOnly: true,
              compact: true,
              futureDays: 280,
              firstDate: DateTime(2010),
              onChanged: (value) => setState(
                () => _dueDate = startOfLocalDay(value),
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.sexMale,
              selected: _sex == BabySex.male,
              fillWidth: true,
              onSelected: () => setState(() => _sex = BabySex.male),
            ),
            CompactChoiceChip(
              label: l10n.sexFemale,
              selected: _sex == BabySex.female,
              fillWidth: true,
              onSelected: () => setState(() => _sex = BabySex.female),
            ),
            CompactChoiceChip(
              label: l10n.emDash,
              selected: _sex == BabySex.unspecified,
              fillWidth: true,
              onSelected: () =>
                  setState(() => _sex = BabySex.unspecified),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.gestationalWeeksLabel,
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 0.15,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        CompactStepperRow(
          label: '$_weeks',
          onMinus: _weeks > _weeksFloor
              ? () => setState(() {
                  _weeks -= 1;
                  _weeksExplicit = true;
                })
              : null,
          onPlus: _weeks < _maxWeeks
              ? () => setState(() {
                  _weeks += 1;
                  _weeksExplicit = true;
                })
              : null,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.notMedicalAdvice,
          style: TextStyle(fontSize: 12, letterSpacing: 0.15, color: muted),
        ),
      ],
    );
  }
}
