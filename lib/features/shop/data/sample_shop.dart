import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/artisan_item.dart';
import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/product_item.dart';
import '../../../models/verification_status.dart';

/// Sample items for trying the Haat bazaar on a test phone.
///
/// They exist only in builds made with `--dart-define=GS_SAMPLES=true`, and
/// only after the Settings switch is turned on. They are never in the
/// database, every name says "Sample", the maker is "Sample maker", and
/// checkout refuses to place an order for them. The prices are made up for
/// testing sort and filters; they are not any maker's prices.
const bool sampleBuild = bool.fromEnvironment('GS_SAMPLES');

const String sampleIdPrefix = 'sample-';
const String sampleMakerId = 'sample-maker';

bool isSampleId(String id) => id.startsWith(sampleIdPrefix);

class SampleMode extends Notifier<bool> {
  static const String storageKey = 'shop_samples_v1';

  @override
  bool build() =>
      sampleBuild &&
      (ref.watch(sharedPreferencesProvider).getBool(storageKey) ?? false);

  Future<void> set(bool on) async {
    state = sampleBuild && on;
    await ref.read(sharedPreferencesProvider).setBool(storageKey, state);
  }
}

final sampleModeProvider = NotifierProvider<SampleMode, bool>(SampleMode.new);

const FeaturedItem _maker = FeaturedItem(
  id: sampleMakerId,
  title: LocalizedText(
    gu: 'નમૂનાના કારીગર (સાચા નથી)',
    en: 'Sample maker (not real)',
  ),
);

const ArtisanItem sampleMaker = ArtisanItem(
  id: sampleMakerId,
  name: LocalizedText(
    gu: 'નમૂનાના કારીગર (સાચા નથી)',
    en: 'Sample maker (not real)',
  ),
  status: VerificationStatus.verified,
  about: LocalizedText(
    gu: 'આ કારીગર ફક્ત એપ ચકાસવા માટે છે. તેમની વસ્તુઓ ખરીદી શકાતી નથી.',
    en:
        'This maker exists only to try the app. Their items cannot be '
        'bought.',
  ),
  takesOrders: true,
  shipsIndia: true,
  acceptsCod: true,
  shippingInr: 80,
);

ProductItem _item(
  String id,
  String craftId,
  String craftEn,
  String craftGu,
  String en,
  String gu,
  int price, {
  int? stock,
}) => ProductItem(
  id: '$sampleIdPrefix$id',
  name: LocalizedText(gu: 'નમૂનો · $gu', en: 'Sample · $en'),
  status: VerificationStatus.verified,
  description: const LocalizedText(
    gu:
        'આ નમૂનાની વસ્તુ છે, ફક્ત એપ ચકાસવા માટે. તે સાચી નથી, તેની '
        'કિંમત બનાવટી છે અને તેનો ઓર્ડર આપી શકાતો નથી.',
    en:
        'This is a sample item, only for trying the app. It is not real, '
        'its price is made up, and it cannot be ordered.',
  ),
  location: const LocalizedText(gu: 'નમૂનો', en: 'Sample'),
  craftCategory: LocalizedText(gu: craftGu, en: craftEn),
  priceInr: price,
  stock: stock,
  sellable: true,
  artisan: _maker,
  craft: FeaturedItem(
    id: craftId,
    title: LocalizedText(gu: craftGu, en: craftEn),
  ),
);

final List<ProductItem> sampleItems = <ProductItem>[
  _item(
    'chair',
    'lp-sankheda-furniture',
    'Sankheda furniture',
    'સંખેડા ફર્નિચર',
    'Sankheda chair',
    'સંખેડા ખુરશી',
    6500,
    stock: 3,
  ),
  _item(
    'swing',
    'lp-sankheda-furniture',
    'Sankheda furniture',
    'સંખેડા ફર્નિચર',
    'Sankheda swing seat',
    'સંખેડા હીંચકો',
    14500,
    stock: 1,
  ),
  _item(
    'dupatta',
    'lp-jamnagari-bandhani',
    'Jamnagari bandhani',
    'જામનગરી બાંધણી',
    'Bandhani dupatta',
    'બાંધણી દુપટ્ટો',
    1800,
    stock: 12,
  ),
  _item(
    'cushion',
    'lp-kutch-embroidery',
    'Kutch embroidery',
    'કચ્છી ભરતકામ',
    'Embroidered cushion cover',
    'ભરતકામવાળું ગાદી કવર',
    950,
    stock: 8,
  ),
  _item(
    'patola',
    'lp-patan-patola',
    'Patan patola',
    'પાટણનાં પટોળાં',
    'Patola silk stole',
    'પટોળાની રેશમી ઓઢણી',
    32000,
    stock: 0,
  ),
  _item(
    'ajrakh',
    'lp-ajrakh',
    'Kutch ajrakh',
    'કચ્છી અજરખ',
    'Ajrakh cotton dupatta',
    'અજરખ સુતરાઉ દુપટ્ટો',
    1400,
    stock: 6,
  ),
  _item(
    'shawl',
    'lp-kachchh-shawl',
    'Kachchh shawl',
    'કચ્છી શાલ',
    'Woollen shawl',
    'ઊનની શાલ',
    3200,
    stock: 4,
  ),
  _item(
    'rogan',
    'lp-kutch-rogan',
    'Kutch rogan art',
    'કચ્છી રોગાન કળા',
    'Rogan painted frame',
    'રોગાન ચિત્રવાળી ફ્રેમ',
    4800,
    stock: 2,
  ),
  _item(
    'pot',
    'lp-khavda-pottery',
    'Khavda pottery',
    'ખાવડાનાં માટીકામ',
    'Painted clay pot',
    'ચિત્રવાળું માટલું',
    650,
    stock: 10,
  ),
  _item(
    'bell',
    'lp-copper-bells',
    'Copper bells of Kutch',
    'કચ્છની તાંબાની ઘંટડીઓ',
    'Set of copper bells',
    'તાંબાની ઘંટડીઓનો સેટ',
    1200,
  ),
  _item(
    'beads',
    'lp-saurashtra-beadwork',
    'Saurashtra beadwork',
    'સૌરાષ્ટ્રનું મોતીકામ',
    'Beadwork toran',
    'મોતીકામનું તોરણ',
    2200,
    stock: 5,
  ),
  _item(
    'kite',
    'lp-kites',
    'Kites of Khambhat and Ahmedabad',
    'ખંભાત અને અમદાવાદના પતંગ',
    'Set of ten kites',
    'દસ પતંગનો સેટ',
    300,
    stock: 40,
  ),
];

ProductItem? sampleItem(String id) {
  for (final ProductItem p in sampleItems) {
    if (p.id == id) return p;
  }
  return null;
}
