'use strict';

const { FirestoreStore } = require('./stores');

/** Connects with Application Default Credentials (or the emulator). */
function connect(project, bucketName) {
  const admin = require('firebase-admin');
  const bucket = bucketName || `${project}.firebasestorage.app`;
  admin.initializeApp({ projectId: project, storageBucket: bucket });
  const db = admin.firestore();
  db.settings({ ignoreUndefinedProperties: true });
  const emu = process.env.FIRESTORE_EMULATOR_HOST;
  return {
    store: new FirestoreStore(db),
    bucket: () => admin.storage().bucket(),
    auth: () => admin.auth(),
    describe: emu
      ? `Target: project "${project}" on the EMULATOR at ${emu}`
      : `Target: project "${project}" (LIVE Firebase)`,
  };
}

module.exports = { connect };