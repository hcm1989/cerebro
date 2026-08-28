import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/milestone.dart';
import '../providers/milestone_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../services/photo_store.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class MilestoneFormScreen extends ConsumerStatefulWidget {
  const MilestoneFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MilestoneFormScreen> createState() =>
      _MilestoneFormScreenState();
}

class _MilestoneFormScreenState extends ConsumerState<MilestoneFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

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
      context.go('/');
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

  Future<void> _removePhoto() async {
    final pending = _pendingPhotoPath;
    if (pending != null && pending != _originalPhotoPath) {
      await PhotoStore.deleteFile(pending);
    }
    if (!mounted) return;
    setState(() {
      _pendingPhotoPath = null;
      _photoPath = null;
      _removedPhoto = true;
    });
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

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.confirmDelete),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    await PhotoStore.deleteFile(_originalPhotoPath);
    await PhotoStore.deleteFile(
      _pendingPhotoPath != _originalPhotoPath ? _pendingPhotoPath : null,
    );
    ref.read(milestoneListProvider.notifier).remove(widget.entryId!);
    _saved = true;
    if (!mounted) return;
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final chipMin = night ? 64.0 : 56.0;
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.addMilestone),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.delete,
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete),
            ),
          TextButton(
            onPressed: _leave,
            child: Text(l10n.cancel),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.title, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              style: _labelStyle,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final suggestion in suggestions)
                  _ChoiceChip(
                    label: suggestion,
                    selected: _titleController.text.trim() == suggestion,
                    minHeight: chipMin,
                    onSelected: () {
                      setState(() => _titleController.text = suggestion);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.kind, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.categoryMotor,
                  selected: _category == MilestoneCategory.motor,
                  minHeight: chipMin,
                  onSelected: () =>
                      setState(() => _category = MilestoneCategory.motor),
                ),
                _ChoiceChip(
                  label: l10n.categorySocial,
                  selected: _category == MilestoneCategory.social,
                  minHeight: chipMin,
                  onSelected: () =>
                      setState(() => _category = MilestoneCategory.social),
                ),
                _ChoiceChip(
                  label: l10n.categoryLanguage,
                  selected: _category == MilestoneCategory.language,
                  minHeight: chipMin,
                  onSelected: () =>
                      setState(() => _category = MilestoneCategory.language),
                ),
                _ChoiceChip(
                  label: l10n.otherSymptom,
                  selected: _category == MilestoneCategory.other,
                  minHeight: chipMin,
                  onSelected: () =>
                      setState(() => _category = MilestoneCategory.other),
                ),
              ],
            ),
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.dateAndTime,
              value: _at,
              onChanged: (value) => setState(() => _at = value),
            ),
            const SizedBox(height: 24),
            Text(l10n.notes, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              style: _labelStyle,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.optional,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.photo, style: _labelStyle),
            const SizedBox(height: 8),
            if (_photoPath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_photoPath!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 80,
                    child: Center(child: Icon(Icons.broken_image, size: 40)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: chipMin,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, chipMin),
                      ),
                      onPressed: () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera),
                      label: Text(l10n.takePhoto),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: chipMin,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, chipMin),
                      ),
                      onPressed: () => _pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: Text(l10n.pickPhoto),
                    ),
                  ),
                ),
              ],
            ),
            if (_photoPath != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: chipMin,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, chipMin),
                  ),
                  onPressed: _removePhoto,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.removePhoto),
                ),
              ),
            ],
            const SizedBox(height: 32),
            LargeActionButton(
              icon: Icons.check,
              label: l10n.save,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.minHeight = 56,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: FilterChip(
        showCheckmark: false,
        label: Text(label, style: const TextStyle(fontSize: 18)),
        selected: selected,
        onSelected: (value) {
          if (value) onSelected();
        },
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
