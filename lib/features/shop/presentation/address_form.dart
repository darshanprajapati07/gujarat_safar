import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/shop.dart';

/// Opens the address form in a sheet; returns the saved address.
Future<Address?> showAddressForm(
  BuildContext context, {
  Address? initial,
  String? name,
}) => showModalBottomSheet<Address>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: AddressForm(initial: initial, name: name),
  ),
);

class AddressForm extends StatefulWidget {
  const AddressForm({super.key, this.initial, this.name});

  final Address? initial;

  /// The account's name, to start the form with.
  final String? name;

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? widget.name ?? '',
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.initial?.phone ?? '',
  );
  late final TextEditingController _line1 = TextEditingController(
    text: widget.initial?.line1 ?? '',
  );
  late final TextEditingController _line2 = TextEditingController(
    text: widget.initial?.line2 ?? '',
  );
  late final TextEditingController _city = TextEditingController(
    text: widget.initial?.city ?? '',
  );
  late final TextEditingController _district = TextEditingController(
    text: widget.initial?.district ?? '',
  );
  late final TextEditingController _state = TextEditingController(
    text: widget.initial?.state ?? 'Gujarat',
  );
  late final TextEditingController _pin = TextEditingController(
    text: widget.initial?.pin ?? '',
  );
  bool _tried = false;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _name,
      _phone,
      _line1,
      _line2,
      _city,
      _district,
      _state,
      _pin,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Address get _value => Address(
    name: _name.text.trim(),
    phone: Address.normalPhone(_phone.text),
    line1: _line1.text.trim(),
    line2: _line2.text.trim().isEmpty ? null : _line2.text.trim(),
    city: _city.text.trim(),
    district: _district.text.trim().isEmpty ? null : _district.text.trim(),
    state: _state.text.trim(),
    pin: Address.digits(_pin.text),
  );

  void _save() {
    final Address a = _value;
    if (!a.isValid) {
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop(a);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget field(
      TextEditingController c,
      String label, {
      TextInputType? type,
      int? max,
      List<TextInputFormatter>? formatters,
      Iterable<String>? autofill,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextField(
        controller: c,
        keyboardType: type,
        maxLength: max,
        inputFormatters: formatters,
        autofillHints: autofill,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: label, counterText: ''),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.shopDeliverTo, style: AppTextStyles.heritageH3),
            const SizedBox(height: AppSpacing.sm),
            field(
              _name,
              l10n.shopAddressName,
              max: 60,
              autofill: const <String>[AutofillHints.name],
            ),
            field(
              _phone,
              l10n.shopAddressPhone,
              type: TextInputType.phone,
              max: 15,
              autofill: const <String>[AutofillHints.telephoneNumber],
            ),
            field(
              _line1,
              l10n.shopAddressLine1,
              max: 120,
              autofill: const <String>[AutofillHints.streetAddressLine1],
            ),
            field(_line2, l10n.shopAddressLine2, max: 120),
            Row(
              children: <Widget>[
                Expanded(
                  child: field(
                    _city,
                    l10n.shopAddressCity,
                    max: 60,
                    autofill: const <String>[AutofillHints.addressCity],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: field(_district, l10n.shopAddressDistrict, max: 60),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: field(
                    _state,
                    l10n.shopAddressState,
                    max: 40,
                    autofill: const <String>[AutofillHints.addressState],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: field(
                    _pin,
                    l10n.shopAddressPin,
                    type: TextInputType.number,
                    max: 6,
                    formatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    autofill: const <String>[AutofillHints.postalCode],
                  ),
                ),
              ],
            ),
            if (_tried && !_value.isValid)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  l10n.shopAddressBad,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            Text(
              l10n.shopAddressHint,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(onPressed: _save, child: Text(l10n.shopAddressSave)),
          ],
        ),
      ),
    );
  }
}
