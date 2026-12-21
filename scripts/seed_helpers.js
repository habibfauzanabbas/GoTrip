/**
 * Helper murni untuk skrip seed Firestore agar perilaku preserve slot dan
 * penghitungan ulang bisa diuji dengan node:test.
 */

function buildOpenTripUpsertData(trip, { hasBookings = false, tripExists = false } = {}) {
  const payload = { ...trip };
  if (hasBookings && tripExists) {
    delete payload.capacity;
    delete payload.bookedSlots;
    delete payload.availableSlots;
  }
  return payload;
}

module.exports = {
  buildOpenTripUpsertData,
};
