import 'package:cinelog/core/api/api_error_mapper.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Create/Edit Watchlist form with validators, date picker, and PopScope dirty guard (R24, R34).
class WatchItemFormScreen extends StatefulWidget {
  const WatchItemFormScreen({super.key, this.existingItem, this.prefillShow});

  final WatchItem? existingItem;
  final ShowItem? prefillShow;

  @override
  State<WatchItemFormScreen> createState() => _WatchItemFormScreenState();
}

class _WatchItemFormScreenState extends State<WatchItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _watchedController;
  late final TextEditingController _totalController;
  late final TextEditingController _notesController;
  late WatchStatus _status;
  late int _rating;
  late DateTime _startedAt;
  bool _isDirty = false;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    final prefill = widget.prefillShow;
    _titleController = TextEditingController(
      text: existing?.title ?? prefill?.name ?? '',
    );
    _watchedController = TextEditingController(
      text: '${existing?.episodesWatched ?? 0}',
    );
    _totalController = TextEditingController(
      text: '${existing?.totalEpisodes ?? 10}',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _status = existing?.status ?? WatchStatus.watching;
    _rating = existing?.userRating ?? 8;
    _startedAt = existing?.startedAt ?? DateTime.now().toUtc();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _watchedController.dispose();
    _totalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMutating = context.watch<WatchlistNotifier>().isMutating;
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: _handlePopAttempt,
      child: Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit Entry' : 'Log Title')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  onChanged: () => setState(() => _isDirty = true),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildCoreFields(),
                      const SizedBox(height: 16),
                      _buildRatingAndDate(),
                      const SizedBox(height: 16),
                      _buildNotesField(),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: isMutating ? null : _save,
                        child: Text(
                          isMutating
                              ? 'Saving...'
                              : (_isEditing
                                    ? 'Save Changes'
                                    : 'Add to Watchlist'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoreFields() {
    return Column(
      children: [
        TextFormField(
          controller: _titleController,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Title'),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? 'Title is required' : null,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<WatchStatus>(
          initialValue: _status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: WatchStatus.values
              .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
              .toList(growable: false),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _status = value;
                _isDirty = true;
              });
            }
          },
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _watchedController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Watched ep'),
                validator: _validateWatched,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _totalController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Total ep'),
                validator: _validateTotal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingAndDate() {
    final dateLabel = _startedAt.toIso8601String().substring(0, 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Personal Rating: $_rating / 10',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(dateLabel),
            ),
          ],
        ),
        Slider(
          value: _rating.toDouble(),
          min: 0,
          max: 10,
          divisions: 10,
          label: '$_rating',
          onChanged: (v) => setState(() {
            _rating = v.round();
            _isDirty = true;
          }),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Personal review / notes',
        alignLabelWithHint: true,
      ),
    );
  }

  String? _validateWatched(String? value) {
    final watched = int.tryParse((value ?? '').trim());
    if (watched == null || watched < 0) {
      return 'Enter 0 or more';
    }
    final total = int.tryParse(_totalController.text.trim()) ?? 0;
    if (total > 0 && watched > total) {
      return 'Exceeds total ($total)';
    }
    return null;
  }

  String? _validateTotal(String? value) {
    final total = int.tryParse((value ?? '').trim());
    if (total == null || total < 0) {
      return 'Enter 0 or more';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startedAt,
      firstDate: DateTime(1990),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _startedAt = picked.toUtc();
        _isDirty = true;
      });
    }
  }

  Future<void> _save() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }
    final existing = widget.existingItem;
    final prefill = widget.prefillShow;
    final item = WatchItem(
      id: existing?.id ?? '',
      showId:
          existing?.showId ??
          prefill?.id ??
          DateTime.now().millisecondsSinceEpoch % 1000000,
      title: _titleController.text.trim(),
      posterUrl: existing?.posterUrl ?? prefill?.posterMedium,
      status: _status,
      episodesWatched: int.parse(_watchedController.text.trim()),
      totalEpisodes: int.parse(_totalController.text.trim()),
      userRating: _rating,
      startedAt: _startedAt,
      notes: _notesController.text.trim(),
    );

    final notifier = context.read<WatchlistNotifier>();
    final ok = _isEditing
        ? await notifier.updateItem(item)
        : await notifier.addItem(item);
    if (!mounted) {
      return;
    }
    if (ok) {
      setState(() => _isDirty = false);
      Navigator.of(context).pop();
    } else {
      final err = notifier.error;
      if (err != null) {
        final info = ApiErrorMapper.map(err);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${info.title}: ${info.message}')),
        );
      }
    }
  }

  Future<void> _handlePopAttempt(bool didPop, Object? result) async {
    if (didPop) {
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard unsaved changes?'),
        content: const Text('Your edits have not been saved yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _isDirty = false);
      Navigator.of(context).pop();
    }
  }
}
