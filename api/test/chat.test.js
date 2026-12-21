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

test('buildPublicTripsContext includes trip facts and excludes private data', () => {
  const context = buildPublicTripsContext([
    {
      id: 'trip_008',
      destinationName: 'Pulau Pahawang',
      category: 'pantai',
      date: new Date('2026-10-20T00:00:00Z'),
      endDate: new Date('2026-10-21T00:00:00Z'),
      duration: '2 Hari 1 Malam',
      price: 350000,
      capacity: 20,
      bookedSlots: 12,
      availableSlots: 8,
      meetingPoint: 'Pelabuhan Ketapang',
      organizerName: 'Lampung Adventure',
      rating: 4.8,
      facilities: ['Kapal PP', 'Snorkeling'],
      userEmail: 'should-not-appear@example.com',
    },
  ]);

  assert.match(context, /Pulau Pahawang/);
  assert.match(context, /350\.000/);
  assert.match(context, /tersedia 8 dari 20 slot/);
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
