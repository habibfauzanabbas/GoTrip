const { getDb, getAuth } = require('./_lib/firebaseAdmin');
const { applyCors, parseJsonBody } = require('./_lib/midtrans');
const {
  DEFAULT_GEMINI_MODEL,
  sanitizeMessage,
  sanitizeHistory,
  buildPublicTripsContext,
  buildSystemInstruction,
  mapGeminiError,
} = require('./_lib/gemini');

module.exports = async function handler(req, res) {
  if (applyCors(req, res)) return;

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Metode tidak diizinkan.' });
  }

  const apiKey = process.env.GEMINI_API_KEY;
  const model = (process.env.GEMINI_MODEL || DEFAULT_GEMINI_MODEL).trim();

  if (!apiKey) {
    return res.status(500).json({
      error: 'GEMINI_API_KEY belum diatur di server Vercel.',
    });
  }

  // Wajib verifikasi Firebase ID token
  const authHeader = req.headers.authorization || '';
  const match = /^Bearer\s+(.+)$/i.exec(authHeader);
  if (!match) {
    return res.status(401).json({
      error: 'Silakan login terlebih dahulu untuk menggunakan Asisten GoTrip.',
    });
  }

  try {
    await getAuth().verifyIdToken(match[1]);
  } catch (_) {
    return res.status(401).json({
      error: 'Sesi login tidak valid atau kedaluwarsa. Silakan login ulang.',
    });
  }

  let body;
  try {
    body = parseJsonBody(req);
  } catch (_) {
    return res.status(400).json({ error: 'Format payload JSON tidak valid.' });
  }

  const msgCheck = sanitizeMessage(body.message);
  if (!msgCheck.ok) {
    return res.status(400).json({ error: msgCheck.error });
  }

  const history = sanitizeHistory(body.history);

  // Ambil hanya data publik open_trips dari Firestore (tanpa data pribadi user)
  let trips = [];
  let tripsContext = 'Data open trip Firestore saat ini belum tersedia.';
  try {
    const db = getDb();
    const snapshot = await db
      .collection('open_trips')
      .where('status', '==', 'active')
      .get();

    trips = snapshot.docs.map((doc) => {
      const data = doc.data() || {};
      return {
        id: data.id || doc.id,
        destinationName: data.destinationName,
        category: data.category,
        date: data.date,
        endDate: data.endDate,
        duration: data.duration,
        price: data.price,
        capacity: data.capacity,
        bookedSlots: data.bookedSlots,
        availableSlots: data.availableSlots,
        meetingPoint: data.meetingPoint,
        organizerName: data.organizerName,
        rating: data.rating,
        facilities: data.facilities,
      };
    });
    trips.sort((a, b) => String(a.id).localeCompare(String(b.id)));
    console.log(`[api/chat] Loaded ${trips.length} active open_trips from Firestore.`);
    tripsContext = buildPublicTripsContext(trips);
  } catch (err) {
    console.error('Failed to read open_trips for chat context:', err.message);
    tripsContext = 'Data open trip Firestore sedang tidak dapat diakses. Jika user bertanya harga/jadwal/kuota GoTrip, katakan data sedang tidak tersedia.';
  }

  const systemInstruction = buildSystemInstruction(tripsContext);

  const contents = [
    ...history,
    { role: 'user', parts: [{ text: msgCheck.message }] },
  ];

  const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`;

  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 25000);

    const geminiResp = await fetch(geminiUrl, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: JSON.stringify({
        system_instruction: {
          parts: [{ text: systemInstruction }],
        },
        contents,
        generationConfig: {
          temperature: 0.4,
          maxOutputTokens: 1024,
        },
      }),
      signal: controller.signal,
    });

    clearTimeout(timeoutId);

    const data = await geminiResp.json().catch(() => ({}));
    if (!geminiResp.ok) {
      const mapped = mapGeminiError(
        geminiResp.status,
        geminiResp.status === 404 ? model : data?.error?.message
      );
      return res.status(mapped.httpStatus).json({ error: mapped.error });
    }

    const replyParts = data?.candidates?.[0]?.content?.parts || [];
    const replyText = replyParts
      .map((p) => (typeof p?.text === 'string' ? p.text : ''))
      .join('\n')
      .trim();

    if (!replyText) {
      return res.status(502).json({
        error: 'Gemini tidak mengembalikan jawaban. Coba ajukan ulang pertanyaanmu.',
      });
    }

    return res.status(200).json({
      reply: replyText,
      model,
      tripsCount: trips.length,
    });
  } catch (err) {
    if (err?.name === 'AbortError') {
      return res.status(504).json({
        error: 'Permintaan ke Gemini melewati batas waktu. Silakan coba lagi.',
      });
    }
    console.error('Gemini chat request failed:', err.message);
    return res.status(502).json({
      error: 'Gagal terhubung ke layanan Gemini. Periksa koneksi server.',
    });
  }
};
