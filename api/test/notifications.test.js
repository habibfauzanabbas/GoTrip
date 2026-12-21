const test = require('node:test');
const assert = require('node:assert/strict');
const {
  buildNotificationId,
  buildAdminNotificationPayload,
} = require('../_lib/notifications');

test('buildNotificationId creates deterministic IDs to prevent duplicate notifications', () => {
  assert.equal(
    buildNotificationId('GT-2027-00001', 'NEW_BOOKING'),
    'GT-2027-00001_NEW_BOOKING'
  );
  assert.equal(
    buildNotificationId('GT-2027-00001', 'payment_paid'),
    'GT-2027-00001_PAYMENT_PAID'
  );
  assert.throws(() => buildNotificationId('', 'NEW_BOOKING'));
});

test('buildAdminNotificationPayload includes traveler, trip, participants, totalPrice, and status', () => {
  const payload = buildAdminNotificationPayload({
    type: 'PAYMENT_PAID',
    bookingId: 'GT-2027-00012',
    travelerUid: 'uid_abc',
    travelerName: 'Rani',
    tripId: 'trip_008',
    tripName: 'Open Trip Pulau Pahawang',
    participants: 3,
    totalPrice: 1050000,
    paymentStatus: 'PAID',
    paymentType: 'qris',
  });

  assert.equal(payload.id, 'GT-2027-00012_PAYMENT_PAID');
  assert.equal(payload.travelerName, 'Rani');
  assert.equal(payload.tripName, 'Open Trip Pulau Pahawang');
  assert.equal(payload.participants, 3);
  assert.equal(payload.totalPrice, 1050000);
  assert.equal(payload.paymentStatus, 'PAID');
  assert.equal(payload.isRead, false);
});
