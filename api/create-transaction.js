const { admin, getDb, getAuth } = require('./_lib/firebaseAdmin');
const { applyCors, parseJsonBody } = require('./_lib/midtrans');
const { buildAdminNotificationPayload } = require('./_lib/notifications');

const MIDTRANS_SANDBOX_SNAP_URL =
  'https://app.sandbox.midtrans.com/snap/v1/transactions';
const BOOKING_EXPIRY_MINUTES = 30;

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

module.exports = async function handler(req, res) {
  if (applyCors(req, res)) return;

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Metode tidak diizinkan.' });
  }

  const serverKey = process.env.MIDTRANS_SERVER_KEY;
  if (!serverKey) {
    return res.status(500).json({
      error: 'Konfigurasi server pembayaran belum lengkap.',
    });
  }

  const authHeader = req.headers.authorization || '';
  const match = /^Bearer\s+(.+)$/i.exec(authHeader);
  if (!match) {
    return res.status(401).json({ error: 'Autentikasi diperlukan. Silakan login.' });
  }

  let decodedToken;
  try {
    decodedToken = await getAuth().verifyIdToken(match[1]);
  } catch (err) {
    return res.status(401).json({ error: 'Sesi login tidak valid atau kedaluwarsa.' });
  }

  let body;
  try {
    body = parseJsonBody(req);
  } catch (err) {
    return res.status(400).json({ error: 'Format payload JSON tidak valid.' });
  }

  const tripId = typeof body.tripId === 'string' ? body.tripId.trim() : '';
  const participants = body.participants;

  if (!tripId) {
    return res.status(400).json({ error: 'tripId wajib diisi.' });
  }
  if (!Number.isInteger(participants) || participants < 1) {
    return res.status(400).json({
      error: 'Jumlah peserta harus berupa bilangan bulat minimal 1.',
    });
  }

  const rawParticipants = Array.isArray(body.participantData)
    ? body.participantData
    : [];
  const participantData = rawParticipants.slice(0, participants).map((item) => ({
    name: String(item?.name || decodedToken.name || 'Traveler').trim(),
    phone: String(item?.phone || body.contactPhone || '').trim(),
    email: String(item?.email || body.contactEmail || decodedToken.email || '').trim(),
  }));

  while (participantData.length < participants) {
    participantData.push({
      name: String(decodedToken.name || `Peserta ${participantData.length + 1}`),
      phone: String(body.contactPhone || '').trim(),
      email: String(body.contactEmail || decodedToken.email || '').trim(),
    });
  }

  const db = getDb();
  const uid = decodedToken.uid;
  const year = new Date().getFullYear();

  let txResult;
  try {
    txResult = await db.runTransaction(async (tx) => {
      const tripRef = db.collection('open_trips').doc(tripId);
      const counterRef = db.collection('counters').doc(`bookings_${year}`);
      const userRef = db.collection('users').doc(uid);

      const [tripSnap, counterSnap, userSnap] = await Promise.all([
        tx.get(tripRef),
        tx.get(counterRef),
        tx.get(userRef),
      ]);

      if (!tripSnap.exists) {
        throw new HttpError(404, 'Open trip tidak ditemukan.');
      }

      const trip = tripSnap.data();
      if (trip.status && trip.status !== 'active') {
        throw new HttpError(400, 'Open trip saat ini tidak aktif.');
      }

      const availableSlots = Number(trip.availableSlots ?? 0);
      const bookedSlots = Number(trip.bookedSlots ?? 0);
      if (participants > availableSlots) {
        throw new HttpError(
          400,
          `Jumlah peserta (${participants}) melebihi sisa slot tersedia (${availableSlots}).`
        );
      }

      const pricePerPerson = Math.round(Number(trip.price ?? 0));
      if (!Number.isFinite(pricePerPerson) || pricePerPerson <= 0) {
        throw new HttpError(400, 'Harga open trip tidak valid.');
      }

      const totalPrice = pricePerPerson * participants;
      const nextCounter = (counterSnap.exists ? Number(counterSnap.data().lastNumber ?? 0) : 0) + 1;
      const bookingId = `GT-${year}-${String(nextCounter).padStart(5, '0')}`;
      const expiresAtDate = new Date(Date.now() + BOOKING_EXPIRY_MINUTES * 60 * 1000);
      const expiresAtTs = admin.firestore.Timestamp.fromDate(expiresAtDate);

      tx.set(
        counterRef,
        {
          lastNumber: nextCounter,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

      tx.update(tripRef, {
        availableSlots: availableSlots - participants,
        bookedSlots: bookedSlots + participants,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      const bookingRef = db.collection('bookings').doc(bookingId);
      const tripName = `Open Trip ${trip.destinationName || ''}`.trim();

      tx.set(bookingRef, {
        id: bookingId,
        userId: uid,
        tripId,
        destinationId: trip.destinationId || '',
        tripName,
        destinationName: trip.destinationName || '',
        organizerId: trip.organizerId || '',
        organizerName: trip.organizerName || '',
        tripDate: trip.date || admin.firestore.FieldValue.serverTimestamp(),
        duration: trip.duration || '',
        meetingPoint: trip.meetingPoint || '',
        participants,
        participantData,
        pricePerPerson,
        totalPrice,
        paymentMethod: 'MIDTRANS_SNAP',
        paymentType: null,
        paymentStatus: 'PENDING',
        bookingStatus: 'PENDING_PAYMENT',
        midtransTransactionStatus: 'pending',
        transactionId: null,
        redirectUrl: null,
        snapToken: null,
        slotReleased: false,
        qrCode: bookingId,
        imageUrl: trip.imageUrl || '',
        specialRequests: typeof body.specialRequests === 'string'
          ? body.specialRequests.trim()
          : '',
        expiresAt: expiresAtTs,
        paidAt: null,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      const userProfile = userSnap.exists ? userSnap.data() : {};
      return {
        bookingId,
        tripName,
        pricePerPerson,
        totalPrice,
        expiresAtIso: expiresAtDate.toISOString(),
        customerName:
          participantData[0]?.name || userProfile.name || decodedToken.name || 'Traveler',
        customerEmail:
          participantData[0]?.email || userProfile.email || decodedToken.email || 'traveler@gotrip.app',
        customerPhone:
          participantData[0]?.phone || userProfile.phone || '',
      };
    });
  } catch (err) {
    if (err instanceof HttpError) {
      return res.status(err.status).json({ error: err.message });
    }
    console.error('Transaction hold failed:', err);
    return res.status(500).json({ error: 'Gagal memproses reservasi di server.' });
  }

  // Panggil Midtrans Snap Sandbox
  try {
    const authToken = Buffer.from(`${serverKey}:`).toString('base64');
    const snapPayload = {
      transaction_details: {
        order_id: txResult.bookingId,
        gross_amount: txResult.totalPrice,
      },
      item_details: [
        {
          id: tripId,
          price: txResult.pricePerPerson,
          quantity: participants,
          name: txResult.tripName.slice(0, 50),
        },
      ],
      customer_details: {
        first_name: txResult.customerName.slice(0, 50),
        email: txResult.customerEmail,
        phone: txResult.customerPhone,
      },
      expiry: {
        unit: 'minutes',
        duration: BOOKING_EXPIRY_MINUTES,
      },
    };

    const snapResp = await fetch(MIDTRANS_SANDBOX_SNAP_URL, {
      method: 'POST',
      headers: {
        Accept: 'application/json',
        'Content-Type': 'application/json',
        Authorization: `Basic ${authToken}`,
      },
      body: JSON.stringify(snapPayload),
    });

    const snapJson = await snapResp.json();
    if (!snapResp.ok || !snapJson.redirect_url || !snapJson.token) {
      throw new Error(
        Array.isArray(snapJson?.error_messages)
          ? snapJson.error_messages.join(', ')
          : `Midtrans HTTP ${snapResp.status}`
      );
    }

    await db.collection('bookings').doc(txResult.bookingId).update({
      redirectUrl: snapJson.redirect_url,
      snapToken: snapJson.token,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Buat notifikasi Admin (ID deterministik agar tidak dobel jika retry)
    try {
      const notifPayload = buildAdminNotificationPayload({
        type: 'NEW_BOOKING',
        bookingId: txResult.bookingId,
        travelerUid: uid,
        travelerName: txResult.customerName,
        tripId,
        tripName: txResult.tripName,
        participants,
        totalPrice: txResult.totalPrice,
        paymentStatus: 'PENDING',
      });
      await db
        .collection('notifications')
        .doc(notifPayload.id)
        .create({
          ...notifPayload,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    } catch (notifErr) {
      // Abaikan ALREADY_EXISTS agar tidak duplikat; transaksi booking tetap berhasil
      if (notifErr?.code !== 6 && notifErr?.code !== 'already-exists') {
        console.error('Failed to create booking notification:', notifErr.message);
      }
    }

    return res.status(200).json({
      bookingId: txResult.bookingId,
      token: snapJson.token,
      redirectUrl: snapJson.redirect_url,
      expiresAt: txResult.expiresAtIso,
      totalPrice: txResult.totalPrice,
    });
  } catch (err) {
    console.error('Midtrans Snap error, rolling back slot:', err.message);

    // Rollback slot secara atomik jika Snap gagal
    try {
      await db.runTransaction(async (tx) => {
        const bookingRef = db.collection('bookings').doc(txResult.bookingId);
        const tripRef = db.collection('open_trips').doc(tripId);

        const [bookingSnap, tripSnap] = await Promise.all([
          tx.get(bookingRef),
          tx.get(tripRef),
        ]);

        if (!bookingSnap.exists) return;
        const bData = bookingSnap.data();
        if (bData.slotReleased !== true && tripSnap.exists) {
          const tData = tripSnap.data();
          tx.update(tripRef, {
            availableSlots: Number(tData.availableSlots ?? 0) + participants,
            bookedSlots: Math.max(0, Number(tData.bookedSlots ?? 0) - participants),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }

        tx.update(bookingRef, {
          paymentStatus: 'FAILED',
          bookingStatus: 'CANCELLED',
          midtransTransactionStatus: 'snap_failed',
          slotReleased: true,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      });
    } catch (rollbackErr) {
      console.error('Rollback failed:', rollbackErr);
    }

    return res.status(502).json({
      error: 'Gagal membuat transaksi pembayaran Midtrans. Slot telah dikembalikan.',
    });
  }
};
