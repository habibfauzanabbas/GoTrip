const { admin, getDb } = require('./_lib/firebaseAdmin');
const {
  applyCors,
  parseJsonBody,
  verifyMidtransSignature,
  isAmountMatching,
  computeNextBookingTransition,
} = require('./_lib/midtrans');
const {
  buildNotificationId,
  buildAdminNotificationPayload,
} = require('./_lib/notifications');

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

  const signatureKey =
    process.env.MIDTRANS_SIGNATURE_KEY || process.env.MIDTRANS_SERVER_KEY;
  if (!signatureKey) {
    return res.status(500).json({
      error: 'Konfigurasi signature key pembayaran belum diatur.',
    });
  }

  let body;
  try {
    body = parseJsonBody(req);
  } catch (err) {
    return res.status(400).json({ error: 'Payload JSON tidak valid.' });
  }

  const {
    order_id: orderId,
    status_code: statusCode,
    gross_amount: grossAmount,
    signature_key: receivedSignature,
    transaction_status: transactionStatus,
    payment_type: paymentType,
    transaction_id: transactionId,
  } = body;

  if (!orderId || !statusCode || !grossAmount || !receivedSignature) {
    return res.status(400).json({ error: 'Parameter notifikasi Midtrans tidak lengkap.' });
  }

  // a) Verifikasi signature SHA512 dengan timingSafeEqual
  const signatureValid = verifyMidtransSignature({
    orderId,
    statusCode,
    grossAmount,
    signatureKey,
    receivedSignature,
  });

  if (!signatureValid) {
    return res.status(401).json({ error: 'Signature tidak valid.' });
  }

  const db = getDb();

  try {
    const result = await db.runTransaction(async (tx) => {
      const bookingRef = db.collection('bookings').doc(String(orderId));
      const paidNotifId = buildNotificationId(orderId, 'PAYMENT_PAID');
      const paidNotifRef = db.collection('notifications').doc(paidNotifId);

      const [bookingSnap, paidNotifSnap] = await Promise.all([
        tx.get(bookingRef),
        tx.get(paidNotifRef),
      ]);

      // b) Pastikan booking ada (404) & gross_amount cocok (400)
      if (!bookingSnap.exists) {
        throw new HttpError(404, 'Booking tidak ditemukan.');
      }

      const booking = bookingSnap.data();
      if (!isAmountMatching(booking.totalPrice, grossAmount)) {
        throw new HttpError(400, 'Nominal gross_amount tidak sesuai dengan tagihan.');
      }

      // c, d, e) Pemetaan status, idempotensi, dan pelepasan slot satu kali
      const transition = computeNextBookingTransition(booking, body);
      if (transition.skip) {
        return {
          ok: true,
          idempotent: true,
          bookingId: String(orderId),
          paymentStatus: booking.paymentStatus,
        };
      }

      if (transition.releaseSlotsNow && booking.tripId) {
        const tripRef = db.collection('open_trips').doc(String(booking.tripId));
        const tripSnap = await tx.get(tripRef);
        if (tripSnap.exists) {
          const trip = tripSnap.data();
          const participants = Number(booking.participants ?? 0);
          tx.update(tripRef, {
            availableSlots: Number(trip.availableSlots ?? 0) + participants,
            bookedSlots: Math.max(0, Number(trip.bookedSlots ?? 0) - participants),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      }

      const updateFields = {
        paymentStatus: transition.paymentStatus,
        bookingStatus: transition.bookingStatus,
        slotReleased: transition.slotReleased,
        midtransTransactionStatus: String(transactionStatus || ''),
        paymentType: paymentType ? String(paymentType) : booking.paymentType || null,
        transactionId: transactionId ? String(transactionId) : booking.transactionId || null,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      };

      if (transition.becamePaid && !booking.paidAt) {
        updateFields.paidAt = admin.firestore.FieldValue.serverTimestamp();
      }

      tx.update(bookingRef, updateFields);

      // Buat notifikasi Admin saat pembayaran pertama kali menjadi PAID (anti-dobel)
      if (transition.becamePaid && !paidNotifSnap.exists) {
        const travelerName =
          booking.participantData?.[0]?.name || 'Traveler';
        const notifPayload = buildAdminNotificationPayload({
          type: 'PAYMENT_PAID',
          bookingId: String(orderId),
          travelerUid: booking.userId || '',
          travelerName,
          tripId: booking.tripId || '',
          tripName: booking.tripName || '',
          participants: booking.participants || 1,
          totalPrice: booking.totalPrice || 0,
          paymentStatus: 'PAID',
          paymentType: paymentType || booking.paymentType || null,
        });
        tx.set(paidNotifRef, {
          ...notifPayload,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      return {
        ok: true,
        idempotent: false,
        bookingId: String(orderId),
        paymentStatus: transition.paymentStatus,
        bookingStatus: transition.bookingStatus,
      };
    });

    return res.status(200).json(result);
  } catch (err) {
    if (err instanceof HttpError) {
      return res.status(err.status).json({ error: err.message });
    }
    console.error('Webhook error:', err);
    return res.status(500).json({ error: 'Kesalahan internal memproses webhook.' });
  }
};
