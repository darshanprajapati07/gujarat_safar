const { test, before, after, beforeEach } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const {
  doc, getDoc, setDoc, getDocs, collection, query, where,
  deleteDoc, serverTimestamp, updateDoc,
} = require('firebase/firestore');

let env;
const anon = () => env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'gujarat-safar-test',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8'),
    },
  });
});

after(async () => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'culture/v'), { status: 'verified' });
    await setDoc(doc(db, 'culture/u'), { status: 'unverified' });
    await setDoc(doc(db, 'events/v'), { status: 'verified' });
    await setDoc(doc(db, 'events/u'), { status: 'unverified' });
    await setDoc(doc(db, 'routes/v'), { status: 'verified' });
    await setDoc(doc(db, 'routes/u'), { status: 'unverified' });
    await setDoc(doc(db, 'artisans/av'), { status: 'verified' });   // consent
    await setDoc(doc(db, 'artisans/avn'), { status: 'verified' });  // no consent
    await setDoc(doc(db, 'artisans/au'), { status: 'unverified' }); // unverified
    await setDoc(doc(db, 'artisan_contacts/av'), { consent: true, phone: '+0' });
    await setDoc(doc(db, 'artisan_contacts/avn'), { consent: false, phone: '+0' });
    await setDoc(doc(db, 'artisan_contacts/au'), { consent: true, phone: '+0' });
  });
});

test('verified content is readable', async () => {
  await assertSucceeds(getDoc(doc(anon(), 'culture/v')));
});

test('unverified content is not readable', async () => {
  await assertFails(getDoc(doc(anon(), 'culture/u')));
});

test('a list query must be limited to verified documents', async () => {
  const c = collection(anon(), 'culture');
  await assertSucceeds(getDocs(query(c, where('status', '==', 'verified'))));
  await assertFails(getDocs(c));
});

test('nobody can write, signed in or not', async () => {
  await assertFails(setDoc(doc(anon(), 'culture/new'), { status: 'verified' }));
  const signedIn = env.authenticatedContext('someone').firestore();
  await assertFails(setDoc(doc(signedIn, 'culture/new'), { status: 'verified' }));
  await assertFails(setDoc(doc(signedIn, 'artisan_contacts/av'), { consent: true }));
});

test('contact: consent and verified artisan can be read', async () => {
  await assertSucceeds(getDoc(doc(anon(), 'artisan_contacts/av')));
});

test('contact: no consent is refused', async () => {
  await assertFails(getDoc(doc(anon(), 'artisan_contacts/avn')));
});

test('contact: unverified artisan is refused even with consent', async () => {
  await assertFails(getDoc(doc(anon(), 'artisan_contacts/au')));
});

test('contact: listing is refused', async () => {
  await assertFails(getDocs(collection(anon(), 'artisan_contacts')));
});

test('unknown collections are closed', async () => {
  await assertFails(getDoc(doc(anon(), 'users/x')));
});

test('admin collections are closed to the app', async () => {
  await assertFails(getDoc(doc(anon(), 'admin_drafts/culture__a')));
  await assertFails(getDoc(doc(anon(), 'admin_consents/a')));
  await assertFails(getDoc(doc(anon(), 'admin_audit/x')));
});
const asRole = (role, claims = {}) =>
  env.authenticatedContext(`u-${role}`, {
    role, email: `${role}@example.invalid`, ...claims,
  }).firestore();
const EDITOR = 'editor@example.invalid';
const VERIFIER = 'verifier@example.invalid';

test('editors save drafts but cannot publish', async () => {
  const ed = asRole('editor');
  await assertSucceeds(setDoc(doc(ed, 'admin_drafts/culture__a'), { status: 'unverified', data: {} }));
  await assertFails(setDoc(doc(ed, 'culture/a'), { status: 'verified' }));
  await assertFails(setDoc(doc(ed, 'admin_drafts/culture__b'), { status: 'verified', verifiedBy: EDITOR }));
});

test('submitting for review must carry your own address', async () => {
  const ed = asRole('editor');
  await assertSucceeds(setDoc(doc(ed, 'admin_drafts/culture__a'), { status: 'inReview', submittedBy: EDITOR }));
  await assertFails(setDoc(doc(ed, 'admin_drafts/culture__b'), { status: 'inReview', submittedBy: 'x@example.invalid' }));
});

test('verifiers publish, but not their own submission without selfVerify', async () => {
  const v = asRole('verifier');
  await assertSucceeds(setDoc(doc(v, 'culture/a'), { status: 'verified' }));
  await assertSucceeds(setDoc(doc(v, 'admin_drafts/culture__a'), { status: 'verified', verifiedBy: VERIFIER, submittedBy: EDITOR }));
  await assertFails(setDoc(doc(v, 'admin_drafts/culture__b'), { status: 'verified', verifiedBy: VERIFIER, submittedBy: VERIFIER }));
  const solo = asRole('verifier', { selfVerify: true });
  await assertSucceeds(setDoc(doc(solo, 'admin_drafts/culture__b'), { status: 'verified', verifiedBy: VERIFIER, submittedBy: VERIFIER }));
});

test('staff read unverified content; anonymous cannot', async () => {
  await assertSucceeds(getDoc(doc(asRole('editor'), 'culture/u')));
  await assertSucceeds(getDocs(collection(asRole('editor'), 'culture')));
  await assertFails(getDoc(doc(anon(), 'culture/u')));
});

test('audit log: your own address only, append-only', async () => {
  const ed = asRole('editor');
  await assertSucceeds(setDoc(doc(ed, 'admin_audit/a1'), { by: EDITOR, action: 'x' }));
  await assertFails(setDoc(doc(ed, 'admin_audit/a2'), { by: 'other@example.invalid' }));
  await assertFails(setDoc(doc(ed, 'admin_audit/a1'), { by: EDITOR, action: 'y' }));
});

test('contacts: only verifiers read or write', async () => {
  await assertSucceeds(getDoc(doc(asRole('verifier'), 'artisan_contacts/avn')));
  await assertSucceeds(setDoc(doc(asRole('verifier'), 'artisan_contacts/new'), { consent: true }));
  await assertFails(getDoc(doc(asRole('editor'), 'artisan_contacts/avn')));
  await assertFails(setDoc(doc(asRole('editor'), 'artisan_contacts/new2'), { consent: true }));
});
// Account backup: users/{uid}. Test data only.
const asUser = (uid) => env.authenticatedContext(uid).firestore();
const backup = (library = { saved_culture_ids: ['c1'] }) => ({
  schema: 1, library, updatedAt: serverTimestamp(),
});

test('backup: a user reads and writes only their own document', async () => {
  await assertSucceeds(setDoc(doc(asUser('alice'), 'users/alice'), backup()));
  await assertSucceeds(getDoc(doc(asUser('alice'), 'users/alice')));
  await assertFails(getDoc(doc(asUser('bob'), 'users/alice')));
  await assertFails(setDoc(doc(asUser('bob'), 'users/alice'), backup()));
  await assertFails(getDoc(doc(anon(), 'users/alice')));
  await assertFails(setDoc(doc(anon(), 'users/anon'), backup()));
  await assertFails(deleteDoc(doc(asUser('bob'), 'users/alice')));
  await assertSucceeds(deleteDoc(doc(asUser('alice'), 'users/alice')));
});

test('backup: shape is fixed', async () => {
  const db = asUser('alice');
  await assertFails(setDoc(doc(db, 'users/alice'), { ...backup(), extra: 1 }));
  await assertFails(setDoc(doc(db, 'users/alice'), backup({ notes: 'x' })));
  await assertSucceeds(setDoc(doc(db, 'users/alice'),
    backup({ trips_v1: '[]', visited_places_v1: '[]' })));
  await assertSucceeds(setDoc(doc(db, 'users/alice'),
    backup({ want_to_go_v1: '[]', yatra_diary_v1: '[]', trip_kit_v1: '[]' })));
  // Bookings stay on the phone: their key is never backed up.
  await assertFails(setDoc(doc(db, 'users/alice'),
    backup({ trip_bookings_v1: '[]' })));
  // Diary photos stay on the phone: their key is never backed up.
  await assertFails(setDoc(doc(db, 'users/alice'),
    backup({ yatra_diary_photos_v1: '{}' })));
  await assertFails(setDoc(doc(db, 'users/alice'), { ...backup(), schema: 2 }));
  await assertFails(setDoc(doc(db, 'users/alice'),
    { schema: 1, library: {}, updatedAt: new Date(0) }));
  await assertFails(getDocs(collection(db, 'users')));
});

test('routes: public reads verified only; list must filter; only verifiers write', async () => {
  await assertSucceeds(getDoc(doc(anon(), 'routes/v')));
  await assertFails(getDoc(doc(anon(), 'routes/u')));
  await assertSucceeds(getDocs(query(collection(anon(), 'routes'), where('status', '==', 'verified'))));
  await assertFails(getDocs(collection(anon(), 'routes')));
  await assertFails(setDoc(doc(asUser('alice'), 'routes/x'), { status: 'verified' }));
  await assertFails(setDoc(doc(asRole('editor'), 'routes/x'), { status: 'verified' }));
  await assertSucceeds(setDoc(doc(asRole('verifier'), 'routes/x'), { status: 'verified' }));
  await assertSucceeds(getDoc(doc(asRole('editor'), 'routes/u')));
});

test('events: public reads verified only; list must filter; only verifiers write', async () => {
  await assertSucceeds(getDoc(doc(anon(), 'events/v')));
  await assertFails(getDoc(doc(anon(), 'events/u')));
  await assertSucceeds(getDocs(query(collection(anon(), 'events'), where('status', '==', 'verified'))));
  await assertFails(getDocs(collection(anon(), 'events')));
  await assertFails(setDoc(doc(asUser('alice'), 'events/x'), { status: 'verified' }));
  await assertSucceeds(setDoc(doc(asRole('verifier'), 'events/x'), { status: 'verified' }));
});

// Test data only.
const suggestion = (uid, extra = {}) => ({
  uid, kind: 'correction', text: 'The opening hours on this page look wrong.',
  status: 'new', createdAt: serverTimestamp(), ...extra,
});

test('suggestions: signed-in users send well-formed ones, as themselves', async () => {
  const alice = asUser('alice');
  await assertSucceeds(setDoc(doc(alice, 'suggestions/s1'), suggestion('alice', {
    source: 'https://example.org/page', lang: 'gu', app: '1.0.0',
    target: { col: 'culture', id: 'v', title: 'T' },
  })));
  await assertFails(setDoc(doc(anon(), 'suggestions/s2'), suggestion('anon')));
  await assertFails(setDoc(doc(alice, 'suggestions/s3'), suggestion('bob')));
  await assertFails(setDoc(doc(alice, 'suggestions/s4'), suggestion('alice', { status: 'accepted' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s5'), suggestion('alice', { text: 'short' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s6'), suggestion('alice', { text: 'x'.repeat(2001) })));
  await assertFails(setDoc(doc(alice, 'suggestions/s7'), suggestion('alice', { source: 'http://example.org' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s8'), suggestion('alice', { kind: 'publish' })));
  // Structured details: allowed when well-formed, refused otherwise.
  await assertSucceeds(setDoc(doc(alice, 'suggestions/s9'), suggestion('alice', {
    name: 'Test place', region: 'kutch', place: 'Test village', basis: 'seen',
  })));
  await assertSucceeds(setDoc(doc(alice, 'suggestions/s10'), suggestion('alice', {
    kind: 'correction', issue: 'wrongInfo',
  })));
  await assertFails(setDoc(doc(alice, 'suggestions/s11'), suggestion('alice', { region: 'mumbai' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s12'), suggestion('alice', { issue: 'spam' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s13'), suggestion('alice', { name: 'x'.repeat(121) })));
  await assertFails(setDoc(doc(alice, 'suggestions/s14'), suggestion('alice', { basis: 'guess' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s15'), suggestion('alice', { phone: '123' })));
  await assertFails(setDoc(doc(alice, 'suggestions/s9'), suggestion('alice', { extra: 1 })));
  await assertFails(setDoc(doc(alice, 'suggestions/s10'), suggestion('alice', { createdAt: new Date(0) })));
  await assertFails(setDoc(doc(alice, 'suggestions/s11'), suggestion('alice', {
    target: { col: 'users', id: 'bob' },
  })));
});

test('suggestions: own ones are private; staff review; users cannot change status', async () => {
  const alice = asUser('alice');
  await assertSucceeds(setDoc(doc(alice, 'suggestions/s1'), suggestion('alice')));
  await assertSucceeds(getDoc(doc(alice, 'suggestions/s1')));
  await assertSucceeds(getDocs(query(collection(alice, 'suggestions'), where('uid', '==', 'alice'))));
  await assertFails(getDocs(collection(alice, 'suggestions')));
  await assertFails(getDoc(doc(asUser('bob'), 'suggestions/s1')));
  await assertFails(getDoc(doc(anon(), 'suggestions/s1')));
  await assertFails(updateDoc(doc(alice, 'suggestions/s1'), { status: 'done' }));

  const ed = asRole('editor');
  await assertSucceeds(getDocs(collection(ed, 'suggestions')));
  await assertSucceeds(updateDoc(doc(ed, 'suggestions/s1'), {
    status: 'accepted', reviewNote: 'Checking with the site office.',
    reviewedBy: EDITOR, reviewedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(doc(ed, 'suggestions/s1'), {
    status: 'done', reviewedBy: VERIFIER, reviewedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(doc(ed, 'suggestions/s1'), {
    text: 'changed', reviewedBy: EDITOR, reviewedAt: serverTimestamp(),
  }));
  await assertFails(deleteDoc(doc(ed, 'suggestions/s1')));
  await assertSucceeds(deleteDoc(doc(alice, 'suggestions/s1')));
});

// User profiles: profiles/{uid}. Test data only.
const profile = (extra = {}) => ({
  schema: 1, fullName: 'Test User', homeArea: 'gujarat', district: 'kutch',
  interests: ['crafts'], language: 'gu',
  acceptedTermsAt: serverTimestamp(), createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(), ...extra,
});

test('profiles: only the owner reads, writes or deletes', async () => {
  await assertSucceeds(setDoc(doc(asUser('alice'), 'profiles/alice'), profile()));
  await assertSucceeds(getDoc(doc(asUser('alice'), 'profiles/alice')));
  await assertFails(getDoc(doc(asUser('bob'), 'profiles/alice')));
  await assertFails(getDoc(doc(anon(), 'profiles/alice')));
  await assertFails(getDoc(doc(asRole('verifier'), 'profiles/alice')));
  await assertFails(setDoc(doc(asUser('bob'), 'profiles/alice'), profile()));
  await assertFails(getDocs(collection(asUser('alice'), 'profiles')));
  await assertFails(deleteDoc(doc(asUser('bob'), 'profiles/alice')));
  await assertSucceeds(deleteDoc(doc(asUser('alice'), 'profiles/alice')));
});

test('profiles: shape and values are checked', async () => {
  const db = asUser('alice');
  const ref = doc(db, 'profiles/alice');
  await assertFails(setDoc(ref, profile({ extra: 1 })));
  await assertFails(setDoc(ref, profile({ fullName: 'A' })));
  await assertFails(setDoc(ref, profile({ phone: 'call me' })));
  await assertFails(setDoc(ref, profile({ homeArea: 'moon' })));
  await assertFails(setDoc(ref, profile({ ageGroup: 'age5' })));
  await assertFails(setDoc(ref, profile({ language: 'fr' })));
  await assertFails(setDoc(ref, profile({ about: 'x'.repeat(201) })));
  await assertFails(setDoc(ref, profile({ createdAt: new Date(0) })));
  const noTerms = profile();
  delete noTerms.acceptedTermsAt;
  await assertFails(setDoc(ref, noTerms));
  await assertSucceeds(setDoc(ref, profile({
    phone: '+919800000000', city: 'Bhuj', ageGroup: 'age25to34', about: 'Hi',
  })));
});

test('profiles: updates keep the sign-up dates', async () => {
  const db = asUser('alice');
  const ref = doc(db, 'profiles/alice');
  await assertSucceeds(setDoc(ref, profile()));
  await assertSucceeds(updateDoc(ref, { city: 'Bhuj', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(ref, { city: 'Bhuj' })); // updatedAt not set
  await assertFails(updateDoc(ref, { createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(ref, { acceptedTermsAt: new Date(0), updatedAt: serverTimestamp() }));
});

test('music and food stalls: public reads verified only; only verifiers write', async () => {
  for (const col of ['singers', 'tracks', 'playlists', 'stalls']) {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), `${col}/v`), { status: 'verified' });
      await setDoc(doc(ctx.firestore(), `${col}/u`), { status: 'unverified' });
    });
    await assertSucceeds(getDoc(doc(anon(), `${col}/v`)));
    await assertFails(getDoc(doc(anon(), `${col}/u`)));
    await assertSucceeds(getDocs(query(collection(anon(), col), where('status', '==', 'verified'))));
    await assertFails(getDocs(collection(anon(), col)));
    await assertFails(setDoc(doc(asUser('alice'), `${col}/x`), { status: 'verified' }));
    await assertFails(setDoc(doc(asRole('editor'), `${col}/x`), { status: 'verified' }));
    await assertSucceeds(setDoc(doc(asRole('verifier'), `${col}/x`), { status: 'verified' }));
  }
});

test('dance practice can be backed up', async () => {
  await assertSucceeds(setDoc(doc(asUser('alice'), 'users/alice'), backup({ dance_progress_v1: '[]' })));
});

test('dishes tasted can be backed up', async () => {
  await assertSucceeds(setDoc(doc(asUser('alice'), 'users/alice'), backup({ food_progress_v1: '[]' })));
});

test('the literature shelf can be backed up', async () => {
  await assertSucceeds(setDoc(doc(asUser('alice'), 'users/alice'), backup({ literature_shelf_v1: '[]' })));
});

test('the music library can be backed up', async () => {
  await assertSucceeds(setDoc(doc(asUser('alice'), 'users/alice'), backup({ music_library_v1: '[]' })));
});

/* ---------- shop orders ---------- */
const buyerDb = (uid = 'buyer') => env.authenticatedContext(uid).firestore();
const staffDb = () => env.authenticatedContext('staff', { role: 'verifier', email: 'v@team.test' }).firestore();

async function seedShop() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const maker = { id: 'seller', title: { gu: 'કારીગર' }, kind: 'artisan' };
    await setDoc(doc(db, 'artisans/seller'), { status: 'verified', takesOrders: true, acceptsCod: true, shippingInr: 50 });
    await setDoc(doc(db, 'artisans/nocod'), { status: 'verified', takesOrders: true });
    await setDoc(doc(db, 'artisans/closed'), { status: 'verified', takesOrders: false, acceptsCod: true });
    await setDoc(doc(db, 'artisan_contacts/seller'), { consent: true, upi: 'maker@okbank' });
    await setDoc(doc(db, 'products/p1'), { status: 'verified', sellable: true, priceInr: 500, stock: 3, artisan: maker });
    await setDoc(doc(db, 'products/p2'), { status: 'verified', sellable: true, priceInr: 1200, artisan: maker });
    await setDoc(doc(db, 'products/pu'), { status: 'unverified', sellable: true, priceInr: 100, artisan: maker });
    await setDoc(doc(db, 'products/pn'), { status: 'verified', sellable: false, priceInr: 100, artisan: maker });
    await setDoc(doc(db, 'products/po'), { status: 'verified', sellable: true, priceInr: 300, artisan: { id: 'nocod', title: { gu: 'બીજા' } } });
    await setDoc(doc(db, 'products/pc'), { status: 'verified', sellable: true, priceInr: 300, artisan: { id: 'closed', title: { gu: 'બંધ' } } });
  });
}

const address = { name: 'Test Buyer', phone: '9876543210', line1: '12 Test Street', city: 'Testpur', state: 'Gujarat', pin: '380001' };
function order(over = {}) {
  const lines = over.lines || [
    { pid: 'p1', name: 'One', price: 500, qty: 2 },
    { pid: 'p2', name: 'Two', price: 1200, qty: 1 },
  ];
  const itemsTotal = lines.reduce((s, l) => s + l.price * l.qty, 0);
  return {
    uid: 'buyer', sellerId: 'seller', sellerName: 'કારીગર', lines, itemsTotal,
    shipping: 50, total: itemsTotal + 50, method: 'upi', status: 'placed',
    payment: 'pending', address, lang: 'gu',
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
    ...over,
  };
}
const place = (data, db = buyerDb()) => setDoc(doc(db, 'orders/o1'), data);

test('orders: a correct order by UPI or cash on delivery is accepted', async () => {
  await seedShop();
  await assertSucceeds(place(order()));
  await assertSucceeds(setDoc(doc(buyerDb(), 'orders/o2'), order({ method: 'cod', note: 'Gift wrap' })));
});

test('orders: prices, totals and delivery must match the published items', async () => {
  await seedShop();
  await assertFails(place(order({ lines: [{ pid: 'p1', name: 'One', price: 1, qty: 1 }] })));
  await assertFails(place(order({ total: 10 })));
  await assertFails(place(order({ itemsTotal: 2200, total: 2250, lines: [{ pid: 'p1', name: 'One', price: 500, qty: 2 }] })));
  await assertFails(place(order({ shipping: 0, total: 2200 })));
});

test('orders: only published items for sale, from this maker, in stock', async () => {
  await seedShop();
  await assertFails(place(order({ lines: [{ pid: 'p1', name: 'One', price: 500, qty: 4 }] })));
  await assertFails(place(order({ lines: [{ pid: 'pu', name: 'U', price: 100, qty: 1 }] })));
  await assertFails(place(order({ lines: [{ pid: 'pn', name: 'N', price: 100, qty: 1 }] })));
  await assertFails(place(order({ lines: [{ pid: 'po', name: 'O', price: 300, qty: 1 }] })));
  await assertFails(place(order({ lines: [{ pid: 'nope', name: 'X', price: 300, qty: 1 }] })));
  const six = Array.from({ length: 6 }, () => ({ pid: 'p2', name: 'Two', price: 1200, qty: 1 }));
  await assertFails(place(order({ lines: six })));
});

test('orders: the maker must take orders and accept the payment method', async () => {
  await seedShop();
  const other = (sellerId, pid, method) => order({
    sellerId, method, shipping: 0, total: 300, itemsTotal: 300,
    lines: [{ pid, name: 'O', price: 300, qty: 1 }],
  });
  await assertFails(place(other('nocod', 'po', 'cod')));
  await assertFails(place(other('nocod', 'po', 'upi'))); // no UPI ID recorded
  await assertFails(place(other('closed', 'pc', 'cod')));
  await assertFails(place(order({ method: 'razorpay' })));
});

test('orders: the buyer, status and address are checked', async () => {
  await seedShop();
  await assertFails(place(order({ uid: 'someone' })));
  await assertFails(place(order(), anon()));
  await assertFails(place(order({ status: 'shipped' })));
  await assertFails(place(order({ payment: 'paid' })));
  await assertFails(place(order({ address: { ...address, pin: '012345' } })));
  await assertFails(place(order({ address: { ...address, phone: '12345' } })));
  await assertFails(place(order({ extra: 1 })));
});

test('orders: only the buyer and the team can read an order', async () => {
  await seedShop();
  await place(order());
  await assertSucceeds(getDoc(doc(buyerDb(), 'orders/o1')));
  await assertSucceeds(getDocs(query(collection(buyerDb(), 'orders'), where('uid', '==', 'buyer'))));
  await assertFails(getDoc(doc(buyerDb('other'), 'orders/o1')));
  await assertFails(getDocs(collection(buyerDb(), 'orders')));
  await assertSucceeds(getDoc(doc(staffDb(), 'orders/o1')));
});

test('orders: the buyer can cancel before it is confirmed, and report a UPI payment', async () => {
  await seedShop();
  await place(order());
  const ref = doc(buyerDb(), 'orders/o1');
  await assertFails(updateDoc(ref, { payment: 'paid', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(ref, { payment: 'claimed', utr: 'x', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(ref, { payment: 'claimed', utr: '412345678901', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(ref, { status: 'shipped', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(ref, { status: 'cancelled', updatedAt: serverTimestamp() }));
  await assertFails(deleteDoc(ref));
});

test('orders: once confirmed, only the team moves it along', async () => {
  await seedShop();
  await place(order());
  const staff = doc(staffDb(), 'orders/o1');
  await assertFails(updateDoc(staff, { status: 'confirmed', updatedBy: 'someone@else', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(staff, { status: 'confirmed', payment: 'paid', updatedBy: 'v@team.test', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(staff, { total: 1, updatedBy: 'v@team.test', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(buyerDb(), 'orders/o1'), { status: 'cancelled', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(staff, { status: 'shipped', courier: 'India Post', tracking: 'EE123456789IN', updatedBy: 'v@team.test', updatedAt: serverTimestamp() }));
});
