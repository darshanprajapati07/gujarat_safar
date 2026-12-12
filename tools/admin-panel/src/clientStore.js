import {
  addDoc, collection, deleteDoc, doc, getDoc, getDocs, setDoc,
} from 'firebase/firestore';
import { db } from './fb.js';

export const clientStore = {
  async get(c, id) {
    const s = await getDoc(doc(db, c, id));
    return s.exists() ? s.data() : null;
  },
  async set(c, id, data) {
    await setDoc(doc(db, c, id), data);
  },
  async delete(c, id) {
    await deleteDoc(doc(db, c, id));
  },
  async list(c) {
    const s = await getDocs(collection(db, c));
    return s.docs.map((d) => ({ id: d.id, data: d.data() }));
  },
  async add(c, data) {
    await addDoc(collection(db, c), data);
  },
};