const test = require('node:test');
const assert = require('node:assert/strict');
const {
  MAX_MESSAGE_LENGTH,
  MAX_HISTORY_MESSAGES,
  sanitizeMessage,
  sanitizeHistory,
  buildPublicTripsContext,
  buildSystemInstruction,
  mapGeminiError,
} = require('../_lib/gemini');

test('sanitizeMessage validates empty, non-string, and overly long messages', () => {
  assert.equal(sanitizeMessage('').ok, false);
  assert.equal(sanitizeMessage('   ').ok, false);
  assert.equal(sanitizeMessage(123).ok, false);
  assert.equal(sanitizeMessage('a'.repeat(MAX_MESSAGE_LENGTH + 1)).ok, false);

  const valid = sanitizeMessage('  Berapa harga trip Pahawang?  ');
  assert.equal(valid.ok, true);
  assert.equal(valid.message, 'Berapa harga trip Pahawang?');
});

test('sanitizeHistory keeps only the latest messages and normalizes roles', () => {
  const many = Array.from({ length: 12 }, (_, idx) => ({
    role: idx % 2 === 0 ? 'user' : 'assistant',
    text: `pesan-${idx}`,
  }));
  many.push({ role: 'user', text: '   ' });

  const result = sanitizeHistory(many);
  assert.equal(result.length, MAX_HISTORY_MESSAGES);
  assert.equal(result[0].parts[0].text, 'pesan-4');
  assert.equal(result[1].role, 'model');
  assert.equal(result[result.length - 1].parts[0].text, 'pesan-11');
});

test('buildPublicTripsContext includes trip facts including Gunung Pesagi 2027 and excludes private data', () => {
  const context = buildPublicTripsContext([
    {
      id: 'trip_006',
      destinationName: 'Gunung Pesagi',
      category: 'gunung',
      date: new Date('2027-02-28T00:00:00Z'),
      endDate: new Date('2027-03-02T00:00:00Z'),
      duration: '3 Hari 2 Malam',
      price: 650000,
      capacity: 12,
      bookedSlots: 5,
      availableSlots: 7,
      meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
      organizerName: 'Lampung Adventure',
      rating: 4.9,
      facilities: ['Transportasi PP', 'Porter'],
      userEmail: 'should-not-appear@example.com',
    },
  ]);

  assert.match(context, /trip_006/);
  assert.match(context, /Gunung Pesagi/);
  assert.match(context, /2027-02-28/);
  assert.match(context, /650\.000/);
  assert.match(context, /tersedia 7 dari 12 slot/);
  assert.doesNotMatch(context, /should-not-appear/);

  const instruction = buildSystemInstruction(context);
  assert.match(instruction, /pertanyaan umum/i);
  assert.match(instruction, /HANYA berdasarkan data Firestore/i);
});

test('mapGeminiError returns clear Indonesian message for quota limit (429)', () => {
  const quotaErr = mapGeminiError(429);
  assert.equal(quotaErr.httpStatus, 429);
  assert.match(quotaErr.error, /kuota/i);

  const authErr = mapGeminiError(403);
  assert.equal(authErr.httpStatus, 502);
  assert.match(authErr.error, /GEMINI_API_KEY/);
});
