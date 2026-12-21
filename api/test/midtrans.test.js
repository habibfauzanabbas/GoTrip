const test = require('node:test');
const assert = require('node:assert/strict');
const {
  computeMidtransSignature,
  verifyMidtransSignature,
  isAmountMatching,
  mapMidtransStatus,
  computeNextBookingTransition,
} = require('../_lib/midtrans');

test('computeMidtransSignature and verifyMidtransSignature validate SHA512 correctly', () => {
  const orderId = 'GT-2026-00001';
  const statusCode = '200';
  const grossAmount = '275000.00';
  const secret = 'test-signature-secret';

  const validSig = computeMidtransSignature(orderId, statusCode, grossAmount, secret);
  assert.equal(validSig.length, 128);

  assert.equal(
    verifyMidtransSignature({
      orderId,
      statusCode,
      grossAmount,
      signatureKey: secret,
      receivedSignature: validSig,
    }),
    true
  );

  // Salah signature ditolak
  assert.equal(
    verifyMidtransSignature({
      orderId,
      statusCode,
      grossAmount,
      signatureKey: secret,
      receivedSignature: validSig.replace(/^./, validSig[0] === 'a' ? 'b' : 'a'),
    }),
    false
  );

  // Salah grossAmount ditolak
  assert.equal(
    verifyMidtransSignature({
      orderId,
      statusCode,
      grossAmount: '1000.00',
      signatureKey: secret,
      receivedSignature: validSig,
    }),
    false
  );
});

test('isAmountMatching verifies integer Rupiah against Midtrans decimal string', () => {
  assert.equal(isAmountMatching(275000, '275000.00'), true);
  assert.equal(isAmountMatching(275000, '275000'), true);
  assert.equal(isAmountMatching(275000, '275001.00'), false);
  assert.equal(isAmountMatching(275000, '275000.50'), false);
  assert.equal(isAmountMatching(275000, 'invalid'), false);
});

test('mapMidtransStatus maps all Midtrans states accurately', () => {
  assert.deepEqual(mapMidtransStatus('settlement'), {
    paymentStatus: 'PAID',
    bookingStatus: 'CONFIRMED',
    shouldReleaseSlot: false,
  });

  assert.deepEqual(mapMidtransStatus('capture', 'accept'), {
    paymentStatus: 'PAID',
    bookingStatus: 'CONFIRMED',
    shouldReleaseSlot: false,
  });

  assert.deepEqual(mapMidtransStatus('capture', 'challenge'), {
    paymentStatus: 'PENDING',
    bookingStatus: 'PENDING_PAYMENT',
    shouldReleaseSlot: false,
  });

  assert.deepEqual(mapMidtransStatus('pending'), {
    paymentStatus: 'PENDING',
    bookingStatus: 'PENDING_PAYMENT',
    shouldReleaseSlot: false,
  });

  assert.deepEqual(mapMidtransStatus('expire'), {
    paymentStatus: 'EXPIRED',
    bookingStatus: 'CANCELLED',
    shouldReleaseSlot: true,
  });

  assert.deepEqual(mapMidtransStatus('cancel'), {
    paymentStatus: 'CANCELLED',
    bookingStatus: 'CANCELLED',
    shouldReleaseSlot: true,
  });

  assert.deepEqual(mapMidtransStatus('deny'), {
    paymentStatus: 'CANCELLED',
    bookingStatus: 'CANCELLED',
    shouldReleaseSlot: true,
  });

  assert.deepEqual(mapMidtransStatus('failure'), {
    paymentStatus: 'FAILED',
    bookingStatus: 'CANCELLED',
    shouldReleaseSlot: true,
  });
});

test('computeNextBookingTransition prevents PAID regression and duplicate slot release', () => {
  // Status sudah PAID tidak boleh turun ke EXPIRED atau CANCELLED
  const paidBooking = {
    paymentStatus: 'PAID',
    bookingStatus: 'CONFIRMED',
    slotReleased: false,
  };
  const regressed = computeNextBookingTransition(paidBooking, {
    transaction_status: 'expire',
  });
  assert.equal(regressed.skip, true);
  assert.equal(regressed.releaseSlotsNow, false);

  // Expire pertama kali melepas slot
  const pendingBooking = {
    paymentStatus: 'PENDING',
    bookingStatus: 'PENDING_PAYMENT',
    slotReleased: false,
    midtransTransactionStatus: 'pending',
  };
  const firstExpire = computeNextBookingTransition(pendingBooking, {
    transaction_status: 'expire',
  });
  assert.equal(firstExpire.skip, false);
  assert.equal(firstExpire.paymentStatus, 'EXPIRED');
  assert.equal(firstExpire.releaseSlotsNow, true);
  assert.equal(firstExpire.slotReleased, true);

  // Webhook expire kedua kali (duplikat) tidak melepas slot lagi
  const alreadyExpiredBooking = {
    paymentStatus: 'EXPIRED',
    bookingStatus: 'CANCELLED',
    slotReleased: true,
    midtransTransactionStatus: 'expire',
  };
  const duplicateExpire = computeNextBookingTransition(alreadyExpiredBooking, {
    transaction_status: 'expire',
  });
  assert.equal(duplicateExpire.skip, true);
  assert.equal(duplicateExpire.releaseSlotsNow, false);
});
