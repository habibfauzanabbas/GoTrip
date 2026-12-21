const crypto = require('crypto');

function applyCors(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    res.status(204).end();
    return true;
  }
  return false;
}

function parseJsonBody(req) {
  if (!req || req.body == null) return {};
  if (typeof req.body === 'object' && !Buffer.isBuffer(req.body)) {
    return req.body;
  }
  const text = Buffer.isBuffer(req.body) ? req.body.toString('utf8') : String(req.body);
  if (!text.trim()) return {};
  return JSON.parse(text);
}

function computeMidtransSignature(orderId, statusCode, grossAmount, signatureKey) {
  const payload = `${String(orderId ?? '')}${String(statusCode ?? '')}${String(grossAmount ?? '')}${String(signatureKey ?? '')}`;
  return crypto.createHash('sha512').update(payload).digest('hex');
}

function verifyMidtransSignature({
  orderId,
  statusCode,
  grossAmount,
  signatureKey,
  receivedSignature,
}) {
  if (!signatureKey || !receivedSignature) return false;
  if (typeof receivedSignature !== 'string') return false;

  const expected = computeMidtransSignature(orderId, statusCode, grossAmount, signatureKey);
  const normalizedReceived = receivedSignature.trim().toLowerCase();

  if (expected.length !== normalizedReceived.length) return false;

  const expectedBuf = Buffer.from(expected, 'utf8');
  const receivedBuf = Buffer.from(normalizedReceived, 'utf8');
  return crypto.timingSafeEqual(expectedBuf, receivedBuf);
}

function isAmountMatching(storedTotalPrice, midtransGrossAmount) {
  const stored = Number(storedTotalPrice);
  const incoming = Number(midtransGrossAmount);
  if (!Number.isFinite(stored) || !Number.isFinite(incoming)) return false;
  if (stored <= 0 || incoming <= 0) return false;
  return Math.abs(stored - incoming) < 0.001;
}

function mapMidtransStatus(transactionStatus, fraudStatus) {
  const status = String(transactionStatus ?? '').toLowerCase();
  const fraud = String(fraudStatus ?? '').toLowerCase();

  switch (status) {
    case 'settlement':
      return {
        paymentStatus: 'PAID',
        bookingStatus: 'CONFIRMED',
        shouldReleaseSlot: false,
      };
    case 'capture':
      if (!fraud || fraud === 'accept') {
        return {
          paymentStatus: 'PAID',
          bookingStatus: 'CONFIRMED',
          shouldReleaseSlot: false,
        };
      }
      if (fraud === 'challenge') {
        return {
          paymentStatus: 'PENDING',
          bookingStatus: 'PENDING_PAYMENT',
          shouldReleaseSlot: false,
        };
      }
      return {
        paymentStatus: 'CANCELLED',
        bookingStatus: 'CANCELLED',
        shouldReleaseSlot: true,
      };
    case 'pending':
      return {
        paymentStatus: 'PENDING',
        bookingStatus: 'PENDING_PAYMENT',
        shouldReleaseSlot: false,
      };
    case 'expire':
      return {
        paymentStatus: 'EXPIRED',
        bookingStatus: 'CANCELLED',
        shouldReleaseSlot: true,
      };
    case 'cancel':
    case 'deny':
      return {
        paymentStatus: 'CANCELLED',
        bookingStatus: 'CANCELLED',
        shouldReleaseSlot: true,
      };
    case 'failure':
      return {
        paymentStatus: 'FAILED',
        bookingStatus: 'CANCELLED',
        shouldReleaseSlot: true,
      };
    default:
      return null;
  }
}

function computeNextBookingTransition(currentBooking, notificationPayload) {
  const currentPaymentStatus = String(currentBooking?.paymentStatus ?? '').toUpperCase();

  // Idempotent guard: status tidak boleh mundur dari PAID / REFUND_REQUESTED / REFUNDED
  if (
    currentPaymentStatus === 'PAID' ||
    currentPaymentStatus === 'REFUND_REQUESTED' ||
    currentPaymentStatus === 'REFUNDED'
  ) {
    return {
      skip: true,
      reason: 'already_final_paid',
      releaseSlotsNow: false,
    };
  }

  const mapped = mapMidtransStatus(
    notificationPayload?.transaction_status,
    notificationPayload?.fraud_status
  );

  if (!mapped) {
    return {
      skip: true,
      reason: 'unsupported_status',
      releaseSlotsNow: false,
    };
  }

  const alreadyReleased = currentBooking?.slotReleased === true;
  const releaseSlotsNow = mapped.shouldReleaseSlot && !alreadyReleased;
  const nextSlotReleased = alreadyReleased || mapped.shouldReleaseSlot;

  // Hindari penulisan ulang jika status dan flag sudah persis sama
  if (
    currentPaymentStatus === mapped.paymentStatus &&
    currentBooking?.bookingStatus === mapped.bookingStatus &&
    currentBooking?.midtransTransactionStatus === notificationPayload?.transaction_status &&
    !releaseSlotsNow
  ) {
    return {
      skip: true,
      reason: 'already_applied',
      releaseSlotsNow: false,
    };
  }

  return {
    skip: false,
    paymentStatus: mapped.paymentStatus,
    bookingStatus: mapped.bookingStatus,
    slotReleased: nextSlotReleased,
    releaseSlotsNow,
    becamePaid: mapped.paymentStatus === 'PAID',
  };
}

module.exports = {
  applyCors,
  parseJsonBody,
  computeMidtransSignature,
  verifyMidtransSignature,
  isAmountMatching,
  mapMidtransStatus,
  computeNextBookingTransition,
};
