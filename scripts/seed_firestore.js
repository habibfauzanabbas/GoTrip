/**
 * Seed script untuk memindahkan destinations, open_trips (jadwal 2027), dan reviews
 * ke Cloud Firestore (project gotrip-ffebf), serta membuat 3 akun demo
 * (USER, ORGANIZER, ADMIN) via Firebase Admin SDK.
 *
 * Cara pakai:
 * 1) Simpan file JSON Service Account di LUAR repo Git.
 * 2) Jalankan di PowerShell:
 *    npm install
 *    $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\luar-repo\serviceAccountKey.json"
 *    $env:DEMO_USER_PASSWORD="PasswordAmanAnda123!"
 *    node scripts/seed_firestore.js
 */
const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');
const { buildOpenTripUpsertData } = require('./seed_helpers');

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

const destinations = [
  {
    id: 'dest_001',
    name: 'Gunung Pesawaran',
    description:
      'Gunung Pesawaran menawarkan jalur pendakian yang menantang dengan pemandangan alam tropis yang luar biasa. Terletak di Kabupaten Pesawaran, dari puncaknya kamu bisa melihat panorama Teluk Lampung yang memukau, barisan Bukit Barisan, dan hamparan rimba tropis yang asri.',
    location: 'Pesawaran, Lampung',
    latitude: -5.45,
    longitude: 105.08,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1080',
      'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=1080',
      'https://images.unsplash.com/photo-1486870591958-9b9d0d1dda99?w=1080',
      'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1080',
    ],
    facilities: ['Trekking Puncak', 'Camping Ground', 'Fotografi Landscape', 'Bird Watching', 'Sumber Mata Air'],
    rating: 4.6,
    reviewCount: 84,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_002',
    name: 'Gunung Ratai',
    description:
      'Gunung Ratai dengan ketinggian 539 mdpl di Pesawaran terkenal dengan jalur pendakian yang relatif ramah bagi pemula. Dari puncaknya menghadirkan pemandangan mempesona ke arah Teluk Lampung, kebun kopi robusta, hingga panorama Selat Sunda saat cuaca cerah.',
    location: 'Pesawaran, Lampung',
    latitude: -5.572,
    longitude: 105.185,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1448375240586-882707db888b?w=1080',
      'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=1080',
      'https://images.unsplash.com/photo-1510312305653-8ed496efae75?w=1080',
      'https://images.unsplash.com/photo-1500534623283-312aade485b7?w=1080',
    ],
    facilities: ['Trekking Ringan', 'Sunrise Viewpoint', 'Camping', 'Spot Foto Instagramable', 'Perkebunan Kopi'],
    rating: 4.5,
    reviewCount: 96,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_003',
    name: 'Gunung Nirwana',
    description:
      'Gunung Nirwana di Tanggamus menyajikan keasrian alam pegunungan yang sangat tenang dan damai. Jalurnya melewati rimba hutan tropis lebat dengan sungai bebatuan jernih dan air terjun alami bertingkat yang menyejukkan jiwa.',
    location: 'Tanggamus, Lampung',
    latitude: -5.42,
    longitude: 104.65,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1483728642387-6c3bdd6c93e5?w=1080',
      'https://images.unsplash.com/photo-1432405972618-c60b0225b8f9?w=1080',
      'https://images.unsplash.com/photo-1502082553048-f009c37129b9?w=1080',
      'https://images.unsplash.com/photo-1473448912268-2022ce9509d8?w=1080',
    ],
    facilities: ['Trekking Alami', 'Air Terjun Bertingkat', 'Camping Rimba', 'Sungai Jernih', 'Fotografi Alam'],
    rating: 4.4,
    reviewCount: 62,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1483728642387-6c3bdd6c93e5?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_004',
    name: 'Gunung Seribu',
    description:
      'Gunung Seribu di Lampung Barat memiliki deretan bukit hijau bergelombang seperti seribu bukit teletubbies. Padang rumput savana berpadu dengan perkebunan kopi rakyat, menghasilkan sunset dan sunrise yang menawan.',
    location: 'Lampung Barat, Lampung',
    latitude: -5.12,
    longitude: 104.35,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=1080',
      'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1080',
      'https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=1080',
      'https://images.unsplash.com/photo-1454496522488-7a8e488e8606?w=1080',
    ],
    facilities: ['Trekking Savana', 'Camping Ground', 'Spot Sunrise & Sunset', 'Kebun Kopi Robusta', 'Fotografi Drone'],
    rating: 4.7,
    reviewCount: 73,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_005',
    name: 'Gunung Rajabasa',
    description:
      'Gunung berapi megah berketinggian 1.281 mdpl di Kalianda Lampung Selatan yang berdiri langsung di tepi laut. Menawarkan danau kawah alami di puncaknya, sumber air panas belerang Simpur, dan pemandangan spektakuler ke arah Selat Sunda dan Gunung Anak Krakatau.',
    location: 'Lampung Selatan, Lampung',
    latitude: -5.77,
    longitude: 105.63,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1465056836041-7f43ac27dcb5?w=1080',
      'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=1080',
      'https://images.unsplash.com/photo-1444464666168-49d633b86797?w=1080',
      'https://images.unsplash.com/photo-1542332213-9b5a5a3fad35?w=1080',
    ],
    facilities: ['Trekking Gunung Api', 'Danau Kawah Purba', 'Pemandian Air Panas', 'View Selat Sunda', 'Camping Puncak'],
    rating: 4.8,
    reviewCount: 110,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1465056836041-7f43ac27dcb5?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_006',
    name: 'Gunung Pesagi',
    description:
      'Puncak tertinggi di Provinsi Lampung dengan ketinggian 2.262 mdpl, dijuluki sebagai "Atap Lampung". Menghadirkan fenomena samudera awan putih bergulung di pagi hari, hutan lumut purba montane, dan pemandangan lepas ke Danau Ranau.',
    location: 'Lampung Barat, Lampung',
    latitude: -5.06,
    longitude: 104.15,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=1080',
      'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?w=1080',
      'https://images.unsplash.com/photo-1527004013197-933c4bb611b3?w=1080',
      'https://images.unsplash.com/photo-1533240332313-0db49b459ad6?w=1080',
    ],
    facilities: ['Trekking Ekstrem', 'Samudera Awan', 'Hutan Lumut Montane', 'Camping Puncak', 'Pemandangan Danau Ranau'],
    rating: 4.9,
    reviewCount: 58,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_007',
    name: 'Gunung Tanggamus',
    description:
      'Gunung kerucut berapi dengan ketinggian 2.102 mdpl di Kabupaten Tanggamus. Terkenal dengan hutan lumut lembab yang eksotis, pakis raksasa, padang rumput berkabut di puncak, serta pemandangan anggun ke Teluk Semangka.',
    location: 'Tanggamus, Lampung',
    latitude: -5.38,
    longitude: 104.72,
    category: 'gunung',
    images: [
      'https://images.unsplash.com/photo-1516655855035-d5215bcb5604?w=1080',
      'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1080',
      'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=1080',
      'https://images.unsplash.com/photo-1518457607834-6e8d80c183c5?w=1080',
    ],
    facilities: ['Trekking Hutan Lumut', 'Camping Ground', 'Air Terjun Lereng', 'View Teluk Semangka', 'Fotografi'],
    rating: 4.6,
    reviewCount: 71,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1516655855035-d5215bcb5604?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_008',
    name: 'Pulau Pahawang',
    description:
      'Surga wisata bahari Teluk Lampung yang terkenal di kancah nasional. Menawarkan pengalaman snorkeling kelas dunia bersama koloni ikan badut (Nemo), terumbu karang warna-warni, fenomena Pasir Timbul di tengah laut, dan villa terapung di atas air toska.',
    location: 'Pesawaran, Lampung',
    latitude: -5.668,
    longitude: 105.218,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1080',
      'https://images.unsplash.com/photo-1544551763-77ef2d0cfc6c?w=1080',
      'https://images.unsplash.com/photo-1544551763-8dd44758c2dd?w=1080',
      'https://images.unsplash.com/photo-1518509562904-e7ef99cdcc86?w=1080',
    ],
    facilities: ['Snorkeling Nemo', 'Pasir Timbul', 'Villa Terapung', 'Diving', 'Perahu Klotok Wisata'],
    rating: 4.8,
    reviewCount: 128,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_009',
    name: 'Pulau Tegal Mas',
    description:
      'Dikenal luas sebagai "Bali-nya Lampung", Pulau Tegal Mas menghadirkan cottage etnik terapung bergaya Lombok di atas laguna laut tenang, kano transparan, gazebo laut, dan pantai berpasir putih bersih dengan air toska jernih.',
    location: 'Pesawaran, Lampung',
    latitude: -5.5845,
    longitude: 105.1732,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=1080',
      'https://images.unsplash.com/photo-1499793983690-e29da59ef1c2?w=1080',
      'https://images.unsplash.com/photo-1515238152791-8216bfdf89a7?w=1080',
      'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=1080',
    ],
    facilities: ['Cottage Terapung Etnik', 'Kano Transparan', 'Gazebo Laut', 'Snorkeling Coral Garden', 'Pantai Pasir Putih'],
    rating: 4.7,
    reviewCount: 92,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_010',
    name: 'Pulau Mahitam',
    description:
      'Pulau eksotis yang terkenal dengan fenomena Pasir Timbul (Sand Spit) alami yang menghubungkan daratan dengan pulau saat air laut surut, memungkinkan wisatawan berjalan kaki melintasi laut menuju mercusuar pulau.',
    location: 'Pesawaran, Lampung',
    latitude: -5.61,
    longitude: 105.19,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=1080',
      'https://images.unsplash.com/photo-1505881502353-a1986add3762?w=1080',
      'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=1080',
      'https://images.unsplash.com/photo-1504681869696-d977211a5f4c?w=1080',
    ],
    facilities: ['Jalur Pasir Timbul', 'Menara Mercusuar', 'Pantai Alami', 'Snorkeling Karang', 'Camping Tepi Pantai'],
    rating: 4.5,
    reviewCount: 45,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_011',
    name: 'Pantai Mutun',
    description:
      'Pantai rekreasi populer dengan hamparan pasir putih landai dan deretan pohon kelapa yang teduh. Tersedia aneka wahana water sport seperti banana boat dan sewa perahu penyeberangan ke Pulau Tangkil.',
    location: 'Pesawaran, Lampung',
    latitude: -5.5604,
    longitude: 105.2475,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=1080',
      'https://images.unsplash.com/photo-1473116763249-2faaef81ccda?w=1080',
      'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1080',
      'https://images.unsplash.com/photo-1509233725247-49e657c54213?w=1080',
    ],
    facilities: ['Banana Boat & Donut Boat', 'Perahu ke Pulau Tangkil', 'Restoran Seafood Tepi Laut', 'Gazebo Teduh', 'Berenang Pantai'],
    rating: 4.4,
    reviewCount: 87,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_012',
    name: 'Pantai Sari Ringgung',
    description:
      'Kawasan pantai bahari terpadu dengan ikon jembatan kayu panjang yang menjorok ke laut, fenomena Pasir Timbul di tengah laut, Masjid Terapung Al-Aminah, dan pemandangan sunset terbaik di Teluk Lampung.',
    location: 'Pesawaran, Lampung',
    latitude: -5.55,
    longitude: 105.21,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1471922694854-ff1b63b20054?w=1080',
      'https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=1080',
      'https://images.unsplash.com/photo-1520483601560-389dff434fdf?w=1080',
      'https://images.unsplash.com/photo-1528127269322-539801943592?w=1080',
    ],
    facilities: ['Jembatan Dermaga Kayu', 'Pasir Timbul Ringgung', 'Masjid Terapung Al-Aminah', 'Sunset Viewpoint', 'Restoran Apung'],
    rating: 4.6,
    reviewCount: 105,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1471922694854-ff1b63b20054?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_013',
    name: 'Pantai Ketapang',
    description:
      'Kawasan dermaga pantai utama penyeberangan menuju kepulauan Teluk Lampung (Pahawang, Kelagian, Mahitam). Dipenuhi deretan perahu kayu tradisional jukung, sentra kuliner seafood bakar segar, dan panorama teluk berlatar perbukitan.',
    location: 'Pesawaran, Lampung',
    latitude: -5.53,
    longitude: 105.26,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1468413253725-0d5181091126?w=1080',
      'https://images.unsplash.com/photo-1512100356356-de1b84283e18?w=1080',
      'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=1080',
      'https://images.unsplash.com/photo-1559827291-72ee739d0d9a?w=1080',
    ],
    facilities: ['Dermaga Kapal Jukung', 'Sentra Ikan Bakar', 'Spot Sunset Pesisir', 'Sewa Perahu Klotok', 'Area Parkir Luas'],
    rating: 4.3,
    reviewCount: 68,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1468413253725-0d5181091126?w=1600',
    createdAt: ts(2026, 1, 1),
  },
  {
    id: 'dest_014',
    name: 'Pulau Mutun',
    description:
      'Pulau kecil eksotis berjarak 800 meter dari Pantai Mutun (dikenal juga Pulau Tangkil) dengan pasir putih bersih, air laut toska tenang, pepohonan rindang penyejuk pantai, dan spot snorkeling terumbu karang dangkal.',
    location: 'Pesawaran, Lampung',
    latitude: -5.555,
    longitude: 105.252,
    category: 'pantai',
    images: [
      'https://images.unsplash.com/photo-1578637387939-43c525550085?w=1080',
      'https://images.unsplash.com/photo-1516815231560-8f41ec531527?w=1080',
      'https://images.unsplash.com/photo-1544551763-92ab472cad5d?w=1080',
      'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?w=1080',
    ],
    facilities: ['Pantai Pasir Putih Bersih', 'Snorkeling Karang Dangkal', 'Deretan Pohon Rindang', 'Pondok Gazebo Santai', 'Berenang'],
    rating: 4.5,
    reviewCount: 53,
    hasVR: true,
    vrUrl: 'https://images.unsplash.com/photo-1578637387939-43c525550085?w=1600',
    createdAt: ts(2026, 1, 1),
  },
];

const openTrips = [
  {
    id: 'trip_001',
    destinationId: 'dest_001',
    destinationName: 'Gunung Pesawaran',
    organizerId: 'org_001',
    organizerName: 'Lampung Adventure',
    date: ts(2027, 1, 24),
    endDate: ts(2027, 1, 25),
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
    date: ts(2027, 1, 31),
    endDate: ts(2027, 1, 31),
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
    date: ts(2027, 2, 7),
    endDate: ts(2027, 2, 8),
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
    date: ts(2027, 2, 14),
    endDate: ts(2027, 2, 15),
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
    date: ts(2027, 2, 21),
    endDate: ts(2027, 2, 22),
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
    date: ts(2027, 2, 28),
    endDate: ts(2027, 3, 2),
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
    date: ts(2027, 3, 7),
    endDate: ts(2027, 3, 8),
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
    date: ts(2027, 1, 26),
    endDate: ts(2027, 1, 27),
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
    date: ts(2027, 2, 3),
    endDate: ts(2027, 2, 3),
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
    date: ts(2027, 2, 8),
    endDate: ts(2027, 2, 8),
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
    date: ts(2027, 2, 15),
    endDate: ts(2027, 2, 15),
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
    date: ts(2027, 2, 22),
    endDate: ts(2027, 2, 22),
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
    date: ts(2027, 3, 1),
    endDate: ts(2027, 3, 1),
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
    date: ts(2027, 3, 8),
    endDate: ts(2027, 3, 8),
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

const reviews = [
  {
    id: 'rev_001',
    userId: 'user_demo',
    userName: 'Andi Pratama',
    tripId: 'trip_008',
    tripName: 'Open Trip Pulau Pahawang',
    rating: 5.0,
    comment: 'Perjalanan sangat menyenangkan! Snorkeling-nya luar biasa, terumbu karangnya masih sangat bagus. Fasilitas sesuai deskripsi. Recommended!',
    photos: [],
    createdAt: ts(2026, 9, 1),
  },
  {
    id: 'rev_002',
    userId: 'user_002',
    userName: 'Siti Nurhaliza',
    tripId: 'trip_008',
    tripName: 'Open Trip Pulau Pahawang',
    rating: 4.5,
    comment: 'Pemandangan bawah laut sangat indah. Homestay-nya bersih dan nyaman. Guide-nya ramah dan informatif. Worth every penny!',
    photos: [],
    createdAt: ts(2026, 9, 5),
  },
  {
    id: 'rev_003',
    userId: 'user_003',
    userName: 'Budi Santoso',
    tripId: 'trip_005',
    tripName: 'Open Trip Gunung Rajabasa',
    rating: 5.0,
    comment: 'Pendakian Rajabasa luar biasa! Danau kawah-nya keren banget, air panas alaminya bikin relax setelah summit. Guide profesional!',
    photos: [],
    createdAt: ts(2026, 9, 8),
  },
  {
    id: 'rev_004',
    userId: 'user_004',
    userName: 'Diana Putri',
    tripId: 'trip_006',
    tripName: 'Open Trip Gunung Pesagi',
    rating: 5.0,
    comment: 'Ekspedisi Gunung Pesagi tidak terlupakan! Lautan awan dari puncaknya magical. Guide sangat profesional dan safety terjamin.',
    photos: [],
    createdAt: ts(2026, 9, 10),
  },
  {
    id: 'rev_005',
    userId: 'user_005',
    userName: 'Reza Mahendra',
    tripId: 'trip_012',
    tripName: 'Open Trip Pantai Sari Ringgung',
    rating: 4.5,
    comment: 'Jembatan kayunya keren abis! Pulau Pasir-nya muncul saat air surut, berasa punya pulau sendiri. Sunset-nya juara!',
    photos: [],
    createdAt: ts(2026, 9, 12),
  },
  {
    id: 'rev_006',
    userId: 'user_006',
    userName: 'Fitri Ananda',
    tripId: 'trip_002',
    tripName: 'Open Trip Gunung Ratai',
    rating: 4.0,
    comment: 'Pendakian Ratai cocok buat pemula, jalurnya nggak terlalu berat. View dari puncak keren, bisa lihat laut dan Krakatau.',
    photos: [],
    createdAt: ts(2026, 9, 15),
  },
  {
    id: 'rev_007',
    userId: 'user_007',
    userName: 'Ahmad Fauzi',
    tripId: 'trip_009',
    tripName: 'Open Trip Pulau Tegal Mas',
    rating: 4.5,
    comment: 'Tegal Mas memang Bali-nya Lampung! Gazebo lautnya instagramable banget. Air lautnya jernih, cocok buat snorkeling.',
    photos: [],
    createdAt: ts(2026, 9, 18),
  },
];

async function seedDemoUsers(app) {
  const password = process.env.DEMO_USER_PASSWORD;
  if (!password || password.length < 6) {
    throw new Error('DEMO_USER_PASSWORD (min 6 karakter) wajib diset untuk membuat akun demo.');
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

  const createdUids = {};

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
    createdUids[acc.role] = userRecord.uid;
    console.log(`Akun ${acc.role} siap: ${acc.email} (uid=${userRecord.uid})`);
  }

  return createdUids;
}

async function seedSampleBookingsIfRequested(db, travelerUid) {
  const existing = await db.collection('bookings').limit(1).get();
  if (!existing.empty) {
    console.log('Koleksi bookings sudah berisi data, melewati pembuatan contoh booking.');
    return;
  }

  const trip013 = openTrips.find((t) => t.id === 'trip_013');
  const trip011 = openTrips.find((t) => t.id === 'trip_011');
  const trip009 = openTrips.find((t) => t.id === 'trip_009');
  const now = admin.firestore.Timestamp.now();
  const expiresFuture = admin.firestore.Timestamp.fromMillis(Date.now() + 25 * 60 * 1000);
  const expiresPast = admin.firestore.Timestamp.fromMillis(Date.now() - 60 * 60 * 1000);

  const sampleBookings = [
    {
      id: 'GT-2027-90001',
      userId: travelerUid || 'user_demo',
      tripId: trip013.id,
      destinationId: trip013.destinationId,
      tripName: `Open Trip ${trip013.destinationName}`,
      destinationName: trip013.destinationName,
      organizerId: trip013.organizerId,
      organizerName: trip013.organizerName,
      tripDate: trip013.date,
      duration: trip013.duration,
      meetingPoint: trip013.meetingPoint,
      participants: 2,
      participantData: [
        { name: 'Traveler Demo', phone: '081234567890', email: 'demo@gotrip.app' },
        { name: 'Sari Wulandari', phone: '081298765432', email: 'sari@example.com' },
      ],
      pricePerPerson: trip013.price,
      totalPrice: trip013.price * 2,
      paymentMethod: 'MIDTRANS_SNAP',
      paymentType: 'qris',
      midtransTransactionStatus: 'settlement',
      paymentStatus: 'PAID',
      bookingStatus: 'CONFIRMED',
      slotReleased: false,
      deductSlot: true,
      qrCode: 'GT-2027-90001',
      imageUrl: trip013.imageUrl,
      paidAt: now,
      createdAt: now,
    },
    {
      id: 'GT-2027-90002',
      userId: travelerUid || 'user_demo',
      tripId: trip011.id,
      destinationId: trip011.destinationId,
      tripName: `Open Trip ${trip011.destinationName}`,
      destinationName: trip011.destinationName,
      organizerId: trip011.organizerId,
      organizerName: trip011.organizerName,
      tripDate: trip011.date,
      duration: trip011.duration,
      meetingPoint: trip011.meetingPoint,
      participants: 1,
      participantData: [
        { name: 'Traveler Demo', phone: '081234567890', email: 'demo@gotrip.app' },
      ],
      pricePerPerson: trip011.price,
      totalPrice: trip011.price,
      paymentMethod: 'MIDTRANS_SNAP',
      paymentType: 'bank_transfer',
      midtransTransactionStatus: 'pending',
      paymentStatus: 'PENDING',
      bookingStatus: 'PENDING_PAYMENT',
      slotReleased: false,
      deductSlot: true,
      qrCode: 'GT-2027-90002',
      imageUrl: trip011.imageUrl,
      expiresAt: expiresFuture,
      createdAt: now,
    },
    {
      id: 'GT-2027-90003',
      userId: travelerUid || 'user_demo',
      tripId: trip009.id,
      destinationId: trip009.destinationId,
      tripName: `Open Trip ${trip009.destinationName}`,
      destinationName: trip009.destinationName,
      organizerId: trip009.organizerId,
      organizerName: trip009.organizerName,
      tripDate: trip009.date,
      duration: trip009.duration,
      meetingPoint: trip009.meetingPoint,
      participants: 1,
      participantData: [
        { name: 'Raka Pratama', phone: '081211122233', email: 'raka@example.com' },
      ],
      pricePerPerson: trip009.price,
      totalPrice: trip009.price,
      paymentMethod: 'MIDTRANS_SNAP',
      paymentType: 'bank_transfer',
      midtransTransactionStatus: 'expire',
      paymentStatus: 'EXPIRED',
      bookingStatus: 'CANCELLED',
      slotReleased: true,
      deductSlot: false,
      qrCode: 'GT-2027-90003',
      imageUrl: trip009.imageUrl,
      expiresAt: expiresPast,
      createdAt: now,
    },
  ];

  for (const booking of sampleBookings) {
    const { deductSlot, ...bookingDoc } = booking;
    await db.runTransaction(async (tx) => {
      const bookingRef = db.collection('bookings').doc(bookingDoc.id);
      const existingBooking = await tx.get(bookingRef);
      if (existingBooking.exists) return;

      if (deductSlot) {
        const tripRef = db.collection('open_trips').doc(bookingDoc.tripId);
        const tripSnap = await tx.get(tripRef);
        if (tripSnap.exists) {
          const tData = tripSnap.data() || {};
          const avail = Number(tData.availableSlots || 0);
          const booked = Number(tData.bookedSlots || 0);
          if (avail >= bookingDoc.participants) {
            tx.update(tripRef, {
              availableSlots: avail - bookingDoc.participants,
              bookedSlots: booked + bookingDoc.participants,
            });
          }
        }
      }

      tx.set(bookingRef, bookingDoc);
    });
  }
  console.log(`Berhasil membuat ${sampleBookings.length} data contoh booking (PAID, PENDING, EXPIRED).`);
}

async function main() {
  const app = initAdmin();
  const db = app.firestore();
  const projectId = app.options?.projectId || process.env.GCLOUD_PROJECT || 'gotrip-ffebf';
  console.log(`Target Firestore project: ${projectId}`);

  // 1. Seed destinations (timpa berdasar ID, tidak dobel)
  const destBatch = db.batch();
  for (const dest of destinations) {
    const ref = db.collection('destinations').doc(dest.id);
    destBatch.set(ref, dest, { merge: true });
  }
  await destBatch.commit();
  console.log(`Berhasil seed ${destinations.length} destinations.`);

  // 2. Cek booking & open_trips eksisting agar slot trip berbooking TIDAK direset
  const bookingsSnap = await db.collection('bookings').get();
  const tripsWithBookings = new Set(
    bookingsSnap.docs.map((d) => (d.data() || {}).tripId).filter(Boolean)
  );
  const existingTripsSnap = await db.collection('open_trips').get();
  const existingTripIds = new Set(existingTripsSnap.docs.map((d) => d.id));

  const tripBatch = db.batch();
  let preservedSlotCount = 0;
  for (const trip of openTrips) {
    const hasBookings = tripsWithBookings.has(trip.id);
    const tripExists = existingTripIds.has(trip.id);
    if (hasBookings && tripExists) {
      preservedSlotCount += 1;
    }
    const payload = buildOpenTripUpsertData(trip, { hasBookings, tripExists });
    const ref = db.collection('open_trips').doc(trip.id);
    tripBatch.set(ref, payload, { merge: true });
  }
  await tripBatch.commit();
  console.log(
    `Berhasil seed ${openTrips.length} open_trips (jadwal Jan-Mar 2027). ` +
      `Slot dipertahankan untuk ${preservedSlotCount} trip yang sudah punya booking.`
  );

  // Verifikasi pembacaan kembali trip_006 (Gunung Pesagi) dari Firestore
  const verifyPesagi = await db.collection('open_trips').doc('trip_006').get();
  if (verifyPesagi.exists) {
    const pData = verifyPesagi.data() || {};
    const dateStr =
      typeof pData.date?.toDate === 'function'
        ? pData.date.toDate().toISOString().slice(0, 10)
        : String(pData.date || '');
    console.log(
      `[VERIFY] open_trips/trip_006: ${pData.destinationName}, status=${pData.status}, ` +
        `date=${dateStr}, availableSlots=${pData.availableSlots}`
    );
  }

  // 3. Seed reviews (timpa berdasar ID, tidak dobel)
  const reviewBatch = db.batch();
  for (const rev of reviews) {
    const ref = db.collection('reviews').doc(rev.id);
    reviewBatch.set(ref, rev, { merge: true });
  }
  await reviewBatch.commit();
  console.log(`Berhasil seed ${reviews.length} reviews.`);

  // 4. Buat / perbarui 3 akun demo jika --with-demo-users atau DEMO_USER_PASSWORD diset
  const shouldSeedUsers =
    process.argv.includes('--with-demo-users') || Boolean(process.env.DEMO_USER_PASSWORD);

  if (shouldSeedUsers) {
    const createdUids = await seedDemoUsers(app);
    if (process.argv.includes('--with-sample-bookings')) {
      await seedSampleBookingsIfRequested(db, createdUids.USER);
    }
  } else {
    console.log(
      'Melewati akun demo. Set DEMO_USER_PASSWORD untuk membuat/memperbarui 3 akun demo (USER, ORGANIZER, ADMIN).'
    );
  }
}

main()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('Seed gagal:', err.message);
    process.exit(1);
  });
