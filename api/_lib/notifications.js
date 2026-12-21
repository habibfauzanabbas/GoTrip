/**
 * Helper murni untuk membentuk ID dan payload dokumen Admin notifications.
 * Menggunakan ID deterministik (<bookingId>_<type>) agar tidak terjadi duplikasi
 * jika Midtrans mengirim webhook berulang atau request di-retry.
 */

function buildNotificationId(bookingId, type) {
  const cleanId = String(bookingId || '').trim();
  const cleanType = String(type || '').trim().toUpperCase();
  if (!cleanId || !cleanType) {
    throw new Error('bookingId dan type wajib diisi untuk membuat ID notifikasi.');
  }
  return `${cleanId}_${cleanType}`;
}

function buildAdminNotificationPayload({
  type,
  bookingId,
  travelerUid,
  travelerName,
  tripId,
  tripName,
  participants,
  totalPrice,
  paymentStatus,
  paymentType = null,
}) {
  const normalizedType = String(type || '').trim().toUpperCase();
  const id = buildNotificationId(bookingId, normalizedType);
  const cleanTravelerName = String(travelerName || 'Traveler').trim() || 'Traveler';
  const cleanTripName = String(tripName || 'Open Trip').trim() || 'Open Trip';
  const cleanParticipants = Math.max(1, Number(participants || 1));
  const cleanTotal = Math.max(0, Math.round(Number(totalPrice || 0)));
  const cleanStatus = String(paymentStatus || 'PENDING').trim().toUpperCase();

  return {
    id,
    type: normalizedType,
    bookingId: String(bookingId || '').trim(),
    travelerUid: String(travelerUid || '').trim(),
    travelerName: cleanTravelerName,
    tripId: String(tripId || '').trim(),
    tripName: cleanTripName,
    participants: cleanParticipants,
    totalPrice: cleanTotal,
    paymentStatus: cleanStatus,
    paymentType: paymentType ? String(paymentType) : null,
    isRead: false,
    readAt: null,
  };
}

module.exports = {
  buildNotificationId,
  buildAdminNotificationPayload,
};
