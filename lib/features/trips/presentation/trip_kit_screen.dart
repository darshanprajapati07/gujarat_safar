import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/trip.dart';
import '../application/stop_facts_provider.dart';
import '../application/trip_kit_controller.dart';
import '../application/trips_controller.dart';
import '../domain/trip_checks.dart';
import '../domain/trip_kit.dart';

/// A trip's toolkit: the packing list, the money shared by everyone on the
/// trip, and bookings kept on this phone only.
class TripKitScreen extends ConsumerWidget {
  const TripKitScreen({super.key, required this.tripId, this.initialTab = 0});

  final String tripId;
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Trip? trip = ref.watch(tripProvider(tripId));
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab.clamp(0, 2),
      child: GSTextileBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(trip?.title ?? l10n.kitTitle),
            bottom: TabBar(
              labelColor: AppColors.maroon,
              indicatorColor: AppColors.maroon,
              unselectedLabelColor: AppColors.mutedBrown,
              tabs: <Widget>[
                Tab(text: l10n.kitPacking),
                Tab(text: l10n.kitBudget),
                Tab(text: l10n.kitBookings),
              ],
            ),
          ),
          body: trip == null
              ? const SizedBox.shrink()
              : TabBarView(
                  children: <Widget>[
                    _Packing(trip: trip),
                    _Budget(trip: trip),
                    _Bookings(trip: trip),
                  ],
                ),
        ),
      ),
    );
  }
}

String packItemLabel(AppLocalizations l10n, PackItem i) => switch (i) {
  PackItem.idCard => l10n.packIdCard,
  PackItem.phoneCharger => l10n.packCharger,
  PackItem.powerBank => l10n.packPowerBank,
  PackItem.medicines => l10n.packMedicines,
  PackItem.waterBottle => l10n.packWater,
  PackItem.cash => l10n.packCash,
  PackItem.woollens => l10n.packWoollens,
  PackItem.sunHat => l10n.packSunHat,
  PackItem.sunscreen => l10n.packSunscreen,
  PackItem.cottonClothes => l10n.packCotton,
  PackItem.umbrella => l10n.packUmbrella,
  PackItem.rainShoes => l10n.packRainShoes,
  PackItem.templeClothes => l10n.packTempleClothes,
  PackItem.slipOnShoes => l10n.packSlipOns,
  PackItem.binoculars => l10n.packBinoculars,
  PackItem.safariPermit => l10n.packSafariPermit,
  PackItem.earthColours => l10n.packEarthColours,
  PackItem.sunglasses => l10n.packSunglasses,
  PackItem.lipBalm => l10n.packLipBalm,
  PackItem.rannPermit => l10n.packRannPermit,
  PackItem.swimwear => l10n.packSwimwear,
  PackItem.walkingShoes => l10n.packWalkingShoes,
};

class _Packing extends ConsumerStatefulWidget {
  const _Packing({required this.trip});

  final Trip trip;

  @override
  ConsumerState<_Packing> createState() => _PackingState();
}

class _PackingState extends ConsumerState<_Packing> {
  final TextEditingController _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String t = _add.text.trim();
    if (t.isEmpty) return;
    await ref.read(tripKitsProvider.notifier).addLine(widget.trip.id, t);
    _add.clear();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripKit kit = ref.watch(tripKitProvider(widget.trip.id));
    final TripKitsController ctl = ref.read(tripKitsProvider.notifier);
    final Map<String, StopFacts> facts =
        ref.watch(stopFactsProvider).value ?? const <String, StopFacts>{};
    final List<PackGroup> groups = packGroupsFor(widget.trip, facts);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: <Widget>[
        Text(
          l10n.kitPackingIntro,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (kit.packing.isNotEmpty) ...<Widget>[
          ClipRRect(
            borderRadius: AppRadius.pillBorder,
            child: LinearProgressIndicator(
              value: kit.packedCount / kit.packing.length,
              minHeight: 8,
              color: AppColors.green,
              backgroundColor: AppColors.lightGold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.kitPackedOf(kit.packedCount, kit.packing.length),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        FilledButton.icon(
          onPressed: () => ctl.addReadyMade(widget.trip.id, groups),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.maroon,
            foregroundColor: AppColors.warmWhite,
          ),
          icon: const Icon(Icons.auto_awesome_outlined),
          label: Text(
            kit.started ? l10n.kitPackingAddMore : l10n.kitPackingReadyMade,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.kitPackingWhy,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final PackLine line in kit.packing)
          Dismissible(
            key: ValueKey<String>(line.key),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => ctl.removeLine(widget.trip.id, line.key),
            background: Container(
              alignment: AlignmentDirectional.centerEnd,
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
              color: AppColors.error,
              child: const Icon(
                Icons.delete_outline,
                color: AppColors.warmWhite,
              ),
            ),
            child: CheckboxListTile(
              value: line.packed,
              activeColor: AppColors.green,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (_) => ctl.togglePacked(widget.trip.id, line.key),
              title: Text(
                line.item != null
                    ? packItemLabel(l10n, line.item!)
                    : line.text!,
                style: AppTextStyles.body.copyWith(
                  decoration: line.packed ? TextDecoration.lineThrough : null,
                  color: line.packed
                      ? AppColors.mutedBrown
                      : AppColors.deepBrown,
                ),
              ),
              secondary: IconButton(
                tooltip: l10n.kitRemove,
                icon: const Icon(Icons.close_rounded, size: 20),
                color: AppColors.mutedBrown,
                onPressed: () => ctl.removeLine(widget.trip.id, line.key),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (kit.packing.length < TripKit.maxLines)
          TextField(
            controller: _add,
            maxLength: TripKit.maxText,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: l10n.kitPackingAddHint,
              filled: true,
              fillColor: AppColors.warmWhite,
              suffixIcon: IconButton(
                tooltip: l10n.kitAdd,
                icon: const Icon(Icons.add_rounded),
                onPressed: _submit,
              ),
            ),
          ),
      ],
    );
  }
}

String spendLabel(AppLocalizations l10n, SpendKind k) => switch (k) {
  SpendKind.travel => l10n.spendTravel,
  SpendKind.stay => l10n.spendStay,
  SpendKind.food => l10n.spendFood,
  SpendKind.tickets => l10n.spendTickets,
  SpendKind.shopping => l10n.spendShopping,
  SpendKind.other => l10n.spendOther,
};

IconData spendIcon(SpendKind k) => switch (k) {
  SpendKind.travel => Icons.directions_bus_outlined,
  SpendKind.stay => Icons.hotel_outlined,
  SpendKind.food => Icons.restaurant_outlined,
  SpendKind.tickets => Icons.confirmation_number_outlined,
  SpendKind.shopping => Icons.shopping_bag_outlined,
  SpendKind.other => Icons.more_horiz_rounded,
};

class _Budget extends ConsumerWidget {
  const _Budget({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripKit kit = ref.watch(tripKitProvider(trip.id));
    final TripKitsController ctl = ref.read(tripKitsProvider.notifier);
    final NumberFormat money = NumberFormat.decimalPattern('en_IN');
    String rs(int v) => '₹${money.format(v)}';
    final List<String> names = kit.people.isEmpty
        ? <String>[l10n.kitMe]
        : kit.people;
    final List<int> paid = kit.paidByPerson();
    final List<Settlement> settle = kit.settle();
    final Map<SpendKind, int> byKind = kit.byKind();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.maroon,
        foregroundColor: AppColors.warmWhite,
        onPressed: () => _editExpense(context, ref, trip, kit, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.kitAddSpend),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          96,
        ),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.maroon,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.gold, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.kitTotal,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.lightGold,
                  ),
                ),
                Text(
                  rs(kit.total),
                  style: AppTextStyles.heritageH1.copyWith(
                    color: AppColors.cream,
                  ),
                ),
                if (kit.total > 0)
                  Text(
                    <String>[
                      l10n.kitPerPerson(
                        rs((kit.total / kit.headCount).round()),
                      ),
                      if (trip.days.length > 1)
                        l10n.kitPerDay(
                          rs((kit.total / trip.days.length).round()),
                        ),
                    ].join(' · '),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.lightGold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.kitPeople(kit.headCount),
                  style: AppTextStyles.title.copyWith(color: AppColors.maroon),
                ),
              ),
              TextButton.icon(
                onPressed: () => _editPeople(context, ref, trip, kit),
                icon: const Icon(Icons.group_add_outlined, size: 20),
                label: Text(l10n.kitEditPeople),
              ),
            ],
          ),
          Text(
            l10n.kitPeopleNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (int i = 0; i < names.length; i++)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.lightMaroon,
                child: Text(
                  names[i].characters.first,
                  style: AppTextStyles.body.copyWith(color: AppColors.maroon),
                ),
              ),
              title: Text(names[i], style: AppTextStyles.body),
              trailing: Text(
                l10n.kitPaid(rs(paid[i])),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ),
          if (kit.headCount > 1 && kit.total > 0) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.lightGold,
                borderRadius: AppRadius.cardBorder,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.kitSettleTitle,
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.deepBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (settle.isEmpty)
                    Text(l10n.kitSettledUp, style: AppTextStyles.body),
                  for (final Settlement s in settle)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        l10n.kitOwes(names[s.from], names[s.to], rs(s.rupees)),
                        style: AppTextStyles.body,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (byKind.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.kitByKind,
              style: AppTextStyles.title.copyWith(color: AppColors.maroon),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final MapEntry<SpendKind, int> e in byKind.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: <Widget>[
                    Icon(spendIcon(e.key), size: 18, color: AppColors.maroon),
                    const SizedBox(width: AppSpacing.xs),
                    SizedBox(
                      width: 96,
                      child: Text(
                        spendLabel(l10n, e.key),
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: AppRadius.pillBorder,
                        child: LinearProgressIndicator(
                          value: e.value / kit.total,
                          minHeight: 8,
                          color: AppColors.terracotta,
                          backgroundColor: AppColors.lightMaroon,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(rs(e.value), style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (kit.expenses.isEmpty)
            Text(
              l10n.kitNoSpend,
              style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
            ),
          for (final Expense e in kit.expenses)
            Dismissible(
              key: ValueKey<String>(e.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => ctl.removeExpense(trip.id, e.id),
              background: Container(
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                color: AppColors.error,
                child: const Icon(
                  Icons.delete_outline,
                  color: AppColors.warmWhite,
                ),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => _editExpense(context, ref, trip, kit, e),
                leading: Icon(spendIcon(e.kind), color: AppColors.maroon),
                title: Text(e.what, style: AppTextStyles.body),
                subtitle: Text(
                  <String>[
                    spendLabel(l10n, e.kind),
                    if (e.paidBy < names.length)
                      l10n.kitPaidBy(names[e.paidBy]),
                    if (e.day != null) l10n.tripDay(e.day! + 1),
                  ].join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                trailing: Text(rs(e.rupees), style: AppTextStyles.title),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _editPeople(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
  TripKit kit,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<TextEditingController> fields = <TextEditingController>[
    for (final String p
        in kit.people.isEmpty ? <String>[l10n.kitMe] : kit.people)
      TextEditingController(text: p),
  ];
  final List<String>? names = await showDialog<List<String>>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => AlertDialog(
        title: Text(l10n.kitEditPeople),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              for (int i = 0; i < fields.length; i++)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: fields[i],
                        maxLength: 40,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: l10n.kitPersonN(i + 1),
                        ),
                      ),
                    ),
                    if (fields.length > 1)
                      IconButton(
                        tooltip: l10n.kitRemove,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => fields.removeAt(i)),
                      ),
                  ],
                ),
              if (fields.length < TripKit.maxPeople)
                TextButton.icon(
                  onPressed: () =>
                      setState(() => fields.add(TextEditingController())),
                  icon: const Icon(Icons.person_add_alt_outlined),
                  label: Text(l10n.kitAddPerson),
                ),
              Text(
                l10n.kitPeopleWarn,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(<String>[
              for (final TextEditingController f in fields) f.text,
            ]),
            child: Text(l10n.kitSave),
          ),
        ],
      ),
    ),
  );
  if (names == null) return;
  final List<String> kept = <String>[
    for (final String n in names)
      if (n.trim().isNotEmpty) n.trim(),
  ];
  // Only "me": keep the list empty so it reads as just the user.
  await ref
      .read(tripKitsProvider.notifier)
      .setPeople(
        trip.id,
        kept.length == 1 && kept.first == l10n.kitMe ? const <String>[] : kept,
      );
}

Future<void> _editExpense(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
  TripKit kit,
  Expense? current,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final TextEditingController what = TextEditingController(text: current?.what);
  final TextEditingController amount = TextEditingController(
    text: current == null ? '' : '${current.rupees}',
  );
  SpendKind kind = current?.kind ?? SpendKind.food;
  int paidBy = current?.paidBy ?? 0;
  int? day = current?.day;
  final List<String> names = kit.people.isEmpty
      ? <String>[l10n.kitMe]
      : kit.people;
  final bool? ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                current == null ? l10n.kitAddSpend : l10n.kitEditSpend,
                style: AppTextStyles.heritageH3.copyWith(
                  color: AppColors.maroon,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: what,
                maxLength: TripKit.maxText,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.kitSpendWhat),
              ),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: InputDecoration(
                  labelText: l10n.kitSpendAmount,
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final SpendKind k in SpendKind.values)
                    ChoiceChip(
                      selected: k == kind,
                      avatar: Icon(spendIcon(k), size: 18),
                      label: Text(spendLabel(l10n, k)),
                      onSelected: (_) => setState(() => kind = k),
                    ),
                ],
              ),
              if (names.length > 1) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.kitWhoPaid, style: AppTextStyles.bodySmall),
                Wrap(
                  spacing: 6,
                  children: <Widget>[
                    for (int i = 0; i < names.length; i++)
                      ChoiceChip(
                        selected: i == paidBy,
                        label: Text(names[i]),
                        onSelected: (_) => setState(() => paidBy = i),
                      ),
                  ],
                ),
              ],
              if (trip.days.length > 1) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  children: <Widget>[
                    for (int d = 0; d < trip.days.length; d++)
                      ChoiceChip(
                        selected: day == d,
                        label: Text(l10n.tripDay(d + 1)),
                        onSelected: (bool on) =>
                            setState(() => day = on ? d : null),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.maroon,
                  foregroundColor: AppColors.warmWhite,
                ),
                child: Text(l10n.kitSave),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (ok != true) return;
  final int? rupees = int.tryParse(amount.text);
  if (rupees == null || rupees <= 0 || rupees > TripKit.maxRupees) return;
  final String text = what.text.trim().isEmpty
      ? spendLabel(l10n, kind)
      : what.text.trim();
  await ref
      .read(tripKitsProvider.notifier)
      .putExpense(
        trip.id,
        Expense(
          id:
              current?.id ??
              'e${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
          what: text,
          rupees: rupees,
          kind: kind,
          paidBy: paidBy,
          day: day,
        ),
      );
}

String bookingLabel(AppLocalizations l10n, BookingKind k) => switch (k) {
  BookingKind.bus => l10n.bookBus,
  BookingKind.train => l10n.bookTrain,
  BookingKind.flight => l10n.bookFlight,
  BookingKind.stay => l10n.bookStay,
  BookingKind.safari => l10n.bookSafari,
  BookingKind.permit => l10n.bookPermit,
  BookingKind.other => l10n.bookOther,
};

IconData bookingIcon(BookingKind k) => switch (k) {
  BookingKind.bus => Icons.directions_bus_outlined,
  BookingKind.train => Icons.train_outlined,
  BookingKind.flight => Icons.flight_outlined,
  BookingKind.stay => Icons.hotel_outlined,
  BookingKind.safari => Icons.forest_outlined,
  BookingKind.permit => Icons.badge_outlined,
  BookingKind.other => Icons.confirmation_number_outlined,
};

class _Bookings extends ConsumerWidget {
  const _Bookings({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Booking> list =
        ref.watch(tripBookingsProvider)[trip.id] ?? const <Booking>[];
    final List<Booking> sorted = List<Booking>.of(list)
      ..sort((Booking a, Booking b) => (a.day ?? 99).compareTo(b.day ?? 99));
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.maroon,
        foregroundColor: AppColors.warmWhite,
        onPressed: () => _editBooking(context, ref, trip, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.kitAddBooking),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          96,
        ),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: AppColors.green,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.kitBookingsPrivate,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (sorted.isEmpty)
            Text(
              l10n.kitNoBookings,
              style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
            ),
          for (final Booking b in sorted)
            Card(
              color: AppColors.warmWhite,
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.cardBorder,
                side: BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                onTap: () => _editBooking(context, ref, trip, b),
                leading: Icon(bookingIcon(b.kind), color: AppColors.maroon),
                title: Text(b.title, style: AppTextStyles.body),
                subtitle: Text(
                  <String>[
                    bookingLabel(l10n, b.kind),
                    if (b.day != null) l10n.tripDay(b.day! + 1),
                    if (b.note.isNotEmpty) b.note,
                  ].join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                trailing: b.reference.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.kitCopyRef,
                        icon: const Icon(Icons.copy_rounded, size: 20),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: b.reference),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.kitCopied(b.reference)),
                              ),
                            );
                          }
                        },
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _editBooking(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
  Booking? current,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final TextEditingController title = TextEditingController(
    text: current?.title,
  );
  final TextEditingController reference = TextEditingController(
    text: current?.reference,
  );
  final TextEditingController note = TextEditingController(text: current?.note);
  BookingKind kind = current?.kind ?? BookingKind.bus;
  int? day = current?.day;
  String? warning;
  final String? action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final BookingKind k in BookingKind.values)
                    ChoiceChip(
                      selected: k == kind,
                      avatar: Icon(bookingIcon(k), size: 18),
                      label: Text(bookingLabel(l10n, k)),
                      onSelected: (_) => setState(() => kind = k),
                    ),
                ],
              ),
              TextField(
                controller: title,
                maxLength: Booking.maxText,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.kitBookingWhat),
              ),
              TextField(
                controller: reference,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: l10n.kitBookingRef,
                  helperText: l10n.kitBookingRefHelp,
                  helperMaxLines: 3,
                  errorText: warning,
                  errorMaxLines: 3,
                ),
              ),
              TextField(
                controller: note,
                maxLength: 300,
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(labelText: l10n.kitBookingNote),
              ),
              if (trip.days.length > 1)
                Wrap(
                  spacing: 6,
                  children: <Widget>[
                    for (int d = 0; d < trip.days.length; d++)
                      ChoiceChip(
                        selected: day == d,
                        label: Text(l10n.tripDay(d + 1)),
                        onSelected: (bool on) =>
                            setState(() => day = on ? d : null),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  if (current != null)
                    TextButton(
                      onPressed: () => Navigator.of(context).pop('delete'),
                      child: Text(
                        l10n.kitRemove,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (looksLikeIdNumber(reference.text) ||
                          looksLikeIdNumber(note.text)) {
                        setState(() => warning = l10n.kitBookingIdWarn);
                        return;
                      }
                      Navigator.of(context).pop('save');
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: AppColors.warmWhite,
                    ),
                    child: Text(l10n.kitSave),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  final TripBookingsController ctl = ref.read(tripBookingsProvider.notifier);
  if (action == 'delete' && current != null) {
    await ctl.remove(trip.id, current.id);
    return;
  }
  if (action != 'save') return;
  final String t = title.text.trim().isEmpty
      ? bookingLabel(l10n, kind)
      : title.text.trim();
  await ctl.put(
    trip.id,
    Booking(
      id:
          current?.id ??
          'b${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
      kind: kind,
      title: t,
      reference: reference.text.trim(),
      note: note.text.trim(),
      day: day,
    ),
  );
}
