const test = require('node:test');
const assert = require('node:assert/strict');
const { buildOpenTripUpsertData } = require('../../scripts/seed_helpers');

test('buildOpenTripUpsertData keeps slot fields for new trip or trip without bookings', () => {
  const sampleTrip = {
    id: 'trip_001',
    destinationName: 'Gunung Pesawaran',
    capacity: 20,
    bookedSlots: 12,
    availableSlots: 8,
    price: 275000,
  };

  const payloadNew = buildOpenTripUpsertData(sampleTrip, {
    hasBookings: false,
    tripExists: false,
  });
  assert.equal(payloadNew.capacity, 20);
  assert.equal(payloadNew.bookedSlots, 12);
  assert.equal(payloadNew.availableSlots, 8);

  const payloadExistingNoBookings = buildOpenTripUpsertData(sampleTrip, {
    hasBookings: false,
    tripExists: true,
  });
  assert.equal(payloadExistingNoBookings.capacity, 20);
  assert.equal(payloadExistingNoBookings.availableSlots, 8);
});

test('buildOpenTripUpsertData preserves slots when existing trip already has bookings', () => {
  const sampleTrip = {
    id: 'trip_001',
    destinationName: 'Gunung Pesawaran',
    capacity: 20,
    bookedSlots: 12,
    availableSlots: 8,
    price: 275000,
  };

  const payload = buildOpenTripUpsertData(sampleTrip, {
    hasBookings: true,
    tripExists: true,
  });

  assert.equal(payload.destinationName, 'Gunung Pesawaran');
  assert.equal(payload.price, 275000);
  assert.equal('capacity' in payload, false);
  assert.equal('bookedSlots' in payload, false);
  assert.equal('availableSlots' in payload, false);
});
