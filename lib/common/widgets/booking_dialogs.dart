import 'package:flutter/material.dart';
import 'package:nmc_panel/common/widgets/auth_scaffold.dart';
import 'package:nmc_panel/common/widgets/labeled_field.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/data/repositories/booking_repository.dart';
import 'package:nmc_panel/data/repositories/lookup_repository.dart';
import 'package:nmc_panel/data/repositories/slot_repository.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/features/branches/models/branch.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:nmc_panel/util/formatters/date_formatter.dart';
import 'package:nmc_panel/util/helpers/slot_rules.dart';
import 'package:provider/provider.dart';
import 'package:nmc_panel/common/widgets/app_large_btn.dart';
import 'package:nmc_panel/common/widgets/app_small_btn.dart';

const _small = TextStyle(fontSize: 12, color: TAppColors.text);

class CompletionInput {
  const CompletionInput({this.mileage, this.cost, this.notes = ''});
  final int? mileage;
  final double? cost;
  final String notes;
}

// ------------------------------------------------------------ entry points
Future<bool?> showConfirmBookingDialog(BuildContext context, BookingView v) =>
    showDialog<bool>(
      context: context,
      builder: (ctx) => _DialogFrame(
        title: 'Confirm booking?',
        view: v,
        actions: AppButtonPair(
          left: AppSmallButton(
            label: 'No',
            type: AppButtonType.outlined,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          right: AppSmallButton(
            label: 'Yes, Confirm',
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ),
        children: const [
          _Note('The customer will be notified with the booking confirmation.'),
        ],
      ),
    );

/// Returns the reason, or null if the dialog was dismissed.
Future<String?> showCancelBookingDialog(BuildContext context, BookingView v) =>
    showDialog<String>(
      context: context,
      builder: (_) => _CancelDialog(view: v),
    );

Future<CompletionInput?> showCompleteBookingDialog(
  BuildContext context,
  BookingView v,
) => showDialog<CompletionInput>(
  context: context,
  builder: (_) => _CompleteDialog(view: v),
);

/// Saves the change itself; returns true when the booking was rescheduled.
Future<bool?> showRescheduleDialog(BuildContext context, BookingView v) =>
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RescheduleDialog(view: v),
    );

// ------------------------------------------------------------ shared pieces
class _DialogFrame extends StatelessWidget {
  const _DialogFrame({
    required this.title,
    required this.view,
    required this.children,
    required this.actions,
    this.width = 380,
  });

  final String title;
  final BookingView view;
  final List<Widget> children;
  final Widget actions; // an AppButtonPair
  final double width;

  @override
  Widget build(BuildContext context) {
    final b = view.booking;
    return Dialog(
      backgroundColor: TAppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: TAppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text('${b.ref} · ${view.customerName}', style: _small),
              Text('${view.vehicle} · ${b.type.label}', style: _small),
              const SizedBox(height: 12),
              ...children,
              const SizedBox(height: 20),
              actions,
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(text, style: _small),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(text, style: _small),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap; // null = not available

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? TAppColors.primary : TAppColors.background,
          border: Border.all(
            color: selected ? TAppColors.primary : TPanelColors.border,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: selected
                ? TAppColors.background
                : (onTap == null ? TAppColors.fieldText : TAppColors.text),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- cancel
class _CancelDialog extends StatefulWidget {
  const _CancelDialog({required this.view});
  final BookingView view;

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _DialogFrame(
      title: 'Cancel booking?',
      view: widget.view,
      actions: AppButtonPair(
        left: AppSmallButton(
          label: 'Keep Booking',
          type: AppButtonType.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        right: AppSmallButton(
          label: 'Yes, Cancel',
          color: TAppColors.cancel,
          onPressed: () {
            if (_form.currentState?.validate() ?? false) {
              Navigator.pop(context, _reason.text.trim());
            }
          },
        ),
      ),
      children: [
        Form(
          key: _form,
          child: LabeledField(
            label: 'Reason',
            controller: _reason,
            hint: 'e.g. Customer requested cancellation',
            validator: (v) =>
                (v ?? '').trim().length < 3 ? 'Enter a reason' : null,
          ),
        ),
        const _Note(
          'The customer will be notified and the time slot will become available again.',
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- complete
class _CompleteDialog extends StatefulWidget {
  const _CompleteDialog({required this.view});
  final BookingView view;

  @override
  State<_CompleteDialog> createState() => _CompleteDialogState();
}

class _CompleteDialogState extends State<_CompleteDialog> {
  final _form = GlobalKey<FormState>();
  final _mileage = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();

  bool get _isService => widget.view.booking.type == BookingType.service;

  @override
  void dispose() {
    _mileage.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  int? _parseMileage() =>
      int.tryParse(_mileage.text.replaceAll(RegExp(r'[\s,]'), ''));
  double? _parseCost() =>
      double.tryParse(_cost.text.trim().replaceAll(',', '.'));

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      CompletionInput(
        mileage: _isService ? _parseMileage() : null,
        cost: _isService ? _parseCost() : null,
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _DialogFrame(
      title: 'Mark Booking as Completed',
      view: widget.view,
      actions: AppButtonPair(
        left: AppSmallButton(
          label: 'Cancel',
          type: AppButtonType.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        right: AppSmallButton(label: 'Save', onPressed: _save),
      ),
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isService) ...[
                LabeledField(
                  label: 'Mileage (km)',
                  controller: _mileage,
                  hint: 'e.g. 45 000',
                  keyboardType: TextInputType.number,
                  validator: (_) {
                    final n = _parseMileage();
                    return n == null || n < 0
                        ? 'Enter the mileage in km'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Service cost (BHD)',
                  controller: _cost,
                  hint: 'e.g. 80.000',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (_) {
                    final n = _parseCost();
                    return n == null || n < 0 ? 'Enter the cost in BHD' : null;
                  },
                ),
                const SizedBox(height: 12),
              ],
              LabeledField(
                label: 'Notes',
                controller: _notes,
                hint: _isService
                    ? 'Work done, parts replaced, advice'
                    : 'Optional',
              ),
            ],
          ),
        ),
        _Note(
          _isService
              ? "These details are saved to the customer's service history and the customer is notified."
              : 'The customer will be notified.',
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- reschedule
class _RescheduleDialog extends StatefulWidget {
  const _RescheduleDialog({required this.view});
  final BookingView view;

  @override
  State<_RescheduleDialog> createState() => _RescheduleDialogState();
}

class _RescheduleDialogState extends State<_RescheduleDialog> {
  late final LookupRepository _lookups;
  late final SlotRepository _slots;
  late final BookingRepository _repo;

  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  Branch? _branch;
  List<ServiceTypeOption> _options = const [];
  final Set<String> _selected = {};
  List<DateTime> _days = const [];
  DateTime? _day;
  String? _time;
  List<String> _labels = const [];
  Set<String> _free = const {};

  bool _loading = true;
  bool _loadingTimes = false;
  bool _saving = false;
  String? _error;

  Booking get _b => widget.view.booking;
  bool get _isService => _b.type == BookingType.service;

  @override
  void initState() {
    super.initState();
    _lookups = context.read<LookupRepository>();
    _slots = context.read<SlotRepository>();
    _repo = context.read<BookingRepository>();
    _load();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final branch = await _lookups.branch(_b.branchId);
      if (branch == null) throw StateError('branch not found');
      final options = _isService
          ? await _lookups.allServiceTypes()
          : const <ServiceTypeOption>[];
      final days = bookableDays(branch); // same days the customer app offers
      if (!mounted) return;
      setState(() {
        _branch = branch;
        _options = options;
        _selected.addAll(_b.serviceTypeIds);
        _days = days;
        _loading = false;
      });
      if (days.isNotEmpty) await _pickDay(days.first);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error =
              'Could not load availability. Close this window and try again.';
        });
      }
    }
  }

  Future<void> _pickDay(DateTime day) async {
    final branch = _branch!;
    final labels = generateSlots(branch, day);
    setState(() {
      _day = day;
      _time = null;
      _labels = labels;
      _free = const {};
      _loadingTimes = true;
    });
    try {
      final free = await _slots.freeLabels(branch, _b.type, day, labels);
      if (!mounted || _day != day) return;
      setState(() {
        _free = free;
        _loadingTimes = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingTimes = false;
          _error = 'Could not check availability.';
        });
      }
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final day = _day;
    final time = _time;
    if (day == null || time == null) {
      setState(() => _error = 'Pick a date and a time.');
      return;
    }
    if (_isService && _selected.isEmpty) {
      setState(() => _error = 'Select at least one service.');
      return;
    }
    if (slotDateTime(day, time) == _b.scheduledAt) {
      setState(
        () => _error = 'That is the current time. Pick a different one.',
      );
      return;
    }
    final me = context.read<AuthController>().user!;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repo.reschedule(
        widget.view,
        me,
        day: day,
        timeLabel: time,
        serviceTypeIds: _isService ? _selected.toList() : null,
        reason: _reason.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } on BookingException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
      await _pickDay(day); // refresh availability after a conflict
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DialogFrame(
      title: 'Reschedule booking',
      view: widget.view,
      width: 440,
      actions: AppButtonPair(
        left: AppSmallButton(
          label: 'Cancel',
          type: AppButtonType.outlined,
          onPressed: _saving ? null : () => Navigator.pop(context, false),
        ),
        right: AppSmallButton(
          label: 'Save',
          loading: _saving,
          onPressed: (_loading || _branch == null) ? null : _save,
        ),
      ),
      children: [
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (_branch == null)
          ErrorBanner(_error ?? 'Could not load this branch.')
        else ...[
          const _Label('Showroom'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: TPanelColors.border)),
            ),
            child: Text(
              _branch!.name,
              style: const TextStyle(fontSize: 13, color: TAppColors.fieldText),
            ),
          ),
          if (_isService) ...[
            const _Label('Service type'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in _options)
                  _Chip(
                    label: o.name,
                    selected: _selected.contains(o.id),
                    onTap: () => setState(() {
                      if (!_selected.remove(o.id)) _selected.add(o.id);
                    }),
                  ),
              ],
            ),
          ],
          const _Label('Date'),
          if (_days.isEmpty)
            const Text('No available days.', style: _small)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in _days)
                  _Chip(
                    label: '${d.day}\n${monthShort(d)}',
                    selected: _day == d,
                    onTap: () => _pickDay(d),
                  ),
              ],
            ),
          const _Label('Time'),
          if (_loadingTimes)
            const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (_labels.isEmpty)
            const Text('No times available on this day.', style: _small)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in _labels)
                  _Chip(
                    label: t,
                    selected: _time == t,
                    onTap: _free.contains(t)
                        ? () => setState(() => _time = t)
                        : null,
                  ),
              ],
            ),
          if (_labels.isNotEmpty &&
              !_loadingTimes &&
              _free.length < _labels.length)
            const _Note('Greyed-out times are fully booked.'),
          const SizedBox(height: 12),
          Form(
            key: _form,
            child: LabeledField(
              label: 'Reason',
              controller: _reason,
              hint: 'e.g. Customer requested another date',
              validator: (v) =>
                  (v ?? '').trim().length < 3 ? 'Enter a reason' : null,
            ),
          ),
          if (_error != null) ErrorBanner(_error!),
          const _Note('The customer will receive the updated details.'),
        ],
      ],
    );
  }
}