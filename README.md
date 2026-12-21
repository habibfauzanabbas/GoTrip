# GoTrip — Reservasi Open Trip Wisata Lampung

Aplikasi mobile Flutter untuk reservasi open trip wisata Lampung dengan **Firebase Spark (Auth & Cloud Firestore)**, **Midtrans Snap Sandbox** & **Asisten GoTrip (Gemini Free Tier)** melalui **Vercel Hobby Serverless API (`api/`)**, serta **Eksplorasi Peta & Street View** via Google Maps.

---

## Arsitektur Gratis (Tanpa Blaze, Cloud Functions, maupun Firebase Storage)

- **Frontend**: Flutter (Android, Web, Windows), Material 3, `google_fonts`, `qr_flutter`, `url_launcher`, `http` (tanpa panel `device_preview`)
- **Firebase (Paket Spark)**:
  - **Firebase Auth** (Email/Password) untuk login, daftar, dan logout
  - **Cloud Firestore** (realtime stream) untuk `open_trips`, `bookings`, `users`, dan `counters`
  - **Security Rules** ([firestore.rules](firestore.rules)) membatasi hak akses 3 peran (`USER`, `ORGANIZER`, `ADMIN`) dan melarang perubahan harga, kuota, maupun status pembayaran dari aplikasi
- **Backend Serverless (Vercel Hobby — Node.js 20+)**:
  - `POST /api/create-transaction` ([api/create-transaction.js](api/create-transaction.js)): verifikasi Firebase ID token, baca harga dari Firestore, tahan slot secara atomik dalam Firestore Transaction, panggil Midtrans Snap Sandbox, kembalikan `redirectUrl`
  - `POST /api/notification` ([api/notification.js](api/notification.js)): verifikasi `SHA512(order_id + status_code + gross_amount + MIDTRANS_SIGNATURE_KEY)` dengan `crypto.timingSafeEqual`, validasi `gross_amount`, update status secara idempoten, lepaskan slot satu kali saat gagal/expire
  - `POST /api/chat` ([api/chat.js](api/chat.js)): verifikasi Firebase ID token, ambil data ringkas `open_trips` publik dari Firestore tanpa PII, teruskan percakapan (riwayat terbaru + pesan user) ke Gemini Flash Free Tier (`GEMINI_MODEL`) menggunakan `GEMINI_API_KEY` di environment server

---

## 3 Peran & Tampilan Utama Sesuai Role (`users/{uid}`)

Setelah login Firebase Auth, aplikasi otomatis membaca dokumen `users/{uid}` dan menampilkan tampilan utama serta navigasi bawah yang berbeda:

1. **Traveler (`USER`)**: tampilan eksplorasi (`Home`, `Explore`, `My Trip`, `Profile` + `GoTrip AI`), registrasi otomatis mendapat role `USER` tanpa bisa mengubah role sendiri.
2. **Organizer (`ORGANIZER`)**: dashboard khusus (`Dashboard`, `Peserta & Tiket`, `Profile`) berisi daftar trip miliknya (`organizerId`), sisa kuota, daftar peserta, dan verifikasi kode E-Ticket (`GT-YYYY-NNNNN`).
3. **Admin (`ADMIN`)**: dashboard monitoring (`Dashboard`, `Transaksi`, `Profile`) berisi ringkasan jumlah user, trip, transaksi, total nominal `PAID`, serta daftar transaksi `PENDING` / `PAID` / `EXPIRED` secara realtime.

---

## Variabel Rahasia (Jangan Pernah Commit ke Git)

Seluruh key disimpan **hanya** di Environment Variables Vercel (atau environment lokal saat menjalankan skrip seed):

| Nama Variable | Sumber |
|---|---|
| `MIDTRANS_SERVER_KEY` | Midtrans Dashboard (Sandbox) → Settings → Access Keys → Server Key |
| `MIDTRANS_SIGNATURE_KEY` | Midtrans Dashboard (Sandbox) → Settings → Access Keys (jika tidak ada kolom terpisah, isi sama dengan Server Key) |
| `FIREBASE_SERVICE_ACCOUNT` | Firebase Console (`gotrip-ffebf`) → Project Settings → Service Accounts → Generate new private key (salin isi JSON) |
| `GEMINI_API_KEY` | Google AI Studio → API Keys (Free Tier) |
| `GEMINI_MODEL` | Model Flash free tier Gemini, default `gemini-3.8-flash` |

---

## Seed Data Awal & Akun Demo 3 Peran

1. Simpan file JSON Service Account di **luar** folder repo Git (atau set env lokal `GOOGLE_APPLICATION_CREDENTIALS`).
2. Jalankan:
   ```powershell
   npm install
   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\luar-repo\serviceAccountKey.json"
   $env:DEMO_USER_PASSWORD="PasswordDemoAman123!"
   node scripts/seed_firestore.js --with-demo-users --with-sample-bookings
   ```
   Skrip ini memasukkan:
   - **14 destinasi** ke `destinations`
   - **14 open trip** (jadwal **24 Januari – 8 Maret 2027**) ke `open_trips` (aman dijalankan ulang: menimpa ID yang sama tanpa duplikasi dan **tidak mereset slot** untuk trip yang sudah memiliki booking)
   - **7 ulasan** ke `reviews`
   - **3 akun demo** di Firebase Auth & `users/{uid}` (password diambil dari `DEMO_USER_PASSWORD`, bukan di kode):
     - `demo@gotrip.app` (`USER`)
     - `lampungadventure@gotrip.app` (`ORGANIZER`, `organizerId: org_001`)
     - `admin@gotrip.app` (`ADMIN`)
   - *(Opsional dengan `--with-sample-bookings`)* 3 contoh transaksi (`PAID`, `PENDING`, `EXPIRED`) jika koleksi `bookings` masih kosong.

---

## Panduan Deploy ke Vercel Hobby (Langkah demi Langkah)

1. Push repository Git ini ke GitHub (pastikan tidak ada `.env` atau file `*serviceAccount*.json` ikut ter-commit).
2. Buka [vercel.com](https://vercel.com), login menggunakan GitHub, lalu klik **Add New → Project**.
3. Pilih repository GoTrip Anda.
4. Pada **Settings / Build & Output**: biarkan framework preset **Other** (Vercel otomatis mendeteksi fungsi serverless di folder `api/`).
5. Buka bagian **Environment Variables**, lalu tambahkan untuk environment *Production* (dan *Preview* jika perlu):
   - `MIDTRANS_SERVER_KEY`
   - `MIDTRANS_SIGNATURE_KEY`
   - `FIREBASE_SERVICE_ACCOUNT` (tempel seluruh isi JSON service account)
   - `GEMINI_API_KEY` (API key dari Google AI Studio)
   - `GEMINI_MODEL` (isi `gemini-3.8-flash` atau model Flash free tier terbaru yang aktif)
6. Klik **Deploy** dan catat domain hasil deploy, misalnya `https://gotrip-api.vercel.app`.
7. Buka **Midtrans Dashboard (mode Sandbox)** → **Settings → Configuration → Payment Notification URL**, lalu isi:
   ```text
   https://<DOMAIN-VERCEL-ANDA>/api/notification
   ```
8. Jalankan aplikasi Flutter dengan mengarahkan `API_BASE_URL` ke domain Vercel:
   ```powershell
   flutter run --dart-define=API_BASE_URL=https://<DOMAIN-VERCEL-ANDA>
   ```
   *(Opsional untuk demo offline tanpa Vercel/Midtrans: tambahkan `--dart-define=PAYMENT_MODE=simulation`.)*

---

## Pengujian

```powershell
# Unit test backend serverless (signature, nominal, mapping status, idempotensi)
node --test api/test/*.test.js

# Analisis statis & unit/widget test Flutter
flutter analyze
flutter test
```

Tabel skenario pengujian end-to-end tersedia di [docs/PAYMENT_TEST_SCENARIOS.md](docs/PAYMENT_TEST_SCENARIOS.md).
