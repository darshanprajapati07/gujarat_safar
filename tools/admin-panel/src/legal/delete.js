// Account deletion page (public/legal/delete-account.html). Google Play
// requires a web page where users can delete their account without the app.
// It removes the same things as Profile → Delete account in the app:
// the library backup (users/{uid}), the profile (profiles/{uid}), the user's
// suggestions, then the account.
import { initializeApp } from 'firebase/app';
import { getAuth, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import {
  getFirestore, doc, deleteDoc, collection, query, where, getDocs,
} from 'firebase/firestore';
import { firebaseConfig } from '../config.js';

const app = initializeApp(firebaseConfig, 'account-delete');
const auth = getAuth(app);
const db = getFirestore(app);

const $ = (id) => document.getElementById(id);

function show(kind, text) {
  const m = $('msg');
  m.className = `msg ${kind}`;
  m.textContent = text;
}

function friendly(code) {
  switch (code) {
    case 'auth/invalid-credential':
    case 'auth/wrong-password':
    case 'auth/user-not-found':
    case 'auth/invalid-email':
      return 'ઇમેઇલ કે પાસવર્ડ ખોટો છે. / Email or password is wrong.';
    case 'auth/too-many-requests':
      return 'ઘણા પ્રયત્નો થયા. થોડી વાર પછી ફરી પ્રયત્ન કરો. / Too many attempts. Try again later.';
    case 'auth/network-request-failed':
      return 'ઇન્ટરનેટ જોડાણ તપાસો. / Check your internet connection.';
    default:
      return `કંઈક ખોટું થયું (${code}). / Something went wrong (${code}).`;
  }
}

async function deleteEverything(user) {
  const uid = user.uid;
  await deleteDoc(doc(db, 'users', uid));
  await deleteDoc(doc(db, 'profiles', uid));
  try {
    const snap = await getDocs(
      query(collection(db, 'suggestions'), where('uid', '==', uid)),
    );
    for (const d of snap.docs) await deleteDoc(d.ref);
  } catch (e) {
    console.warn('Deleting suggestions failed', e);
  }
  await user.delete();
}

$('form').addEventListener('submit', async (ev) => {
  ev.preventDefault();
  const email = $('email').value.trim();
  const password = $('password').value;
  if (!$('confirm').checked) {
    show('err', 'કૃપા કરીને ખાતરી કરતું બોક્સ ટિક કરો. / Please tick the box to confirm.');
    return;
  }
  const btn = $('go');
  btn.disabled = true;
  show('', 'કાઢી રહ્યા છીએ… / Deleting…');
  try {
    const cred = await signInWithEmailAndPassword(auth, email, password);
    await deleteEverything(cred.user);
    $('form').classList.add('hidden');
    show('ok',
      'તમારું એકાઉન્ટ, પ્રોફાઇલ, બેકઅપ અને સૂચનો કાઢી નાખ્યાં છે. ફોનમાંની માહિતી એપ કાઢી નાખવાથી જશે. / '
      + 'Your account, profile, backup and suggestions have been deleted. Data on your phone is removed when you uninstall the app.');
  } catch (e) {
    show('err', friendly(e.code || 'unknown'));
    try { await signOut(auth); } catch (_) { /* ignore */ }
  } finally {
    $('password').value = '';
    btn.disabled = false;
  }
});
