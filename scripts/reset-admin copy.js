const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore } = require('firebase-admin/firestore');

initializeApp();

(async () => {
    const email = 'lampungadventure@gotrip.app';
    const password = process.env.NEW_ADMIN_PASSWORD;
    if (!password) throw new Error('Password baru belum diisi.');

    const snap = await getFirestore().collection('users').where('email', '==', email).get();
    if (snap.empty) throw new Error('Profil admin tidak ada. Mungkin file key dari project yang salah.');

    const uid = snap.docs[0].id;
    try {
        await getAuth().updateUser(uid, { email, password });
    } catch (e) {
        if (e.code !== 'auth/user-not-found') throw e;
        await getAuth().createUser({ uid, email, password });
    }
    console.log('BERHASIL! Silakan login pakai ' + email);
})().catch((e) => console.error(e.message));