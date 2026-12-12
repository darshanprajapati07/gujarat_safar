'use strict';

/** In-memory store, used by the tests. */
class MemoryStore {
  constructor() {
    this.cols = new Map();
    this.seq = 0;
  }
  _col(c) {
    if (!this.cols.has(c)) this.cols.set(c, new Map());
    return this.cols.get(c);
  }
  async get(c, id) {
    const d = this._col(c).get(id);
    return d ? structuredClone(d) : null;
  }
  async set(c, id, data) {
    this._col(c).set(id, structuredClone(data));
  }
  async delete(c, id) {
    this._col(c).delete(id);
  }
  async list(c) {
    return [...this._col(c)].map(([id, data]) => ({ id, data: structuredClone(data) }));
  }
  async add(c, data) {
    this._col(c).set(`auto${++this.seq}`, structuredClone(data));
  }
}

/** Firestore through the Admin SDK (bypasses the security rules). */
class FirestoreStore {
  constructor(db) {
    this.db = db;
  }
  async get(c, id) {
    const s = await this.db.collection(c).doc(id).get();
    return s.exists ? s.data() : null;
  }
  async set(c, id, data) {
    await this.db.collection(c).doc(id).set(data);
  }
  async delete(c, id) {
    await this.db.collection(c).doc(id).delete();
  }
  async list(c) {
    const s = await this.db.collection(c).get();
    return s.docs.map((d) => ({ id: d.id, data: d.data() }));
  }
  async add(c, data) {
    await this.db.collection(c).add(data);
  }
}

module.exports = { MemoryStore, FirestoreStore };