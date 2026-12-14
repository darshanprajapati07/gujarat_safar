import '../../../models/culture_category.dart';

/// Where the user lives, at the level the app needs: no street address.
enum HomeArea { gujarat, india, abroad }

/// Optional, in bands: the app never asks for a date of birth.
enum AgeGroup {
  age13to17,
  age18to24,
  age25to34,
  age35to49,
  age50to64,
  age65plus,
}

/// A Gujarat district, with its Gujarati and English names.
class GujaratDistrict {
  const GujaratDistrict(this.id, this.gu, this.en);

  final String id;
  final String gu;
  final String en;

  String label(String languageCode) => languageCode == 'en' ? en : gu;

  static GujaratDistrict? byId(String? id) {
    if (id == null) return null;
    for (final GujaratDistrict d in all) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Gujarat's districts, in English alphabetical order.
  static const List<GujaratDistrict> all = <GujaratDistrict>[
    GujaratDistrict('ahmedabad', 'અમદાવાદ', 'Ahmedabad'),
    GujaratDistrict('amreli', 'અમરેલી', 'Amreli'),
    GujaratDistrict('anand', 'આણંદ', 'Anand'),
    GujaratDistrict('aravalli', 'અરવલ્લી', 'Aravalli'),
    GujaratDistrict('banaskantha', 'બનાસકાંઠા', 'Banaskantha'),
    GujaratDistrict('bharuch', 'ભરૂચ', 'Bharuch'),
    GujaratDistrict('bhavnagar', 'ભાવનગર', 'Bhavnagar'),
    GujaratDistrict('botad', 'બોટાદ', 'Botad'),
    GujaratDistrict('chhota_udaipur', 'છોટા ઉદેપુર', 'Chhota Udaipur'),
    GujaratDistrict('dahod', 'દાહોદ', 'Dahod'),
    GujaratDistrict('dang', 'ડાંગ', 'Dang'),
    GujaratDistrict('devbhumi_dwarka', 'દેવભૂમિ દ્વારકા', 'Devbhumi Dwarka'),
    GujaratDistrict('gandhinagar', 'ગાંધીનગર', 'Gandhinagar'),
    GujaratDistrict('gir_somnath', 'ગીર સોમનાથ', 'Gir Somnath'),
    GujaratDistrict('jamnagar', 'જામનગર', 'Jamnagar'),
    GujaratDistrict('junagadh', 'જૂનાગઢ', 'Junagadh'),
    GujaratDistrict('kheda', 'ખેડા', 'Kheda'),
    GujaratDistrict('kutch', 'કચ્છ', 'Kutch'),
    GujaratDistrict('mahisagar', 'મહીસાગર', 'Mahisagar'),
    GujaratDistrict('mehsana', 'મહેસાણા', 'Mehsana'),
    GujaratDistrict('morbi', 'મોરબી', 'Morbi'),
    GujaratDistrict('narmada', 'નર્મદા', 'Narmada'),
    GujaratDistrict('navsari', 'નવસારી', 'Navsari'),
    GujaratDistrict('panchmahal', 'પંચમહાલ', 'Panchmahal'),
    GujaratDistrict('patan', 'પાટણ', 'Patan'),
    GujaratDistrict('porbandar', 'પોરબંદર', 'Porbandar'),
    GujaratDistrict('rajkot', 'રાજકોટ', 'Rajkot'),
    GujaratDistrict('sabarkantha', 'સાબરકાંઠા', 'Sabarkantha'),
    GujaratDistrict('surat', 'સુરત', 'Surat'),
    GujaratDistrict('surendranagar', 'સુરેન્દ્રનગર', 'Surendranagar'),
    GujaratDistrict('tapi', 'તાપી', 'Tapi'),
    GujaratDistrict('vadodara', 'વડોદરા', 'Vadodara'),
    GujaratDistrict('valsad', 'વલસાડ', 'Valsad'),
    GujaratDistrict('vav_tharad', 'વાવ-થરાદ', 'Vav-Tharad'),
  ];
}

/// Limits shared by the forms, the repository and (mirrored) the
/// Firestore rules.
abstract final class ProfileLimits {
  static const int nameMin = 2;
  static const int nameMax = 60;
  static const int placeMax = 60;
  static const int aboutMax = 200;
  static const int interestsMax = 10;

  /// 7–15 digits, optionally starting with +.
  static final RegExp phone = RegExp(r'^\+?[0-9]{7,15}$');

  /// Removes spaces, dashes and brackets people type in phone numbers.
  static String normalizePhone(String raw) =>
      raw.replaceAll(RegExp(r'[\s\-()]'), '');
}

/// The signed-in user's profile, stored at `profiles/{uid}`. Only the user
/// can read or change it.
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.homeArea,
    this.phone,
    this.district,
    this.place,
    this.city,
    this.ageGroup,
    this.interests = const <CultureCategory>[],
    this.language = 'gu',
    this.about,
    this.createdAt,
  });

  final String fullName;
  final String? phone;
  final HomeArea homeArea;

  /// A [GujaratDistrict.id], when [homeArea] is Gujarat.
  final String? district;

  /// State (elsewhere in India) or country (abroad).
  final String? place;
  final String? city;
  final AgeGroup? ageGroup;
  final List<CultureCategory> interests;

  /// 'gu' or 'en'.
  final String language;
  final String? about;
  final DateTime? createdAt;

  static const int schema = 1;

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /// Up to two initials for the avatar.
  String get initials {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    String first(String s) => String.fromCharCodes(s.runes.take(1));
    return parts.length == 1
        ? first(parts.first)
        : '${first(parts.first)}${first(parts.last)}';
  }

  /// The fields the user edits, as stored. Optional fields left empty are
  /// absent. Timestamps are added by the repository.
  Map<String, Object> toJson() {
    String? clean(String? s) {
      final String? t = s?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    final String? phoneValue = clean(phone) == null
        ? null
        : ProfileLimits.normalizePhone(phone!);
    final String? districtValue = homeArea == HomeArea.gujarat
        ? clean(district)
        : null;
    final String? placeValue = homeArea == HomeArea.gujarat
        ? null
        : clean(place);
    return <String, Object>{
      'schema': schema,
      'fullName': fullName.trim(),
      'homeArea': homeArea.name,
      'phone': ?phoneValue,
      'district': ?districtValue,
      'place': ?placeValue,
      'city': ?clean(city),
      'ageGroup': ?ageGroup?.name,
      'interests': <String>[
        for (final CultureCategory c in interests.take(
          ProfileLimits.interestsMax,
        ))
          c.name,
      ],
      'language': language == 'en' ? 'en' : 'gu',
      'about': ?clean(about),
    };
  }

  /// Every optional field, so an update can delete the ones left empty.
  static const List<String> optionalFields = <String>[
    'phone',
    'district',
    'place',
    'city',
    'ageGroup',
    'about',
  ];

  /// Null when [json] isn't a usable profile.
  static UserProfile? tryFrom(Map<String, dynamic>? json) {
    if (json == null) return null;
    final Object? name = json['fullName'];
    if (name is! String || name.trim().isEmpty) return null;
    T? pick<T extends Enum>(List<T> values, Object? raw) {
      for (final T v in values) {
        if (v.name == raw) return v;
      }
      return null;
    }

    String? str(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
    final Object? rawInterests = json['interests'];
    final Object? created = json['createdAt'];
    return UserProfile(
      fullName: name.trim(),
      phone: str(json['phone']),
      homeArea: pick(HomeArea.values, json['homeArea']) ?? HomeArea.gujarat,
      district: str(json['district']),
      place: str(json['place']),
      city: str(json['city']),
      ageGroup: pick(AgeGroup.values, json['ageGroup']),
      interests: <CultureCategory>[
        if (rawInterests is List)
          for (final Object? i in rawInterests)
            ?pick(CultureCategory.values, i),
      ],
      language: json['language'] == 'en' ? 'en' : 'gu',
      about: str(json['about']),
      createdAt: created is DateTime ? created : null,
    );
  }

  UserProfile copyWith({String? fullName}) => UserProfile(
    fullName: fullName ?? this.fullName,
    phone: phone,
    homeArea: homeArea,
    district: district,
    place: place,
    city: city,
    ageGroup: ageGroup,
    interests: interests,
    language: language,
    about: about,
    createdAt: createdAt,
  );
}
