import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_water.dart';
import '../providers/mother_water_provider.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class MotherWaterFormScreen extends ConsumerStatefulWidget {
  const MotherWaterFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MotherWaterFormScreen> createState() =>
      _MotherWaterFormScreenState();
}

class _MotherWaterFormScreenState extends ConsumerState<MotherWaterFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _mlController = TextEditingController();

  DateTime _at = DateTime.now();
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
    MotherWater? found;
    for (final item in ref.read(motherWaterListProvider)) {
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
    _at = found.at;
    _mlController.text = '${found.ml}';
  }

  @override
  void dispose() {
    _mlController.dispose();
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

  void _save() {
    final text = _mlController.text.trim();
    final ml = int.tryParse(text);
    if (ml == null || ml <= 0) {
      _showError(AppLocalizations.of(context).errorAmountMl);
      return;
    }
    final entry = MotherWater(
      id: _isEditing ? widget.entryId! : '',
      ml: ml,
      at: _at,
    );
    final notifier = ref.read(motherWaterListProvider.notifier);
    if (_isEditing) {
      notifier.update(entry);
    } else {
      notifier.add(entry);
    }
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
    ref.read(motherWaterListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.water),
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
            Text(l10n.amountMl, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _mlController,
              style: _labelStyle,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: l10n.hintMl,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.dateAndTime,
              value: _at,
              onChanged: (value) => setState(() => _at = value),
            ),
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
