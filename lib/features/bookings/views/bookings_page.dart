import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/features/bookings/controllers/bookings_controller.dart';
import 'package:nmc_panel/data/repositories/lookup_repository.dart';
import 'package:nmc_panel/features/bookings/models/booking.dart';
import 'package:nmc_panel/common/widgets/status_chip.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/constants/panel_colors.dart';
import 'package:nmc_panel/util/formatters/booking_formatter.dart';
import 'package:nmc_panel/util/formatters/date_formatter.dart';
import 'package:provider/provider.dart';

const _titleStyle = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w700,
  color: TAppColors.primary,
);

const _small = TextStyle(
  fontSize: 11,
  color: TPanelColors.muted,
);

const _flex = [3, 3, 2, 2, 1];

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  BookingsController? _c;

  @override
  void initState() {
    super.initState();

    final branchId = context.read<AuthController>().user?.branchId;
    if (branchId != null && branchId.isNotEmpty) {
      _c = BookingsController(
        branchId: branchId,
        lookups: context.read<LookupRepository>(),
      );
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;

    if (c == null) {
      return const Align(
        alignment: Alignment.topLeft,
        child: _Message(
          'No branch is assigned to your account. Ask your administrator.',
        ),
      );
    }

    return Align(
      alignment: Alignment.topLeft,
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) => _content(context, c),
      ),
    );
  }

  Widget _content(BuildContext context, BookingsController c) {
    if (c.error != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: _Message(c.error!),
      );
    }

    if (c.loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: Align(
          alignment: Alignment.topLeft,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final items = c.pageItems;
    final total = c.filtered.length;
    final first = total == 0 ? 0 : c.page * BookingsController.pageSize + 1;
    final last = c.page * BookingsController.pageSize + items.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pageHeight =
            MediaQuery.sizeOf(context).height - 104;

        return SizedBox(
          width: constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : double.infinity,
          height: pageHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth.isFinite
                          ? constraints.maxWidth
                          : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'All Bookings',
                              style: _titleStyle,
                            ),
                            const Spacer(),
                            _DateFilter(
                              label: 'From',
                              value: c.from,
                              onChanged: c.setFrom,
                            ),
                            const SizedBox(width: 16),
                            _DateFilter(
                              label: 'To',
                              value: c.to,
                              onChanged: c.setTo,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _stat(
                              'Bookings',
                              c.count(null),
                            ),
                            const SizedBox(width: 16),
                            _stat(
                              'Pending',
                              c.count(
                                BookingStatus.pending,
                              ),
                            ),
                            const SizedBox(width: 16),
                            _stat(
                              'Confirmed',
                              c.count(
                                BookingStatus.confirmed,
                              ),
                            ),
                            const SizedBox(width: 16),
                            _stat(
                              'Completed',
                              c.count(
                                BookingStatus.completed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            SizedBox(
                              width: 320,
                              child: TextField(
                                onChanged: c.setQuery,
                                style: const TextStyle(
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText:
                                      'Search name, booking ID or vehicle',
                                  hintStyle: const TextStyle(
                                    fontSize: 12,
                                    color:
                                        TAppColors.fieldText,
                                  ),
                                  prefixIcon:
                                      const Icon(
                                    Icons.search,
                                    size: 18,
                                  ),
                                  enabledBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      20,
                                    ),
                                    borderSide:
                                        const BorderSide(
                                      color:
                                          TPanelColors.border,
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                      20,
                                    ),
                                    borderSide:
                                        const BorderSide(
                                      color:
                                          TPanelColors.border,
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 160,
                              height: 32,
                              decoration:
                                  const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color:
                                        TPanelColors.border,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: PopupMenuButton<
                                  BookingStatus?>(
                                position:
                                    PopupMenuPosition.under,
                                initialValue: c.status,
                                color:
                                    TAppColors.background,
                                surfaceTintColor:
                                    Colors.transparent,
                                elevation: 2,
                                shape:
                                    RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(
                                    8,
                                  ),
                                  side:
                                      const BorderSide(
                                    color:
                                        TPanelColors.border,
                                  ),
                                ),
                                constraints:
                                    const BoxConstraints(
                                  minWidth: 160,
                                  maxWidth: 160,
                                ),
                                onSelected: c.setStatus,
                                itemBuilder:
                                    (context) => [
                                  PopupMenuItem<
                                      BookingStatus?>(
                                    height: 40,
                                    value: null,
                                    child: Text(
                                      'All statuses',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.status == null
                                            ? TAppColors
                                                .primary
                                            : TAppColors
                                                .text,
                                        fontWeight:
                                            c.status == null
                                                ? FontWeight
                                                    .w700
                                                : FontWeight
                                                    .w400,
                                      ),
                                    ),
                                  ),
                                  for (final status
                                      in BookingStatus
                                          .values)
                                    PopupMenuItem<
                                        BookingStatus?>(
                                      height: 40,
                                      value: status,
                                      child: Text(
                                        status.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: c.status ==
                                                  status
                                              ? TAppColors
                                                  .primary
                                              : TAppColors
                                                  .text,
                                          fontWeight:
                                              c.status ==
                                                      status
                                                  ? FontWeight
                                                      .w700
                                                  : FontWeight
                                                      .w400,
                                        ),
                                      ),
                                    ),
                                ],
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets
                                              .only(
                                        left: 8,
                                      ),
                                      child: Text(
                                        c.status?.label ??
                                            'All statuses',
                                        style:
                                            const TextStyle(
                                          fontSize: 12,
                                          color: TAppColors
                                              .text,
                                        ),
                                      ),
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.only(
                                        right: 4,
                                      ),
                                      child: Icon(
                                        Icons
                                            .arrow_drop_down,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _header(),
                        if (items.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 32,
                            ),
                            child: Center(
                              child: Text(
                                'No bookings match your filters.',
                                style: _small,
                              ),
                            ),
                          )
                        else
                          for (final v in items)
                            _row(context, v),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),

              // Pagination stays at the far bottom.
              Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: Row(
                  children: [
                    Text(
                      'Showing $first–$last of $total bookings',
                      style: _small,
                    ),
                    const Spacer(),
                    _PageLink(
                      'Previous',
                      enabled: c.page > 0,
                      onTap: () => c.setPage(c.page - 1),
                    ),
                    for (var i = 0; i < c.pageCount; i++)
                      _PageLink(
                        '${i + 1}',
                        selected: i == c.page,
                        onTap: () => c.setPage(i),
                      ),
                    _PageLink(
                      'Next',
                      enabled:
                          c.page < c.pageCount - 1,
                      onTap: () => c.setPage(c.page + 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(String label, int n) => Expanded(
    child: Container(
      height: 135,
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: TPanelColors.border,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$n',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              color: TAppColors.primary,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    ),
  );

  Widget _header() {
    const style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
    );

    const labels = [
      'Customer / Booking',
      'Appointment / Vehicle',
      'Date & time',
      'Status',
      'Action',
    ];

    return Container(
      color: TPanelColors.navSelected,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              flex: _flex[i],
              child: Text(
                labels[i],
                style: style,
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, BookingView v) {
    final b = v.booking;

    return InkWell(
      onTap: () => context.go(
        '/staff/bookings/${b.type.key}/${b.id}',
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: TPanelColors.border,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: _flex[0],
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    v.customerName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    b.ref,
                    style: _small,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: _flex[1],
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    b.type.label,
                    style:
                        const TextStyle(fontSize: 12),
                  ),
                  Text(
                    v.vehicle,
                    style: _small,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: _flex[2],
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDate(b.scheduledAt),
                    style:
                        const TextStyle(fontSize: 12),
                  ),
                  Text(
                    formatTime12(b.scheduledAt),
                    style: _small,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: _flex[3],
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(b.status),
              ),
            ),
            Expanded(
              flex: _flex[4],
              child: const Text(
                'View',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TAppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 40),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        color: TPanelColors.muted,
      ),
    ),
  );
}

class _PageLink extends StatelessWidget {
  const _PageLink(
    this.label, {
    required this.onTap,
    this.enabled = true,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: enabled ? onTap : null,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: selected
              ? FontWeight.w700
              : FontWeight.w400,
          color: !enabled
              ? TAppColors.fieldText
              : TAppColors.primary,
        ),
      ),
    ),
  );
}

class _DateFilter extends StatelessWidget {
  const _DateFilter({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () async {
            final picked =
                await showDatePicker(
              context: context,
              initialDate:
                  value ?? DateTime.now(),
              firstDate: DateTime(2024),
              lastDate: DateTime(2100),
            );

            if (picked != null) {
              onChanged(picked);
            }
          },
          child: Container(
            width: 180,
            padding:
                const EdgeInsets.symmetric(
              vertical: 6,
            ),
            decoration:
                const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color:
                      TPanelColors.border,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null
                        ? 'Date'
                        : formatDate(value!),
                    style: TextStyle(
                      fontSize: 12,
                      color: value == null
                          ? TAppColors
                              .fieldText
                          : TAppColors.text,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        if (value != null)
          IconButton(
            onPressed: () =>
                onChanged(null),
            icon: const Icon(
              Icons.close,
              size: 16,
            ),
            tooltip: 'Clear',
            visualDensity:
                VisualDensity.compact,
          ),
      ],
    );
  }
}