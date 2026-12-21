const MAX_MESSAGE_LENGTH = 1000;
const MAX_HISTORY_MESSAGES = 8;
const MAX_HISTORY_ITEM_LENGTH = 1000;
const DEFAULT_GEMINI_MODEL = 'gemini-3.8-flash';

function sanitizeMessage(raw) {
  if (typeof raw !== 'string') {
    return { ok: false, error: 'Pesan harus berupa teks.' };
  }
  const trimmed = raw.trim();
  if (!trimmed) {
    return { ok: false, error: 'Pesan tidak boleh kosong.' };
  }
  if (trimmed.length > MAX_MESSAGE_LENGTH) {
    return {
      ok: false,
      error: `Pesan terlalu panjang (maksimal ${MAX_MESSAGE_LENGTH} karakter).`,
    };
  }
  return { ok: true, message: trimmed };
}

function sanitizeHistory(rawHistory) {
  if (!Array.isArray(rawHistory)) return [];
  return rawHistory
    .map((item) => {
      if (!item || typeof item !== 'object') return null;
      const role = item.role === 'model' || item.role === 'assistant'
        ? 'model'
        : 'user';
      const text = typeof item.text === 'string'
        ? item.text.trim().slice(0, MAX_HISTORY_ITEM_LENGTH)
        : '';
      if (!text) return null;
      return { role, parts: [{ text }] };
    })
    .filter(Boolean)
    .slice(-MAX_HISTORY_MESSAGES);
}

function formatDateValue(value) {
  if (!value) return 'tidak tersedia';
  if (typeof value.toDate === 'function') {
    return value.toDate().toISOString().slice(0, 10);
  }
  if (value instanceof Date) {
    return value.toISOString().slice(0, 10);
  }
  return String(value).slice(0, 10);
}

/**
 * Mengambil hanya field publik dari open_trips (tanpa data pribadi user).
 */
function buildPublicTripsContext(trips) {
  if (!Array.isArray(trips) || trips.length === 0) {
    return 'Data open trip Firestore saat ini kosong.';
  }

  return trips.map((t) => {
    const facilities = Array.isArray(t.facilities)
      ? t.facilities.join(', ')
      : '';
    return [
      `- ID: ${t.id || '-'} | Nama: ${t.destinationName || '-'} | Kategori: ${t.category || '-'}`,
      `  Tanggal: ${formatDateValue(t.date)} s/d ${formatDateValue(t.endDate)} (${t.duration || '-'})`,
      `  Harga: Rp${Number(t.price ?? 0).toLocaleString('id-ID')}/orang`,
      `  Kuota: tersedia ${t.availableSlots ?? 0} dari ${t.capacity ?? 0} slot (terisi ${t.bookedSlots ?? 0})`,
      `  Meeting point: ${t.meetingPoint || '-'} | Organizer: ${t.organizerName || '-'} | Rating: ${t.rating ?? '-'}`,
      `  Fasilitas: ${facilities || '-'}`,
    ].join('\n');
  }).join('\n');
}

function buildSystemInstruction(tripsContext) {
  return [
    'Kamu adalah Asisten GoTrip, asisten AI yang ramah, jelas, dan membantu.',
    '',
    'Aturan utama:',
    '1. Kamu BOLEH menjawab pertanyaan umum apa saja (pengetahuan umum, tips perjalanan, teknologi, belajar, dll.), tidak hanya soal GoTrip.',
    '2. Balas selalu dalam bahasa yang sama dengan pesan pengguna (Indonesia jika pengguna berbahasa Indonesia, Inggris jika berbahasa Inggris, dst.).',
    '3. KHUSUS untuk pertanyaan tentang GoTrip (nama paket, harga, jadwal/tanggal, kuota/sisa slot, meeting point, fasilitas, organizer, atau rating):',
    '   - Jawab HANYA berdasarkan data Firestore di bawah ini.',
    '   - JANGAN mengarang harga, tanggal, kuota, fasilitas, atau promo yang tidak tertulis di data.',
    '   - Jika data yang ditanyakan tidak ada di daftar di bawah, katakan dengan jujur bahwa kamu tidak mengetahui / datanya belum tersedia di GoTrip.',
    '4. Alur booking resmi GoTrip: pilih Open Trip -> isi jumlah & data peserta -> tekan "Bayar Sekarang" -> selesaikan pembayaran di Midtrans Snap (Sandbox) -> tunggu konfirmasi server (status PAID) -> buka E-Ticket QR di menu My Trip.',
    '5. Jangan pernah meminta atau menebak data pribadi pengguna seperti password, nomor kartu, email, atau nomor HP.',
    '',
    'Data publik Open Trip GoTrip dari Firestore:',
    tripsContext,
  ].join('\n');
}

function mapGeminiError(status, rawMessage) {
  if (status === 429) {
    return {
      httpStatus: 429,
      error: 'Kuota gratis Gemini sedang habis atau terlalu banyak permintaan. Coba lagi beberapa saat lagi.',
    };
  }
  if (status === 401 || status === 403) {
    return {
      httpStatus: 502,
      error: 'Konfigurasi GEMINI_API_KEY di server tidak valid atau ditolak.',
    };
  }
  if (status === 404) {
    return {
      httpStatus: 502,
      error: `Model Gemini (${rawMessage || 'GEMINI_MODEL'}) tidak ditemukan. Periksa env GEMINI_MODEL di Vercel.`,
    };
  }
  return {
    httpStatus: 502,
    error: 'Maaf, Asisten GoTrip sedang mengalami kendala saat menghubungi Gemini. Coba lagi sebentar.',
  };
}

module.exports = {
  MAX_MESSAGE_LENGTH,
  MAX_HISTORY_MESSAGES,
  DEFAULT_GEMINI_MODEL,
  sanitizeMessage,
  sanitizeHistory,
  buildPublicTripsContext,
  buildSystemInstruction,
  mapGeminiError,
};
