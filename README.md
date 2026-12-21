# 🌴 GoTrip - Reservasi Open Trip Destinasi Wisata

> **GoTrip: Perancangan dan Pengembangan Aplikasi Mobile untuk Reservasi Open Trip Destinasi Wisata**
>
> Aplikasi mobile berbasis Open Trip cerdas yang menghubungkan traveler untuk menjelajahi keindahan Indonesia bersama-sama, dilengkapi dengan **AI Smart Assistant** dan **VR 360° Virtual Preview**.

---

## 🚀 Fitur Unggulan

1. **Eksplorasi & Open Trip Discovery**
   - Cari dan filter open trip berdasarkan kategori (*Gunung, Pantai, Budaya, Pulau, Petualangan*).
   - Filter harga terjangkau, ketersediaan slot sisa real-time, dan rating penyelenggara.
   - Pilihan Berangkat Terdekat & Trip Populer.

2. **🤖 GoTrip AI Travel Assistant**
   - Asisten cerdas dengan 17 detektor intensi berbasis konteks.
   - Rekomendasi trip sesuai anggaran/budget, tanggal keberangkatan, dan preferensi wisata.
   - Konsultasi itinerary, fasilitas include/exclude, dan info destinasi wisata secara instan tanpa halusinasi.

3. **🥽 VR 360° Virtual Reality Preview**
   - Tinjau panorama interaktif 360 derajat sebelum memutuskan bergabung.
   - Mendukung sensor *Gyroscope* (gerakkan smartphone untuk melihat ke segala arah) dan navigasi sentuh.

4. **⚡ Alur Reservasi & Booking Transparan**
   - Counter jumlah peserta dinamis dengan validasi kuota slot tersisa.
   - Formulir data pemesan utama dan seluruh anggota rombongan.
   - Pilihan pembayaran lengkap: **QRIS Instan**, **BCA Virtual Account**, **Mandiri Virtual Account**, dan **GoPay**.

5. **🎟️ QR Code Boarding Pass / E-Ticket**
   - Tiket digital otomatis dengan QR code unik untuk verifikasi saat meeting point.
   - Detail rundown jadwal, titik kumpul (*meeting point*), durasi, dan daftar peserta.
   - Fitur bagikan tiket (*Share E-Ticket*).

6. **🎒 Manajemen Perjalanan (My Trip) & Review**
   - Tab status: *Akan Datang*, *Selesai*, dan *Dibatalkan*.
   - Fitur pembatalan reservasi dengan pemulihan slot kuota.
   - Ulasan bintang dan feedback pengalaman perjalanan traveler.

7. **👥 Mode Demo & Presentasi Multi-Peran**
   - Pengalihan instan peran akun untuk demo:
     - 🎒 **Traveler / User** (Pemesanan & AI Assistant)
     - 🧭 **Organizer** (Penyelenggara Trip)
     - 🛡️ **Admin** (Pengelola Platform)

---

## 🛠️ Arsitektur & Teknologi

- **Framework**: Flutter 3.29.0 & Dart 3.7.0
- **Design System**: Material Design 3, Google Fonts (*Plus Jakarta Sans*), Palet Biru Laut & Oranye Tropis
- **State & Service Architecture**: Layered Service Architecture with Repository Pattern
- **Libraries**:
  - `panorama_viewer`: Penampil panorama imersif VR 360°
  - `qr_flutter`: Generator QR Code E-Ticket berstandar industri
  - `cached_network_image`: Caching gambar destinasi
  - `google_fonts`: Tipografi modern
  - `flutter_rating_bar`: Sistem rating dan review

---

## 🏃 Cara Menjalankan Aplikasi (Running Guide)

### 1. Buka Terminal / PowerShell di Direktori Proyek
```powershell
cd c:\laragon\www\mobile2
```

### 2. Pastikan Path Flutter Tersedia
```powershell
$env:Path = "D:\flutter\bin;" + $env:Path
```

### 3. Jalankan Aplikasi

#### 🌐 Di Google Chrome (Rekomendasi Cepat & Responsif):
```powershell
flutter run -d chrome
```

#### 🖥️ Di Windows Desktop:
```powershell
flutter run -d windows
```

#### 📱 Di Emulator Android atau Device Fisik:
```powershell
flutter run -d android
```

---

## 🔑 Akses Demo Cepat

Di halaman Login, cukup klik tombol **🚀 Quick Demo Login** untuk langsung masuk ke aplikasi tanpa perlu mengetik kredensial!
