import 'package:flutter/material.dart';

import '../../../../core/presentation/category_presentation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/culture_category.dart';
import '../../domain/user_profile.dart';

/// What the sign-up and edit forms collect, while they're being filled in.
class ProfileFormData {
  ProfileFormData({
    this.fullName = '',
    this.phone = '',
    this.homeArea = HomeArea.gujarat,
    this.district,
    this.place = '',
    this.city = '',
    this.ageGroup,
    Set<CultureCategory>? interests,
    this.language = 'gu',
    this.about = '',
  }) : interests = interests ?? <CultureCategory>{};

  factory ProfileFormData.from(UserProfile p) => ProfileFormData(
    fullName: p.fullName,
    phone: p.phone ?? '',
    homeArea: p.homeArea,
    district: p.district,
    place: p.place ?? '',
    city: p.city ?? '',
    ageGroup: p.ageGroup,
    interests: p.interests.toSet(),
    language: p.language,
    about: p.about ?? '',
  );

  String fullName;
  String phone;
  HomeArea homeArea;
  String? district;
  String place;
  String city;
  AgeGroup? ageGroup;
  Set<CultureCategory> interests;
  String language;
  String about;

  UserProfile toProfile() => UserProfile(
    fullName: fullName.trim(),
    phone: phone.trim().isEmpty ? null : phone,
    homeArea: homeArea,
    district: district,
    place: place,
    city: city,
    ageGroup: ageGroup,
    interests: <CultureCategory>[
      for (final CultureCategory c in CultureCategory.values)
        if (interests.contains(c)) c,
    ],
    language: language,
    about: about,
  );
}

/// Form validators shared by sign-up and edit.
abstract final class ProfileValidators {
  static String? name(String? v, AppLocalizations l10n) {
    final String t = v?.trim() ?? '';
    if (t.length < ProfileLimits.nameMin) return l10n.authValNameRequired;
    return null;
  }

  static String? phone(String? v, AppLocalizations l10n) {
    final String t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    return ProfileLimits.phone.hasMatch(ProfileLimits.normalizePhone(t))
        ? null
        : l10n.profileValPhone;
  }
}

String homeAreaLabel(HomeArea a, AppLocalizations l10n) => switch (a) {
  HomeArea.gujarat => l10n.homeAreaGujarat,
  HomeArea.india => l10n.homeAreaIndia,
  HomeArea.abroad => l10n.homeAreaAbroad,
};

String ageGroupLabel(AgeGroup a) => switch (a) {
  AgeGroup.age13to17 => '13–17',
  AgeGroup.age18to24 => '18–24',
  AgeGroup.age25to34 => '25–34',
  AgeGroup.age35to49 => '35–49',
  AgeGroup.age50to64 => '50–64',
  AgeGroup.age65plus => '65+',
};

String languageLabel(String code) => code == 'en' ? 'English' : 'ગુજરાતી';

/// A small heading above a group of fields, with "Optional" when it is.
class ProfileFieldLabel extends StatelessWidget {
  const ProfileFieldLabel(this.text, {super.key, this.optional = false});

  final String text;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: text,
              style: AppTextStyles.body.copyWith(
                color: AppColors.deepBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (optional)
              TextSpan(
                text: '  ·  ${l10n.profileOptional}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Phone, where the user is from, city and age group.
class AboutYouFields extends StatefulWidget {
  const AboutYouFields({super.key, required this.data, this.enabled = true});

  final ProfileFormData data;
  final bool enabled;

  @override
  State<AboutYouFields> createState() => _AboutYouFieldsState();
}

class _AboutYouFieldsState extends State<AboutYouFields> {
  late final TextEditingController _phone = TextEditingController(
    text: widget.data.phone,
  );
  late final TextEditingController _place = TextEditingController(
    text: widget.data.place,
  );
  late final TextEditingController _city = TextEditingController(
    text: widget.data.city,
  );

  @override
  void dispose() {
    _phone.dispose();
    _place.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final ProfileFormData d = widget.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ProfileFieldLabel(l10n.profileFieldFrom),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final HomeArea a in HomeArea.values)
              ChoiceChip(
                label: Text(homeAreaLabel(a, l10n)),
                selected: d.homeArea == a,
                onSelected: !widget.enabled
                    ? null
                    : (_) => setState(() => d.homeArea = a),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (d.homeArea == HomeArea.gujarat)
          DropdownButtonFormField<String>(
            key: const ValueKey<String>('district'),
            initialValue: GujaratDistrict.byId(d.district)?.id,
            isExpanded: true,
            menuMaxHeight: 360,
            decoration: InputDecoration(
              labelText: l10n.profileFieldDistrict,
              hintText: l10n.profileDistrictHint,
              prefixIcon: const Icon(Icons.map_outlined),
            ),
            items: <DropdownMenuItem<String>>[
              for (final GujaratDistrict g in GujaratDistrict.all)
                DropdownMenuItem<String>(
                  value: g.id,
                  child: Text(g.label(lang)),
                ),
            ],
            onChanged: !widget.enabled
                ? null
                : (String? v) => setState(() => d.district = v),
          )
        else
          TextFormField(
            key: ValueKey<HomeArea>(d.homeArea),
            controller: _place,
            enabled: widget.enabled,
            maxLength: ProfileLimits.placeMax,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (String v) => d.place = v,
            decoration: InputDecoration(
              labelText: d.homeArea == HomeArea.india
                  ? l10n.profileFieldState
                  : l10n.profileFieldCountry,
              prefixIcon: const Icon(Icons.public_rounded),
              counterText: '',
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _city,
          enabled: widget.enabled,
          maxLength: ProfileLimits.placeMax,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (String v) => d.city = v,
          decoration: InputDecoration(
            labelText: '${l10n.profileFieldCity} (${l10n.profileOptional})',
            prefixIcon: const Icon(Icons.location_city_outlined),
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _phone,
          enabled: widget.enabled,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.telephoneNumber],
          onChanged: (String v) => d.phone = v,
          validator: (String? v) => ProfileValidators.phone(v, l10n),
          decoration: InputDecoration(
            labelText: '${l10n.profileFieldPhone} (${l10n.profileOptional})',
            hintText: l10n.profilePhoneHint,
            helperText: l10n.profilePhoneHelp,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.phone_iphone_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileFieldLabel(l10n.profileFieldAge, optional: true),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final AgeGroup a in AgeGroup.values)
              ChoiceChip(
                label: Text(ageGroupLabel(a)),
                selected: d.ageGroup == a,
                // Tapping the chosen band again clears it.
                onSelected: !widget.enabled
                    ? null
                    : (bool on) => setState(() => d.ageGroup = on ? a : null),
              ),
          ],
        ),
      ],
    );
  }
}

/// Interests, app language and (when editing) a short "about me".
class InterestsFields extends StatefulWidget {
  const InterestsFields({
    super.key,
    required this.data,
    this.showAbout = false,
    this.enabled = true,
  });

  final ProfileFormData data;
  final bool showAbout;
  final bool enabled;

  @override
  State<InterestsFields> createState() => _InterestsFieldsState();
}

class _InterestsFieldsState extends State<InterestsFields> {
  late final TextEditingController _about = TextEditingController(
    text: widget.data.about,
  );

  @override
  void dispose() {
    _about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ProfileFormData d = widget.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ProfileFieldLabel(l10n.profileFieldInterests, optional: true),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final CultureCategory c in CultureCategory.values)
              FilterChip(
                avatar: Icon(c.icon, size: 18, color: AppColors.maroon),
                label: Text(c.label(l10n)),
                selected: d.interests.contains(c),
                onSelected: !widget.enabled
                    ? null
                    : (bool on) => setState(
                        () => on ? d.interests.add(c) : d.interests.remove(c),
                      ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ProfileFieldLabel(l10n.profileFieldLanguage),
        Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            for (final String code in const <String>['gu', 'en'])
              ChoiceChip(
                label: Text(languageLabel(code)),
                selected: d.language == code,
                onSelected: !widget.enabled
                    ? null
                    : (_) => setState(() => d.language = code),
              ),
          ],
        ),
        if (widget.showAbout) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _about,
            enabled: widget.enabled,
            maxLength: ProfileLimits.aboutMax,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (String v) => d.about = v,
            decoration: InputDecoration(
              labelText: '${l10n.profileFieldAbout} (${l10n.profileOptional})',
              hintText: l10n.profileAboutHint,
              alignLabelWithHint: true,
            ),
          ),
        ],
      ],
    );
  }
}
