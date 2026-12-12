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
  deleteDoc, serverTimestamp,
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
  await assertFails(setDoc(doc(db, 'users/alice'), { ...backup(), schema: 2 }));
  await assertFails(setDoc(doc(db, 'users/alice'),
    { schema: 1, library: {}, updatedAt: new Date(0) }));
  await assertFails(getDocs(collection(db, 'users')));
});

test('events: public reads verified only; list must filter; only verifiers write', async () => {
  await assertSucceeds(getDoc(doc(anon(), 'events/v')));
  await assertFails(getDoc(doc(anon(), 'events/u')));
  await assertSucceeds(getDocs(query(collection(anon(), 'events'), where('status', '==', 'verified'))));
  await assertFails(getDocs(collection(anon(), 'events')));
  await assertFails(setDoc(doc(asUser('alice'), 'events/x'), { status: 'verified' }));
  await assertSucceeds(setDoc(doc(asRole('verifier'), 'events/x'), { status: 'verified' }));
});
