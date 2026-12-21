// GoTrip - lib/data/datasources/surroundings_data.dart
// Authentic surroundings data representing the natural environment,
// landmarks, viewpoints, and terrain for each of the 14 destinations in Lampung.

import 'package:flutter/material.dart';

class SurroundingsPin {
  final double latitude;
  final double longitude;
  final String title;
  final String category;
  final String description;
  final IconData icon;
  final String distance;
  final String? tip;

  const SurroundingsPin({
    required this.latitude,
    required this.longitude,
    required this.title,
    required this.category,
    required this.description,
    required this.icon,
    required this.distance,
    this.tip,
  });
}

class SurroundingsSpot {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final String weather;
  final String altitudeOrDepth;
  final List<SurroundingsPin> pins;

  const SurroundingsSpot({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.weather,
    required this.altitudeOrDepth,
    required this.pins,
  });
}

class DestinationSurroundings {
  final String destinationId;
  final String destinationName;
  final String overview;
  final List<SurroundingsSpot> spots;

  const DestinationSurroundings({
    required this.destinationId,
    required this.destinationName,
    required this.overview,
    required this.spots,
  });
}

class SurroundingsRepository {
  SurroundingsRepository._();

  static final Map<String, DestinationSurroundings> _data = {
    // ══════════════════════════════════════════════════════
    // 1. GUNUNG PESAWARAN (dest_001)
    // ══════════════════════════════════════════════════════
    'dest_001': const DestinationSurroundings(
      destinationId: 'dest_001',
      destinationName: 'Gunung Pesawaran',
      overview:
          'Punggungan pegunungan hijau tropis di Kabupaten Pesawaran yang menghadap langsung '
          'ke arah perairan Teluk Lampung. Dari puncaknya terhampar lembah perkebunan dan garis pantai pesisir.',
      spots: [
        SurroundingsSpot(
          id: 'pesawaran_puncak',
          title: 'Puncak Pesawaran & View Teluk',
          subtitle: 'Ketinggian 1.662 mdpl',
          description:
              'Puncak terbuka dengan pemandangan spektakuler 360° menghadap Teluk Lampung '
              'di sebelah tenggara dan barisan pegunungan Bukit Barisan di sebelah barat.',
          imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1600',
          weather: 'Sejuk 21°C • Angin Segar',
          altitudeOrDepth: '1.662 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -2,
              longitude: 25,
              title: 'Panorama Teluk Lampung',
              category: 'Pemandangan Bahari',
              description: 'Terlihat kilauan air laut biru dan gugusan pulau-pulau kecil di kejauhan.',
              icon: Icons.visibility_rounded,
              distance: 'Arah Tenggara',
              tip: 'Waktu terbaik saat pagi hari sebelum tertutup kabut tebal.',
            ),
            SurroundingsPin(
              latitude: 10,
              longitude: -80,
              title: 'Area Camp Puncak',
              category: 'Fasilitas Camp',
              description: 'Lahan datar berpasir dan rumput yang muat untuk sekitar 15 tenda pendaki.',
              icon: Icons.cabin_rounded,
              distance: '40 meter ke arah barat',
              tip: 'Angin cukup kencang pada malam hari, pasang pasak tenda dengan kuat.',
            ),
            SurroundingsPin(
              latitude: -12,
              longitude: 110,
              title: 'Punggung Bukit Rimba',
              category: 'Bentang Alam',
              description: 'Jalur punggungan naga dengan vegetasi cemara gunung dan anggrek liar.',
              icon: Icons.terrain_rounded,
              distance: 'Jalur trekking',
            ),
            SurroundingsPin(
              latitude: 6,
              longitude: -160,
              title: 'Mata Air Alami Pos 3',
              category: 'Sumber Daya',
              description: 'Aliran air jernih pegunungan yang dapat diminum langsung oleh pendaki.',
              icon: Icons.water_drop_rounded,
              distance: '300 meter turun ke lembah',
            ),
          ],
        ),
        SurroundingsSpot(
          id: 'pesawaran_hutan',
          title: 'Rimba Hutan Tropis & Pos 2',
          subtitle: 'Zona Kanopi Hijau',
          description:
              'Suasana hutan hujan tropis basah dengan pohon-pohon endemik berdiameter besar, '
              'lumut hijau tebal, dan suara kicauan burung hutan tropis.',
          imageUrl: 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=1600',
          weather: 'Lembab 24°C • Kanopi Rindang',
          altitudeOrDepth: '950 mdpl',
          pins: [
            SurroundingsPin(
              latitude: 12,
              longitude: -30,
              title: 'Pohon Kanopi Purba',
              category: 'Flora Tropis',
              description: 'Pohon jenis dipterokarpa setinggi lebih dari 35 meter yang melindungi jalur.',
              icon: Icons.park_rounded,
              distance: 'Di sepanjang jalur',
            ),
            SurroundingsPin(
              latitude: -6,
              longitude: 60,
              title: 'Spot Habitat Burung Rangkong',
              category: 'Fauna Endemik',
              description: 'Area favorit burung enggang/rangkong bertengger saat pagi dan sore hari.',
              icon: Icons.cruelty_free_rounded,
              distance: 'Atas tajuk pohon',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 2. GUNUNG RATAI (dest_002)
    // ══════════════════════════════════════════════════════
    'dest_002': const DestinationSurroundings(
      destinationId: 'dest_002',
      destinationName: 'Gunung Ratai',
      overview:
          'Gunung berbukit landai yang asri dengan pemandangan terbuka ke arah perkebunan rakyat '
          'dan Selat Sunda. Jalur pendakian melewati perkebunan kopi dan kebun cengkeh.',
      spots: [
        SurroundingsSpot(
          id: 'ratai_puncak',
          title: 'Puncak Ratai & View Selat Sunda',
          subtitle: 'Ketinggian 539 mdpl',
          description:
              'Puncak dengan pandangan lapang ke arah Teluk Lampung dan birunya Selat Sunda. '
              'Saat cuaca sangat cerah, siluet Gunung Anak Krakatau dapat terlihat di ufuk selatan.',
          imageUrl: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1600',
          weather: 'Cerah Berangin 26°C',
          altitudeOrDepth: '539 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -4,
              longitude: 20,
              title: 'Arah Selat Sunda & Krakatau',
              category: 'View Bahari',
              description: 'Pemandangan garis laut pemisah Pulau Sumatera dan Jawa.',
              icon: Icons.wb_sunny_rounded,
              distance: 'Arah Selatan',
            ),
            SurroundingsPin(
              latitude: 8,
              longitude: -75,
              title: 'Perkebunan Kopi & Cengkeh',
              category: 'Agrowisata',
              description: 'Hamparan kebun kopi robusta milik warga lereng Ratai.',
              icon: Icons.eco_rounded,
              distance: 'Lereng bawah bukit',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 3. GUNUNG NIRWANA (dest_003)
    // ══════════════════════════════════════════════════════
    'dest_003': const DestinationSurroundings(
      destinationId: 'dest_003',
      destinationName: 'Gunung Nirwana',
      overview:
          'Kawasan pegunungan yang sangat tenang di Tanggamus dengan air terjun alami bertingkat, '
          'sungai bebatuan jernih, dan udara pegunungan segar yang menenangkan pikiran.',
      spots: [
        SurroundingsSpot(
          id: 'nirwana_airterjun',
          title: 'Lembah Rimba & Air Terjun Nirwana',
          subtitle: 'Kawasan Lembah Alami',
          description:
              'Pemandangan lembah pegunungan rimbun dengan aliran air terjun alami dan kabut tipis '
              'yang melingkupi vegetasi hijau subur.',
          imageUrl: 'https://images.unsplash.com/photo-1432405972618-c60b0225b8f9?w=1600',
          weather: 'Sejuk Lembab 22°C',
          altitudeOrDepth: '1.200 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -5,
              longitude: 15,
              title: 'Air Terjun Nirwana',
              category: 'Wisata Air Alami',
              description: 'Air terjun alami setinggi 20 meter dengan kolam alami di bawahnya.',
              icon: Icons.water_drop_rounded,
              distance: 'Dasar lembah',
            ),
            SurroundingsPin(
              latitude: 10,
              longitude: -90,
              title: 'Tebing Batu Lumut',
              category: 'Geologi Alam',
              description: 'Dinding tebing batu alami yang ditutupi tanaman paku-pakuan dan lumut.',
              icon: Icons.landscape_rounded,
              distance: 'Sisi timur lembah',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 4. GUNUNG SERIBU (dest_004)
    // ══════════════════════════════════════════════════════
    'dest_004': const DestinationSurroundings(
      destinationId: 'dest_004',
      destinationName: 'Gunung Seribu',
      overview:
          'Bentang alam bergelombang yang menyerupai seribu bukit di Lampung Barat. '
          'Sangat mempesona saat matahari terbit dan terbenam dengan siluet bukit berundak.',
      spots: [
        SurroundingsSpot(
          id: 'seribu_bukit',
          title: 'Panorama Seribu Bukit Hijau',
          subtitle: 'Padang Bukit Bergelombang',
          description:
              'Pemandangan barisan bukit hijau bergelombang tak berujung yang membentang luas '
              'diiringi semilir angin dataran tinggi yang sejuk.',
          imageUrl: 'https://images.unsplash.com/photo-1500534623283-312aade485b7?w=1600',
          weather: 'Cerah Berawan 20°C',
          altitudeOrDepth: '1.100 mdpl',
          pins: [
            SurroundingsPin(
              latitude: 0,
              longitude: 35,
              title: 'Gugusan Bukit Teletubbies',
              category: 'Bentang Alam',
              description: 'Kubah-kubah bukit savana hijau yang membentang asri.',
              icon: Icons.grass_rounded,
              distance: 'Membentang ke timur',
            ),
            SurroundingsPin(
              latitude: 6,
              longitude: -120,
              title: 'Spot Sunrise & Kopi',
              category: 'Aktivitas',
              description: 'Titik terbaik menikmati kopi robusta Lampung sambil menyambut matahari terbit.',
              icon: Icons.coffee_rounded,
              distance: 'Punggungan bukit',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 5. GUNUNG RAJABASA (dest_005)
    // ══════════════════════════════════════════════════════
    'dest_005': const DestinationSurroundings(
      destinationId: 'dest_005',
      destinationName: 'Gunung Rajabasa',
      overview:
          'Gunung berapi di Kalianda Lampung Selatan yang berdiri kokoh langsung di tepi laut. '
          'Memiliki kawah danau alami di puncak serta pemandian air panas alami Simpur di lerengnya.',
      spots: [
        SurroundingsSpot(
          id: 'rajabasa_kawah',
          title: 'Puncak Kawah & View Selat Sunda',
          subtitle: 'Ketinggian 1.281 mdpl',
          description:
              'Dari bibir kawah danau puncak Rajabasa, pemandangan terbuka langsung ke birunya '
              'Selat Sunda, garis pantai Kalianda, dan kapal-kapal feri yang menyeberang Bakauheni - Merak.',
          imageUrl: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1600',
          weather: 'Sejuk 19°C • Kabut Vulkanik',
          altitudeOrDepth: '1.281 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -6,
              longitude: 15,
              title: 'Danau Kawah Rajabasa',
              category: 'Vulkanik Alami',
              description: 'Kawah mati purba yang membentuk cekungan danau hijau alami yang hening.',
              icon: Icons.waves_rounded,
              distance: 'Tengah puncak',
            ),
            SurroundingsPin(
              latitude: 5,
              longitude: 110,
              title: 'View Selat Sunda & Anak Krakatau',
              category: 'Pemandangan Bahari',
              description: 'Pemandangan legendaris ke arah perairan Selat Sunda di sisi selatan.',
              icon: Icons.visibility_rounded,
              distance: 'Arah Selatan',
            ),
            SurroundingsPin(
              latitude: -10,
              longitude: -80,
              title: 'Jalur Hutan Simpur & Air Panas',
              category: 'Jalur Turun',
              description: 'Rute menuju pemandian belerang alami di kaki lereng gunung.',
              icon: Icons.hot_tub_rounded,
              distance: 'Turun ke Pos 1',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 6. GUNUNG PESAGI (dest_006)
    // ══════════════════════════════════════════════════════
    'dest_006': const DestinationSurroundings(
      destinationId: 'dest_006',
      destinationName: 'Gunung Pesagi',
      overview:
          'Atap tertinggi Provinsi Lampung (2.262 mdpl) di Lampung Barat. '
          'Terkenal dengan rimba hutan lumut purba, keanekaragaman flora endemik, dan samudera awan spektakuler.',
      spots: [
        SurroundingsSpot(
          id: 'pesagi_awan',
          title: 'Puncak Pesagi & Samudera Awan',
          subtitle: 'Ketinggian 2.262 mdpl (Atap Lampung)',
          description:
              'Puncak tertinggi dengan pemandangan lautan awan putih bergulung di bawah kaki. '
              'Di kejauhan tampak siluet Danau Ranau dan jajaran Bukit Barisan Sumatera.',
          imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1600',
          weather: 'Dingin 14°C • Lautan Awan',
          altitudeOrDepth: '2.262 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -4,
              longitude: 20,
              title: 'Samudera Awan Tak Bertepi',
              category: 'Fenomena Alam',
              description: 'Gulungan awan stratus yang menutup lembah Lampung Barat seperti lautan salju.',
              icon: Icons.cloud_rounded,
              distance: 'Hamparan sekeliling',
              tip: 'Momen terbaik saat fajar jam 05.30 - 06.45 WIB.',
            ),
            SurroundingsPin(
              latitude: 10,
              longitude: -70,
              title: 'Hutan Lumut Purba Montane',
              category: 'Konservasi',
              description: 'Hutan basah di mana setiap batang dan ranting pohon tertutup lumut hijau tebal.',
              icon: Icons.forest_rounded,
              distance: 'Sepanjang jalur summit',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 7. GUNUNG TANGGAMUS (dest_007)
    // ══════════════════════════════════════════════════════
    'dest_007': const DestinationSurroundings(
      destinationId: 'dest_007',
      destinationName: 'Gunung Tanggamus',
      overview:
          'Gunung berapi kerucut anggun di Kabupaten Tanggamus dengan ketinggian 2.102 mdpl. '
          'Memiliki hutan lumut basah, vegetasi pakis raksasa, dan udara sejuk pegunungan.',
      spots: [
        SurroundingsSpot(
          id: 'tanggamus_puncak',
          title: 'Puncak Tanggamus & Savana Kabut',
          subtitle: 'Ketinggian 2.102 mdpl',
          description:
              'Kawasan puncak dengan padang rumput berlumut yang kerap diselimuti kabut putih '
              'serta pemandangan lembah Teluk Semangka di sebelah selatan.',
          imageUrl: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=1600',
          weather: 'Dingin Lembab 16°C',
          altitudeOrDepth: '2.102 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -2,
              longitude: 30,
              title: 'View Teluk Semangka',
              category: 'Pemandangan Bahari',
              description: 'Pemandangan teluk yang membentang indah saat kabut tersibak.',
              icon: Icons.wb_twilight_rounded,
              distance: 'Arah Selatan',
            ),
            SurroundingsPin(
              latitude: 8,
              longitude: -85,
              title: 'Hutan Lumut Tropis',
              category: 'Flora Unik',
              description: 'Suasana rimba berkabut seperti di negeri dongeng dengan lumut lebat.',
              icon: Icons.park_rounded,
              distance: 'Area puncak',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 8. PULAU PAHAWANG (dest_008)
    // ══════════════════════════════════════════════════════
    'dest_008': const DestinationSurroundings(
      destinationId: 'dest_008',
      destinationName: 'Pulau Pahawang',
      overview:
          'Destinasi wisata bahari unggulan Lampung di Teluk Lampung. '
          'Terkenal dengan terumbu karang dangkal, koloni ikan badut (Nemo), fenomena Pasir Timbul, dan laguna air toska.',
      spots: [
        SurroundingsSpot(
          id: 'pahawang_pasirtimbul',
          title: 'Pasir Timbul & Pesisir Pahawang',
          subtitle: 'Laguna Air Toska Bening',
          description:
              'Gundukan pasir putih bersih di tengah laut yang muncul ke permukaan saat air laut surut. '
              'Air di sekelilingnya bergradasi dari toska muda hingga biru tua yang sangat memanjakan mata.',
          imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1600',
          weather: 'Cerah Tropis 29°C • Air Tenang',
          altitudeOrDepth: '0 mdpl (Garis Pantai)',
          pins: [
            SurroundingsPin(
              latitude: -2,
              longitude: 25,
              title: 'Gundukan Pasir Timbul',
              category: 'Fenomena Bahari',
              description: 'Jalur pasir putih halus yang membelah air laut bening saat pasang surut.',
              icon: Icons.beach_access_rounded,
              distance: 'Di hadapan mata',
              tip: 'Muncul terbaik antara jam 10.00 hingga 14.00 WIB.',
            ),
            SurroundingsPin(
              latitude: -8,
              longitude: 85,
              title: 'Spot Snorkeling Karang Nemo',
              category: 'Taman Bawah Laut',
              description: 'Taman karang hidup dengan koloni ikan badut yang aktif berenang di antara anemon laut.',
              icon: Icons.scuba_diving_rounded,
              distance: '120 meter ke arah timur',
              tip: 'Gunakan life jacket dan dilarang menginjak karang hidup.',
            ),
            SurroundingsPin(
              latitude: 10,
              longitude: -95,
              title: 'Dermaga Perahu Klotok',
              category: 'Transportasi Laut',
              description: 'Dermaga sandar perahu kayu tradisional yang membawa wisatawan menjelajah pulau.',
              icon: Icons.directions_boat_rounded,
              distance: '180 meter',
            ),
            SurroundingsPin(
              latitude: 4,
              longitude: 165,
              title: 'Cottage Terapung & Villa Laut',
              category: 'Akomodasi',
              description: 'Deretan penginapan terapung bergaya kayu tropis di atas air laut tenang.',
              icon: Icons.house_rounded,
              distance: 'Pulau Pahawang Besar',
            ),
          ],
        ),
        SurroundingsSpot(
          id: 'pahawang_underwater',
          title: 'Taman Karang & Koloni Nemo',
          subtitle: 'Kedalaman 2-4 meter',
          description:
              'Keadaan bawah laut perairan Pahawang yang dipenuhi terumbu karang tanduk rusa, '
              'anemon laut aneka warna, dan ikan-ikan karang tropis yang jinak.',
          imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=1600',
          weather: 'Arus Tenang • Jarak Pandang 15 Meter',
          altitudeOrDepth: '-3 meter (Bawah Laut)',
          pins: [
            SurroundingsPin(
              latitude: -4,
              longitude: 15,
              title: 'Habitat Ikan Badut / Nemo',
              category: 'Biologi Laut',
              description: 'Keluarga ikan badut bermain di anemon laut yang bergoyang mengikuti arus.',
              icon: Icons.waves_rounded,
              distance: 'Di dasar terumbu',
            ),
            SurroundingsPin(
              latitude: 12,
              longitude: -60,
              title: 'Terumbu Karang Meja & Rusa',
              category: 'Ekosistem Karang',
              description: 'Struktur karang keras yang sehat dan menjadi rumah bagi aneka biota laut.',
              icon: Icons.bubble_chart_rounded,
              distance: 'Area snorkeling',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 9. PULAU TEGAL MAS (dest_009)
    // ══════════════════════════════════════════════════════
    'dest_009': const DestinationSurroundings(
      destinationId: 'dest_009',
      destinationName: 'Pulau Tegal Mas',
      overview:
          'Pulau eksotis yang dijuluki "Bali-nya Lampung". '
          'Memiliki villa terapung etnik khas Lombok, pantai berpasir putih bersih, dan gazebo laut yang tertata rapi.',
      spots: [
        SurroundingsSpot(
          id: 'tegalmas_villa',
          title: 'Area Cottage Terapung Etnik',
          subtitle: 'Pesisir Laguna Tegal Mas',
          description:
              'Deretan cottage kayu terapung dengan atap rumbia etnik di atas air laut bening toska. '
              'Terdapat jembatan kayu penghubung dan area kano transparan.',
          imageUrl: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=1600',
          weather: 'Cerah Tropis 28°C • Laut Teduh',
          altitudeOrDepth: '1 mdpl (Dermaga Apung)',
          pins: [
            SurroundingsPin(
              latitude: -2,
              longitude: 20,
              title: 'Cottage Terapung Lombok',
              category: 'Arsitektur Etnik',
              description: 'Cottage terapung ikonik dengan pemandangan laut lepas langsung dari balkon kamar.',
              icon: Icons.villa_rounded,
              distance: 'Di sepanjang bibir laguna',
            ),
            SurroundingsPin(
              latitude: 6,
              longitude: -80,
              title: 'Area Kano Transparan',
              category: 'Aktivitas Bahari',
              description: 'Wahana mendayung kano tembus pandang melihat karang dan dasar laut jernih.',
              icon: Icons.kayaking_rounded,
              distance: 'Area teluk pulau',
            ),
            SurroundingsPin(
              latitude: -8,
              longitude: 110,
              title: 'Gazebo Santai Laut',
              category: 'Relaksasi',
              description: 'Pondok kayu santai di atas laut untuk menikmati matahari terbenam.',
              icon: Icons.deck_rounded,
              distance: 'Ujung jembatan',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 10. PULAU MAHITAM (dest_010)
    // ══════════════════════════════════════════════════════
    'dest_010': const DestinationSurroundings(
      destinationId: 'dest_010',
      destinationName: 'Pulau Mahitam',
      overview:
          'Pulau tropis alami yang terkenal dengan fenomena Pasir Timbul (Sand Spit) '
          'yang menghubungkan daratan desa Ketapang dengan pulau saat air laut surut.',
      spots: [
        SurroundingsSpot(
          id: 'mahitam_sandspit',
          title: 'Jalan Pasir Timbul Mahitam',
          subtitle: 'Jalur Pasir Alami di Tengah Laut',
          description:
              'Jalan berpasir putih alami yang muncul membelah perairan laut saat surut, '
              'memungkinkan pengunjung berjalan kaki menyeberang langsung ke Pulau Mahitam.',
          imageUrl: 'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=1600',
          weather: 'Cerah Berangin 29°C',
          altitudeOrDepth: '0 mdpl',
          pins: [
            SurroundingsPin(
              latitude: 0,
              longitude: 30,
              title: 'Jalur Pasir Timbul Penghubung',
              category: 'Fenomena Alam',
              description: 'Jalan pasir alami sepanjang 200 meter yang menghubungkan daratan dan pulau.',
              icon: Icons.alt_route_rounded,
              distance: 'Membentang ke pulau',
              tip: 'Bisa diseberangi dengan berjalan kaki saat air laut surut.',
            ),
            SurroundingsPin(
              latitude: 10,
              longitude: -90,
              title: 'Menara Mercusuar Mahitam',
              category: 'Landmark',
              description: 'Mercusuar putih yang menjadi ikon pandu navigasi kapal di Teluk Lampung.',
              icon: Icons.wb_incandescent_rounded,
              distance: 'Bagian tengah pulau',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 11. PANTAI MUTUN (dest_011)
    // ══════════════════════════════════════════════════════
    'dest_011': const DestinationSurroundings(
      destinationId: 'dest_011',
      destinationName: 'Pantai Mutun',
      overview:
          'Pantai rekreasi populer keluarga di Pesawaran dengan pasir landai, air tenang, '
          'pohon kelapa yang teduh, dan dermaga penyeberangan perahu menuju Pulau Tangkil.',
      spots: [
        SurroundingsSpot(
          id: 'mutun_pesisir',
          title: 'Pesisir Pantai Mutun & Wahana',
          subtitle: 'Garis Pantai Wisata Keluarga',
          description:
              'Bibir pantai berpasir putih dengan deretan perahu wisata warna-warni, gazebo tepi pantai, '
              'dan pemandangan Pulau Tangkil yang berdiri hijau tepat di seberang pantai.',
          imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1600',
          weather: 'Cerah Bahari 30°C • Ombak Tenang',
          altitudeOrDepth: '0 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -2,
              longitude: 20,
              title: 'View Pulau Tangkil',
              category: 'Pulau Seberang',
              description: 'Pulau hijau dengan pantai berpasir putih yang bisa dicapai dalam 10 menit dengan perahu.',
              icon: Icons.beach_access_rounded,
              distance: '800 meter di seberang',
            ),
            SurroundingsPin(
              latitude: 8,
              longitude: -70,
              title: 'Dermaga Water Sport',
              category: 'Rekreasi',
              description: 'Pusat aktivitas banana boat, donut boat, dan sewa pelampung anak.',
              icon: Icons.surfing_rounded,
              distance: 'Sisi barat pantai',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 12. PANTAI SARI RINGGUNG (dest_012)
    // ══════════════════════════════════════════════════════
    'dest_012': const DestinationSurroundings(
      destinationId: 'dest_012',
      destinationName: 'Pantai Sari Ringgung',
      overview:
          'Kawasan wisata bahari terpadu dengan dermaga jembatan kayu panjang, '
          'Pulau Pasir Timbul di tengah laut, dan Masjid Terapung Al-Aminah yang terkenal.',
      spots: [
        SurroundingsSpot(
          id: 'ringgung_dermaga',
          title: 'Dermaga Kayu & Pasir Timbul',
          subtitle: 'Jembatan Menjorok ke Laut',
          description:
              'Jembatan kayu panjang yang mengantar pengunjung ke dermaga perahu dan pemandangan '
              'luas ke arah perairan Teluk Lampung dengan latar belakang perbukitan hijau.',
          imageUrl: 'https://images.unsplash.com/photo-1515238152791-8216bfdf89a7?w=1600',
          weather: 'Cerah Sunset 28°C',
          altitudeOrDepth: '1 mdpl (Jembatan)',
          pins: [
            SurroundingsPin(
              latitude: -2,
              longitude: 30,
              title: 'Pulau Pasir Sari Ringgung',
              category: 'Atraksi Unik',
              description: 'Gundukan pasir di tengah laut luas yang dapat disinggahi dengan perahu motor.',
              icon: Icons.landscape_rounded,
              distance: '1 km ke tengah laut',
            ),
            SurroundingsPin(
              latitude: 6,
              longitude: -85,
              title: 'Masjid Terapung Al-Aminah',
              category: 'Wisata Religi',
              description: 'Masjid apung di atas laut dengan keramba ikan di sekelilingnya.',
              icon: Icons.mosque_rounded,
              distance: 'Sisi timur perairan',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 13. PANTAI KETAPANG (dest_013)
    // ══════════════════════════════════════════════════════
    'dest_013': const DestinationSurroundings(
      destinationId: 'dest_013',
      destinationName: 'Pantai Ketapang',
      overview:
          'Pesisir pantai dermaga utama penyeberangan perahu klotok menuju Pulau Pahawang, Kelagian, dan sekitarnya. '
          'Ramai dengan perahu tradisional jukung dan warung kuliner seafood segar.',
      spots: [
        SurroundingsSpot(
          id: 'ketapang_dermaga',
          title: 'Dermaga Jukung & Pesisir Ketapang',
          subtitle: 'Gerbang Penyeberangan Wisata',
          description:
              'Suasana dermaga pantai dengan puluhan perahu tradisional kayu jukung bersandar rapi. '
              'Air laut tenang dan aroma khas pesisir laut selatan Sumatera.',
          imageUrl: 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=1600',
          weather: 'Cerah Hangat 30°C',
          altitudeOrDepth: '0 mdpl',
          pins: [
            SurroundingsPin(
              latitude: -3,
              longitude: 25,
              title: 'Dermaga Keberangkatan Pahawang',
              category: 'Transportasi',
              description: 'Titik awal perjalanan kapal wisata menuju kepulauan Teluk Lampung.',
              icon: Icons.directions_boat_filled_rounded,
              distance: 'Dermaga utama',
            ),
            SurroundingsPin(
              latitude: 6,
              longitude: -75,
              title: 'Sentra Kuliner Ikan Bakar',
              category: 'Kuliner Lokal',
              description: 'Warung seafood menyajikan ikan karang segar hasil tangkapan nelayan.',
              icon: Icons.restaurant_rounded,
              distance: 'Pesisir dermaga',
            ),
          ],
        ),
      ],
    ),

    // ══════════════════════════════════════════════════════
    // 14. PULAU MUTUN / TANGKIL (dest_014)
    // ══════════════════════════════════════════════════════
    'dest_014': const DestinationSurroundings(
      destinationId: 'dest_014',
      destinationName: 'Pulau Mutun',
      overview:
          'Pulau kecil tenang di depan Pantai Mutun yang menyuguhkan pasir putih alami, '
          'pepohonan rimbun penyejuk pantai, dan spot snorkeling karang dangkal yang jernih.',
      spots: [
        SurroundingsSpot(
          id: 'pulaumutun_pantai',
          title: 'Pesisir Pasir Putih Pulau',
          subtitle: 'Suasana Pulau Tenang',
          description:
              'Bibir pantai pulau yang masih sangat alami dengan ombak tenang tanpa kebisingan kota. '
              'Tempat sempurna untuk berenang santai di air toska bening.',
          imageUrl: 'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=1600',
          weather: 'Cerah Berawan 29°C • Ombak Tenang',
          altitudeOrDepth: '0 mdpl',
          pins: [
            SurroundingsPin(
              latitude: 0,
              longitude: 30,
              title: 'Spot Snorkeling Karang Dangkal',
              category: 'Bawah Laut',
              description: 'Terumbu karang dangkal berjarak 10 meter dari bibir pantai.',
              icon: Icons.scuba_diving_rounded,
              distance: 'Depan pantai',
            ),
            SurroundingsPin(
              latitude: 8,
              longitude: -80,
              title: 'Hutan Peneduh Pantai',
              category: 'Alam Santai',
              description: 'Pohon cemara udang dan ketapang laut yang rindang untuk bersantai.',
              icon: Icons.park_rounded,
              distance: 'Daratan pulau',
            ),
          ],
        ),
      ],
    ),
  };

  static DestinationSurroundings getSurroundings(String destinationId, String category, String name) {
    if (_data.containsKey(destinationId)) {
      return _data[destinationId]!;
    }

    // Fallback based on category
    final isGunung = category.toLowerCase() == 'gunung';
    return DestinationSurroundings(
      destinationId: destinationId,
      destinationName: name,
      overview: isGunung
          ? 'Kawasan pegunungan alam Lampung yang asri dengan pemandangan lembah tropis dan udara segar.'
          : 'Kawasan pesisir bahari Lampung dengan pasir putih, air laut bening, dan pemandangan pulau-pulau.',
      spots: [
        SurroundingsSpot(
          id: '${destinationId}_main',
          title: isGunung ? 'Puncak & Panorama Sekitar' : 'Pesisir Pantai & Panorama Laut',
          subtitle: isGunung ? 'Ketinggian Pegunungan' : 'Garis Pantai Tropis',
          description: isGunung
              ? 'Pemandangan alam terbuka dengan punggungan bukit hijau dan lembah permai.'
              : 'Garis pantai berpasir dengan ombak tenang dan pemandangan laut toska.',
          imageUrl: isGunung
              ? 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1600'
              : 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1600',
          weather: isGunung ? 'Sejuk 21°C' : 'Cerah Tropis 29°C',
          altitudeOrDepth: isGunung ? 'Puncak Gunung' : '0 mdpl',
          pins: [
            SurroundingsPin(
              latitude: 0,
              longitude: 30,
              title: isGunung ? 'View Lembah Hijau' : 'Garis Laut Lepas',
              category: 'Bentang Alam',
              description: 'Sudut pandang panorama terbaik di sekitar area wisata ini.',
              icon: Icons.visibility_rounded,
              distance: 'Area utama',
            ),
          ],
        ),
      ],
    );
  }
}
