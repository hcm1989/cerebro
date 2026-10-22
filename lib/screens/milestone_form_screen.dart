import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/milestone.dart';
import '../providers/milestone_provider.dart';
import '../services/photo_store.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class MilestoneFormScreen extends ConsumerStatefulWidget {
  const MilestoneFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MilestoneFormScreen> createState() =>
      _MilestoneFormScreenState();
}

class _MilestoneFormScreenState extends ConsumerState<MilestoneFormScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  MilestoneCategory _category = MilestoneCategory.motor;
  DateTime _at = DateTime.now();
  String? _photoPath;
  String? _originalPhotoPath;
  String? _pendingPhotoPath;
  bool _removedPhoto = false;
  bool _saved = false;
  bool _missingEntry = false;

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    if (!_isEditing) return;
    final id = widget.entryId!;
    Milestone? found;
    for (final item in ref.read(milestoneListProvider)) {
      if (item.id == id) {
        found = item;
        break;
      }
    }
    if (found == null) {
      _missingEntry = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _leave();
      });
      return;
    }
    _titleController.text = found.title;
    _notesController.text = found.notes;
    _at = found.at;
    _category = found.category;
    _photoPath = found.photoPath;
    _originalPhotoPath = found.photoPath;
  }

  @override
  void dispose() {
    if (!_saved &&
        _pendingPhotoPath != null &&
        _pendingPhotoPath != _originalPhotoPath) {
      PhotoStore.deleteFile(_pendingPhotoPath);
    }
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/milestones');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showError(l10n.errorTitle);
      return;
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
    final milestone = Milestone(
      id: _isEditing ? widget.entryId! : '',
      title: title,
      at: _at,
      notes: _notesController.text.trim(),
      photoPath: photoPath,
      category: _category,
    );
    final notifier = ref.read(milestoneListProvider.notifier);
    if (_isEditing) {
      notifier.update(milestone);
    } else {
      notifier.add(milestone);
    }
    _saved = true;
    if (!mounted) return;
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final suggestions = [
      l10n.suggestedMilestoneSmile,
      l10n.suggestedMilestoneSit,
      l10n.suggestedMilestoneCrawl,
      l10n.suggestedMilestoneWalk,
      l10n.suggestedMilestoneWord,
    ];
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.addMilestone,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        CompactField(
          controller: _titleController,
          hint: l10n.title,
        ),
        const SizedBox(height: 8),
        CompactWrapChips(
          children: [
            for (final suggestion in suggestions)
              CompactChoiceChip(
                label: suggestion,
                selected: _titleController.text.trim() == suggestion,
                onSelected: () {
                  setState(() => _titleController.text = suggestion);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        CompactWrapChips(
          children: [
            CompactChoiceChip(
              label: l10n.categoryMotor,
              selected: _category == MilestoneCategory.motor,
              onSelected: () =>
                  setState(() => _category = MilestoneCategory.motor),
            ),
            CompactChoiceChip(
              label: l10n.categorySocial,
              selected: _category == MilestoneCategory.social,
              onSelected: () =>
                  setState(() => _category = MilestoneCategory.social),
            ),
            CompactChoiceChip(
              label: l10n.categoryLanguage,
              selected: _category == MilestoneCategory.language,
              onSelected: () =>
                  setState(() => _category = MilestoneCategory.language),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.dateAndTime,
          value: _at,
          compact: true,
          onChanged: (value) => setState(() => _at = value),
        ),
        const SizedBox(height: 10),
        CompactField(
          controller: _notesController,
          hint: l10n.notes,
        ),
        const SizedBox(height: 8),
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
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(_photoPath!),
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 48,
                child: Center(child: Icon(Icons.broken_image)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
