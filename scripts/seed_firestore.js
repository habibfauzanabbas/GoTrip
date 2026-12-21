/**
 * Seed script untuk memindahkan 14 open trip ke Cloud Firestore (koleksi open_trips)
 * dan opsional membuat akun demo (Traveler, Organizer, Admin) via Firebase Admin SDK.
 *
 * Cara pakai:
 * 1) Set env FIREBASE_SERVICE_ACCOUNT (isi JSON service account)
 *    atau GOOGLE_APPLICATION_CREDENTIALS=path/to/serviceAccountKey.json
 * 2) Jalankan:
 *    node scripts/seed_firestore.js
 * 3) Opsional buat akun demo 3 peran (password lewat env DEMO_USER_PASSWORD):
 *    DEMO_USER_PASSWORD=PasswordDemo123! node scripts/seed_firestore.js --with-demo-users
 */
const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

function initAdmin() {
  if (admin.apps.length > 0) return admin.app();

  if (process.env.FIREBASE_SERVICE_ACCOUNT) {
    let raw = process.env.FIREBASE_SERVICE_ACCOUNT.trim();
    if (!raw.startsWith('{')) {
      raw = Buffer.from(raw, 'base64').toString('utf8');
    }
    const parsed = JSON.parse(raw);
    if (parsed.private_key) {
      parsed.private_key = parsed.private_key.replace(/\\n/g, '\n');
    }
    return admin.initializeApp({ credential: admin.credential.cert(parsed) });
  }

  if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    const keyPath = path.resolve(process.env.GOOGLE_APPLICATION_CREDENTIALS);
    const parsed = JSON.parse(fs.readFileSync(keyPath, 'utf8'));
    return admin.initializeApp({ credential: admin.credential.cert(parsed) });
  }

  throw new Error(
    'Set FIREBASE_SERVICE_ACCOUNT atau GOOGLE_APPLICATION_CREDENTIALS sebelum menjalankan seed.'
  );
}

const ts = (year, month, day) =>
  admin.firestore.Timestamp.fromDate(new Date(Date.UTC(year, month - 1, day, 0, 0, 0)));

const openTrips = [
  {
    id: 'trip_001',
    destinationId: 'dest_001',
    destinationName: 'Gunung Pesawaran',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 10, 18),
    endDate: ts(2026, 10, 19),
    duration: '2 Hari 1 Malam',
    price: 275000,
    capacity: 20,
    bookedSlots: 12,
    availableSlots: 8,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Tenda & Sleeping Bag', 'Makan 3x', 'Guide Profesional', 'Dokumentasi', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '06:00', activity: 'Kumpul di Meeting Point' },
          { time: '07:00', activity: 'Berangkat ke Basecamp' },
          { time: '08:30', activity: 'Mulai Pendakian' },
          { time: '12:00', activity: 'Makan Siang di Pos 2' },
          { time: '15:00', activity: 'Tiba di Puncak & Setup Camp' },
          { time: '17:30', activity: 'Sunset View' },
          { time: '19:00', activity: 'Makan Malam & Api Unggun' },
        ],
      },
      {
        'Hari 2': [
          { time: '04:30', activity: 'Sunrise Hunting' },
          { time: '06:00', activity: 'Sarapan' },
          { time: '07:30', activity: 'Packing & Turun Gunung' },
          { time: '11:00', activity: 'Tiba di Basecamp' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '14:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1080',
    status: 'active',
    rating: 4.6,
    reviewCount: 84,
    category: 'gunung',
    description: 'Pendakian Gunung Pesawaran dengan camping dan view Teluk Lampung.',
    createdAt: ts(2026, 8, 1),
  },
  {
    id: 'trip_002',
    destinationId: 'dest_002',
    destinationName: 'Gunung Ratai',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 10, 25),
    endDate: ts(2026, 10, 25),
    duration: '1 Hari',
    price: 175000,
    capacity: 25,
    bookedSlots: 18,
    availableSlots: 7,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Makan Siang', 'Snack Pendakian', 'Guide Profesional', 'Dokumentasi', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '05:00', activity: 'Kumpul di Meeting Point' },
          { time: '06:00', activity: 'Berangkat ke Basecamp' },
          { time: '07:00', activity: 'Mulai Pendakian' },
          { time: '10:00', activity: 'Tiba di Puncak & Foto-foto' },
          { time: '11:30', activity: 'Turun Gunung' },
          { time: '13:00', activity: 'Makan Siang' },
          { time: '14:30', activity: 'Perjalanan Pulang' },
          { time: '16:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=1080',
    status: 'active',
    rating: 4.5,
    reviewCount: 96,
    category: 'gunung',
    description: 'Day trip pendakian Gunung Ratai, cocok untuk pemula!',
    createdAt: ts(2026, 8, 5),
  },
  {
    id: 'trip_003',
    destinationId: 'dest_003',
    destinationName: 'Gunung Nirwana',
    organizerId: 'org_002',
    organizerName: 'Krakatau Explorer',
    date: ts(2026, 11, 1),
    endDate: ts(2026, 11, 2),
    duration: '2 Hari 1 Malam',
    price: 325000,
    capacity: 15,
    bookedSlots: 8,
    availableSlots: 7,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Tenda & Sleeping Bag', 'Makan 4x', 'Guide Lokal', 'Dokumentasi', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '05:00', activity: 'Kumpul di Meeting Point' },
          { time: '06:00', activity: 'Berangkat ke Basecamp' },
          { time: '08:00', activity: 'Mulai Pendakian' },
          { time: '12:00', activity: 'Makan Siang di Shelter' },
          { time: '15:00', activity: 'Tiba di Camp & Eksplorasi' },
          { time: '17:30', activity: 'Sunset View' },
          { time: '19:00', activity: 'Makan Malam' },
        ],
      },
      {
        'Hari 2': [
          { time: '04:00', activity: 'Summit Attack & Sunrise' },
          { time: '07:00', activity: 'Sarapan' },
          { time: '08:30', activity: 'Packing & Turun' },
          { time: '12:00', activity: 'Tiba di Basecamp' },
          { time: '13:00', activity: 'Makan Siang' },
          { time: '16:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1483728642387-6c3bdd6c93e5?w=1080',
    status: 'active',
    rating: 4.4,
    reviewCount: 62,
    category: 'gunung',
    description: 'Ekspedisi Gunung Nirwana, eksplorasi hutan tropis dan puncak perawan.',
    createdAt: ts(2026, 8, 10),
  },
  {
    id: 'trip_004',
    destinationId: 'dest_004',
    destinationName: 'Gunung Seribu',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 11, 8),
    endDate: ts(2026, 11, 9),
    duration: '2 Hari 1 Malam',
    price: 300000,
    capacity: 18,
    bookedSlots: 14,
    availableSlots: 4,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Tenda & Sleeping Bag', 'Makan 4x', 'Guide Profesional', 'Dokumentasi Drone', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '05:00', activity: 'Kumpul di Meeting Point' },
          { time: '06:00', activity: 'Berangkat ke Lampung Barat' },
          { time: '10:00', activity: 'Mulai Pendakian' },
          { time: '12:00', activity: 'Makan Siang di Pos' },
          { time: '15:00', activity: 'Setup Camp' },
          { time: '17:00', activity: 'Sunset di Bukit Seribu' },
          { time: '19:00', activity: 'Makan Malam' },
        ],
      },
      {
        'Hari 2': [
          { time: '04:30', activity: 'Sunrise Hunting' },
          { time: '06:00', activity: 'Sarapan & Kopi Lampung' },
          { time: '07:30', activity: 'Turun Gunung' },
          { time: '10:00', activity: 'Tiba di Basecamp' },
          { time: '11:00', activity: 'Makan Siang' },
          { time: '15:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=1080',
    status: 'active',
    rating: 4.7,
    reviewCount: 73,
    category: 'gunung',
    description: 'Pendakian Gunung Seribu — sunset terbaik & kopi Lampung Barat.',
    createdAt: ts(2026, 8, 15),
  },
  {
    id: 'trip_005',
    destinationId: 'dest_005',
    destinationName: 'Gunung Rajabasa',
    organizerId: 'org_002',
    organizerName: 'Krakatau Explorer',
    date: ts(2026, 11, 15),
    endDate: ts(2026, 11, 16),
    duration: '2 Hari 1 Malam',
    price: 400000,
    capacity: 15,
    bookedSlots: 11,
    availableSlots: 4,
    meetingPoint: 'Dermaga Canti, Kalianda',
    facilities: ['Transportasi PP', 'Tenda & Sleeping Bag', 'Makan 4x', 'Guide Profesional', 'Dokumentasi Drone', 'Life Jacket', 'P3K Lengkap'],
    itinerary: [
      {
        'Hari 1': [
          { time: '06:00', activity: 'Kumpul di Meeting Point' },
          { time: '07:00', activity: 'Mulai Pendakian' },
          { time: '10:00', activity: 'Pos 2 — Air Terjun' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '14:00', activity: 'Summit Attack' },
          { time: '16:00', activity: 'Puncak & Danau Kawah' },
          { time: '17:30', activity: 'Turun ke Camp' },
          { time: '19:00', activity: 'Makan Malam' },
        ],
      },
      {
        'Hari 2': [
          { time: '05:00', activity: 'Sunrise di Puncak' },
          { time: '07:00', activity: 'Sarapan' },
          { time: '08:00', activity: 'Pemandian Air Panas' },
          { time: '10:00', activity: 'Turun Gunung' },
          { time: '13:00', activity: 'Tiba di Basecamp' },
          { time: '14:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1465056836041-7f43ac27dcb5?w=1080',
    status: 'active',
    rating: 4.8,
    reviewCount: 110,
    category: 'gunung',
    description: 'Ekspedisi Gunung Rajabasa — danau kawah, air panas, dan view Krakatau.',
    createdAt: ts(2026, 8, 20),
  },
  {
    id: 'trip_006',
    destinationId: 'dest_006',
    destinationName: 'Gunung Pesagi',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 11, 22),
    endDate: ts(2026, 11, 24),
    duration: '3 Hari 2 Malam',
    price: 650000,
    capacity: 12,
    bookedSlots: 5,
    availableSlots: 7,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Tenda & Sleeping Bag', 'Makan 6x', 'Porter', 'Guide Profesional', 'Dokumentasi Drone', 'P3K Lengkap'],
    itinerary: [
      {
        'Hari 1': [
          { time: '04:00', activity: 'Kumpul di Meeting Point' },
          { time: '05:00', activity: 'Berangkat ke Lampung Barat' },
          { time: '10:00', activity: 'Tiba di Basecamp & Registrasi' },
          { time: '11:00', activity: 'Mulai Pendakian' },
          { time: '12:30', activity: 'Makan Siang di Pos 1' },
          { time: '16:00', activity: 'Setup Camp Pos 2' },
          { time: '19:00', activity: 'Makan Malam' },
        ],
      },
      {
        'Hari 2': [
          { time: '03:00', activity: 'Summit Attack' },
          { time: '06:00', activity: 'Puncak Pesagi & Sunrise' },
          { time: '08:00', activity: 'Turun ke Camp & Sarapan' },
          { time: '10:00', activity: 'Explore Hutan Montane' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '14:00', activity: 'Turun ke Pos 1' },
          { time: '19:00', activity: 'Makan Malam & Api Unggun' },
        ],
      },
      {
        'Hari 3': [
          { time: '06:00', activity: 'Sarapan' },
          { time: '07:00', activity: 'Turun ke Basecamp' },
          { time: '10:00', activity: 'Tiba di Basecamp & Bersih-bersih' },
          { time: '11:00', activity: 'Makan Siang' },
          { time: '12:00', activity: 'Perjalanan Pulang' },
          { time: '17:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=1080',
    status: 'active',
    rating: 4.9,
    reviewCount: 58,
    category: 'gunung',
    description: 'Ekspedisi 3 hari ke Gunung Pesagi — Atap Lampung, lautan awan menakjubkan.',
    createdAt: ts(2026, 8, 25),
  },
  {
    id: 'trip_007',
    destinationId: 'dest_007',
    destinationName: 'Gunung Tanggamus',
    organizerId: 'org_002',
    organizerName: 'Krakatau Explorer',
    date: ts(2026, 11, 29),
    endDate: ts(2026, 11, 30),
    duration: '2 Hari 1 Malam',
    price: 350000,
    capacity: 16,
    bookedSlots: 7,
    availableSlots: 9,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Tenda & Sleeping Bag', 'Makan 4x', 'Guide Lokal', 'Dokumentasi', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '05:00', activity: 'Kumpul di Meeting Point' },
          { time: '06:00', activity: 'Berangkat ke Tanggamus' },
          { time: '09:00', activity: 'Mulai Pendakian' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '15:00', activity: 'Setup Camp' },
          { time: '16:00', activity: 'Eksplorasi Air Terjun' },
          { time: '19:00', activity: 'Makan Malam' },
        ],
      },
      {
        'Hari 2': [
          { time: '04:00', activity: 'Summit Attack & Sunrise' },
          { time: '07:00', activity: 'Sarapan' },
          { time: '08:00', activity: 'Pemandian Air Panas Alami' },
          { time: '10:00', activity: 'Turun Gunung' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '16:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1516655855035-d5215bcb5604?w=1080',
    status: 'active',
    rating: 4.6,
    reviewCount: 71,
    category: 'gunung',
    description: 'Pendakian Gunung Tanggamus — air terjun, air panas, dan sunrise epik.',
    createdAt: ts(2026, 9, 1),
  },
  {
    id: 'trip_008',
    destinationId: 'dest_008',
    destinationName: 'Pulau Pahawang',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 10, 20),
    endDate: ts(2026, 10, 21),
    duration: '2 Hari 1 Malam',
    price: 350000,
    capacity: 20,
    bookedSlots: 12,
    availableSlots: 8,
    meetingPoint: 'Pelabuhan Ketapang, Bandar Lampung',
    facilities: ['Transportasi PP', 'Kapal Penyeberangan', 'Homestay', 'Makan 3x', 'Snorkeling Equipment', 'Dokumentasi Drone', 'Guide Lokal', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '06:00', activity: 'Kumpul di Meeting Point' },
          { time: '07:00', activity: 'Berangkat menuju Dermaga' },
          { time: '08:30', activity: 'Penyeberangan ke Pulau Pahawang' },
          { time: '10:00', activity: 'Tiba di Pahawang & Check-in' },
          { time: '11:00', activity: 'Snorkeling Spot 1 — Taman Nemo' },
          { time: '12:30', activity: 'Makan Siang' },
          { time: '14:00', activity: 'Snorkeling Spot 2 — Karang Berwarna' },
          { time: '16:00', activity: 'Free Time & Explore Pantai' },
          { time: '18:00', activity: 'Sunset View' },
          { time: '19:00', activity: 'Makan Malam & Bakar Ikan' },
        ],
      },
      {
        'Hari 2': [
          { time: '06:00', activity: 'Sunrise & Sarapan' },
          { time: '08:00', activity: 'Snorkeling Spot 3 — Pahawang Kecil' },
          { time: '10:00', activity: 'Dokumentasi Drone' },
          { time: '11:00', activity: 'Check-out & Persiapan Pulang' },
          { time: '12:00', activity: 'Penyeberangan Kembali' },
          { time: '14:00', activity: 'Tiba di Meeting Point' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1080',
    status: 'active',
    rating: 4.8,
    reviewCount: 128,
    category: 'pantai',
    description: 'Open Trip snorkeling dan explore Pulau Pahawang. 3 spot snorkeling terbaik!',
    createdAt: ts(2026, 8, 1),
  },
  {
    id: 'trip_009',
    destinationId: 'dest_009',
    destinationName: 'Pulau Tegal Mas',
    organizerId: 'org_002',
    organizerName: 'Krakatau Explorer',
    date: ts(2026, 10, 28),
    endDate: ts(2026, 10, 28),
    duration: '1 Hari',
    price: 185000,
    capacity: 25,
    bookedSlots: 13,
    availableSlots: 12,
    meetingPoint: 'Pelabuhan Ketapang, Bandar Lampung',
    facilities: ['Kapal PP', 'Tiket Masuk', 'Makan Siang', 'Snorkeling Equipment', 'Guide', 'Dokumentasi'],
    itinerary: [
      {
        'Hari 1': [
          { time: '07:00', activity: 'Kumpul di Pelabuhan Ketapang' },
          { time: '08:00', activity: 'Penyeberangan ke Tegal Mas' },
          { time: '09:00', activity: 'Tiba & Explore Pantai' },
          { time: '10:00', activity: 'Snorkeling' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '13:00', activity: 'Foto di Gazebo Laut' },
          { time: '14:30', activity: 'Free Time & Berenang' },
          { time: '16:00', activity: 'Persiapan Pulang' },
          { time: '17:00', activity: 'Penyeberangan Kembali' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=1080',
    status: 'active',
    rating: 4.5,
    reviewCount: 92,
    category: 'pantai',
    description: 'Day trip ke Pulau Tegal Mas, "Bali-nya Lampung" dengan gazebo laut ikonik.',
    createdAt: ts(2026, 8, 5),
  },
  {
    id: 'trip_010',
    destinationId: 'dest_010',
    destinationName: 'Pulau Mahitam',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 11, 2),
    endDate: ts(2026, 11, 2),
    duration: '1 Hari',
    price: 200000,
    capacity: 15,
    bookedSlots: 6,
    availableSlots: 9,
    meetingPoint: 'Pelabuhan Ketapang, Bandar Lampung',
    facilities: ['Kapal PP', 'Tiket Masuk', 'Makan Siang', 'Snorkeling Equipment', 'Guide Lokal', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '07:00', activity: 'Kumpul di Pelabuhan Ketapang' },
          { time: '08:00', activity: 'Penyeberangan ke Pulau Mahitam' },
          { time: '09:30', activity: 'Tiba & Explore Pantai' },
          { time: '10:30', activity: 'Snorkeling' },
          { time: '12:00', activity: 'Makan Siang BBQ' },
          { time: '13:30', activity: 'Free Time & Berenang' },
          { time: '15:00', activity: 'Foto-foto & Explore' },
          { time: '16:00', activity: 'Penyeberangan Kembali' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=1080',
    status: 'active',
    rating: 4.4,
    reviewCount: 45,
    category: 'pantai',
    description: 'Day trip ke Pulau Mahitam, surga tersembunyi dengan terumbu karang utuh.',
    createdAt: ts(2026, 8, 10),
  },
  {
    id: 'trip_011',
    destinationId: 'dest_011',
    destinationName: 'Pantai Mutun',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 11, 9),
    endDate: ts(2026, 11, 9),
    duration: '1 Hari',
    price: 120000,
    capacity: 30,
    bookedSlots: 15,
    availableSlots: 15,
    meetingPoint: 'Pantai Mutun, Pesawaran',
    facilities: ['Tiket Masuk', 'Perahu ke Pulau Tangkil', 'Makan Siang', 'Banana Boat', 'Snorkeling Equipment', 'Guide'],
    itinerary: [
      {
        'Hari 1': [
          { time: '08:00', activity: 'Kumpul di Pantai Mutun' },
          { time: '09:00', activity: 'Water Sport — Banana Boat' },
          { time: '10:30', activity: 'Penyeberangan ke Pulau Tangkil' },
          { time: '11:00', activity: 'Snorkeling di Pulau Tangkil' },
          { time: '12:30', activity: 'Makan Siang Seafood' },
          { time: '14:00', activity: 'Free Time & Berenang' },
          { time: '15:30', activity: 'Kembali ke Pantai Mutun' },
          { time: '16:00', activity: 'Selesai' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=1080',
    status: 'active',
    rating: 4.3,
    reviewCount: 87,
    category: 'pantai',
    description: 'Water sport dan snorkeling seru di Pantai Mutun & Pulau Tangkil.',
    createdAt: ts(2026, 8, 15),
  },
  {
    id: 'trip_012',
    destinationId: 'dest_012',
    destinationName: 'Pantai Sari Ringgung',
    organizerId: 'org_002',
    organizerName: 'Krakatau Explorer',
    date: ts(2026, 11, 16),
    endDate: ts(2026, 11, 16),
    duration: '1 Hari',
    price: 150000,
    capacity: 25,
    bookedSlots: 10,
    availableSlots: 15,
    meetingPoint: 'Terminal Rajabasa, Bandar Lampung',
    facilities: ['Transportasi PP', 'Tiket Masuk', 'Makan Siang', 'Guide', 'Dokumentasi', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '07:00', activity: 'Kumpul di Meeting Point' },
          { time: '08:00', activity: 'Berangkat ke Sari Ringgung' },
          { time: '09:30', activity: 'Tiba & Explore Jembatan Kayu' },
          { time: '10:30', activity: 'Pulau Pasir (saat surut)' },
          { time: '12:00', activity: 'Makan Siang' },
          { time: '13:30', activity: 'Berenang & Foto-foto' },
          { time: '15:30', activity: 'Sunset View' },
          { time: '17:00', activity: 'Perjalanan Pulang' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1471922694854-ff1b63b20054?w=1080',
    status: 'active',
    rating: 4.6,
    reviewCount: 105,
    category: 'pantai',
    description: 'Day trip Pantai Sari Ringgung — jembatan kayu ikonik & Pulau Pasir.',
    createdAt: ts(2026, 8, 20),
  },
  {
    id: 'trip_013',
    destinationId: 'dest_013',
    destinationName: 'Pantai Ketapang',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2026, 11, 23),
    endDate: ts(2026, 11, 23),
    duration: '1 Hari',
    price: 100000,
    capacity: 30,
    bookedSlots: 8,
    availableSlots: 22,
    meetingPoint: 'Pelabuhan Ketapang, Bandar Lampung',
    facilities: ['Tiket Masuk', 'Makan Siang Seafood', 'Guide', 'Dokumentasi', 'P3K'],
    itinerary: [
      {
        'Hari 1': [
          { time: '08:00', activity: 'Kumpul di Pelabuhan Ketapang' },
          { time: '09:00', activity: 'Explore Pantai Ketapang' },
          { time: '10:30', activity: 'Bermain Air & Foto-foto' },
          { time: '12:00', activity: 'Makan Siang Seafood' },
          { time: '13:30', activity: 'Free Time' },
          { time: '15:30', activity: 'Sunset View' },
          { time: '16:30', activity: 'Selesai' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1468413253725-0d5181091126?w=1080',
    status: 'active',
    rating: 4.3,
    reviewCount: 68,
    category: 'pantai',
    description: 'Day trip santai di Pantai Ketapang dengan seafood dan sunset.',
    createdAt: ts(2026, 8, 25),
  },
  {
    id: 'trip_014',
    destinationId: 'dest_014',
    destinationName: 'Pulau Mutun',
    organizerId: 'org_002',
    organizerName: 'Krakatau Explorer',
    date: ts(2026, 11, 30),
    endDate: ts(2026, 11, 30),
    duration: '1 Hari',
    price: 175000,
    capacity: 20,
    bookedSlots: 9,
    availableSlots: 11,
    meetingPoint: 'Pantai Mutun, Pesawaran',
    facilities: ['Perahu PP', 'Tiket Masuk', 'Makan Siang', 'Snorkeling Equipment', 'Guide', 'Dokumentasi'],
    itinerary: [
      {
        'Hari 1': [
          { time: '08:00', activity: 'Kumpul di Pantai Mutun' },
          { time: '08:30', activity: 'Penyeberangan ke Pulau Mutun' },
          { time: '09:00', activity: 'Tiba & Explore Pantai' },
          { time: '10:00', activity: 'Snorkeling' },
          { time: '12:00', activity: 'Makan Siang BBQ' },
          { time: '13:30', activity: 'Free Time & Berenang' },
          { time: '15:00', activity: 'Foto-foto' },
          { time: '16:00', activity: 'Penyeberangan Kembali' },
        ],
      },
    ],
    imageUrl: 'https://images.unsplash.com/photo-1578637387939-43c525550085?w=1080',
    status: 'active',
    rating: 4.5,
    reviewCount: 53,
    category: 'pantai',
    description: 'Day trip ke Pulau Mutun — snorkeling dan pantai privat.',
    createdAt: ts(2026, 9, 1),
  },
];

async function seedDemoUsers(app) {
  const password = process.env.DEMO_USER_PASSWORD;
  if (!password || password.length < 6) {
    throw new Error('DEMO_USER_PASSWORD (min 6 karakter) wajib diset untuk --with-demo-users.');
  }

  const auth = app.auth();
  const db = app.firestore();

  const demoAccounts = [
    {
      email: 'demo@gotrip.app',
      displayName: 'Traveler Demo',
      phone: '081234567890',
      role: 'USER',
      organizerId: null,
    },
    {
      email: 'lampungadventure@gotrip.app',
      displayName: 'Lampung Adventure',
      phone: '081200000001',
      role: 'ORGANIZER',
      organizerId: 'org_001',
    },
    {
      email: 'admin@gotrip.app',
      displayName: 'GoTrip Admin',
      phone: '081200000000',
      role: 'ADMIN',
      organizerId: null,
    },
  ];

  for (const acc of demoAccounts) {
    let userRecord;
    try {
      userRecord = await auth.getUserByEmail(acc.email);
      await auth.updateUser(userRecord.uid, {
        displayName: acc.displayName,
        password,
      });
    } catch (e) {
      if (e.code === 'auth/user-not-found') {
        userRecord = await auth.createUser({
          email: acc.email,
          password,
          displayName: acc.displayName,
        });
      } else {
        throw e;
      }
    }

    await db.collection('users').doc(userRecord.uid).set(
      {
        id: userRecord.uid,
        name: acc.displayName,
        email: acc.email,
        phone: acc.phone,
        role: acc.role,
        organizerId: acc.organizerId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true }
    );
    console.log(`Akun ${acc.role} siap: ${acc.email} (uid=${userRecord.uid})`);
  }
}

async function main() {
  const app = initAdmin();
  const db = app.firestore();

  const batch = db.batch();
  for (const trip of openTrips) {
    const ref = db.collection('open_trips').doc(trip.id);
    batch.set(ref, trip, { merge: true });
  }
  await batch.commit();
  console.log(`Berhasil seed ${openTrips.length} open trips ke koleksi open_trips.`);

  if (process.argv.includes('--with-demo-users')) {
    await seedDemoUsers(app);
  }
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('Seed gagal:', err.message);
    process.exit(1);
  });
