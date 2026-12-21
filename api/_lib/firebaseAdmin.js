const admin = require('firebase-admin');

function parseServiceAccount(rawValue) {
  if (!rawValue || typeof rawValue !== 'string') {
    throw new Error('Environment variable FIREBASE_SERVICE_ACCOUNT belum diatur.');
  }

  let jsonText = rawValue.trim();
  if (!jsonText.startsWith('{')) {
    jsonText = Buffer.from(jsonText, 'base64').toString('utf8');
  }

  const parsed = JSON.parse(jsonText);
  if (parsed.private_key && typeof parsed.private_key === 'string') {
    parsed.private_key = parsed.private_key.replace(/\\n/g, '\n');
  }
  return parsed;
}

function getFirebaseApp() {
  if (admin.apps.length > 0) {
    return admin.app();
  }
  const serviceAccount = parseServiceAccount(process.env.FIREBASE_SERVICE_ACCOUNT);
  return admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
}

function getDb() {
  return getFirebaseApp().firestore();
}

function getAuth() {
  return getFirebaseApp().auth();
}

module.exports = {
  admin,
  getDb,
  getAuth,
};
