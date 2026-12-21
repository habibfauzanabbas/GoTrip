# Skenario Pengujian Pembayaran GoTrip (Midtrans Snap Sandbox + Firebase Spark + Vercel Hobby)

> Kolom **Hasil aktual** dan **Status** sengaja dikosongkan untuk diisi setelah pengujian nyata dilakukan pada aplikasi dan dashboard Midtrans Sandbox.

| ID | Skenario | Langkah | Hasil diharapkan | Hasil aktual | Status |
|---|---|---|---|---|---|
| T01 | Pembuatan transaksi Snap berhasil | Login akun Traveler, pilih trip, lanjut ke Checkout, klik **Bayar Sekarang** | Endpoint `/api/create-transaction` mengembalikan `bookingId`, `token`, `redirectUrl`; dokumen `bookings/{id}` terbentuk dengan `paymentStatus=PENDING` dan `bookingStatus=PENDING_PAYMENT`; slot `availableSlots` berkurang | | |
| T02 | VA dibuat namun belum dibayar | Pilih BCA/Mandiri VA di Midtrans Sandbox, jangan bayar dulu, kembali ke aplikasi | Status di `BookingStatusScreen` dan `MyTripScreen` tetap `PENDING` (`Menunggu pembayaran`), tombol **Lanjutkan Bayar** aktif, slot tetap tertahan | | |
| T03 | Pembayaran berhasil via Simulator | Bayar transaksi Sandbox via Midtrans Payment Simulator (kartu uji `4811 1111 1111 1114`, VA, QRIS, atau GoPay) | Webhook `/api/notification` menerima `settlement`/`capture+accept`, Firestore berubah ke `paymentStatus=PAID` & `bookingStatus=CONFIRMED` realtime, E-Ticket QR bisa dibuka | | |
| T04 | Pembayaran kedaluwarsa (expire) | Biarkan transaksi `PENDING` melewati batas waktu 30 menit (atau kirim simulasi status `expire`) | Status berubah menjadi `EXPIRED`/`CANCELLED`, `slotReleased=true`, dan `availableSlots` kembali bertambah | | |
| T05 | Webhook palsu (signature salah) | Kirim POST ke `/api/notification` dengan `signature_key` salah (lihat contoh `curl` di bawah) | HTTP `401 Unauthorized`, dokumen booking dan slot di Firestore tidak berubah | | |
| T06 | `gross_amount` tidak cocok | Kirim POST ke `/api/notification` dengan signature valid untuk nominal yang berbeda dari `totalPrice` di Firestore | HTTP `400 Bad Request`, status booking tidak berubah | | |
| T07 | Panggil API tanpa login | Kirim POST ke `/api/create-transaction` tanpa header `Authorization: Bearer <idToken>` | HTTP `401 Unauthorized`, tidak ada booking baru dibuat | | |
| T08 | Peserta melebihi `availableSlots` | Kirim payload `{ tripId, participants: 999 }` dengan ID token valid | HTTP `400 Bad Request`, pesan error kuota tidak cukup, slot tidak berubah | | |
| T09 | Webhook duplikat (idempoten) | Kirim payload webhook `settlement` / `expire` yang sama dua kali berturut-turut | Respons kedua tetap HTTP `200 OK` dengan `idempotent: true`, status tidak berubah dan slot tidak dilepas dua kali | | |
| T10 | Rebutan slot terakhir (race condition) | Dua user mengirim request paralel untuk 1 slot tersisa | Transaksi Firestore hanya meloloskan satu request (`200`), request lain gagal (`400`), `availableSlots` tidak pernah negatif | | |
| T11 | Keamanan peran (USER / ORGANIZER / ADMIN) | Login masing-masing peran, cek menu di Profil dan akses Firestore | `USER` hanya melihat booking miliknya & tidak melihat menu panel; `ORGANIZER` melihat peserta trip `organizerId`-nya & cek kode E-Ticket; `ADMIN` memonitor transaksi realtime | | |

## Contoh `curl` untuk Uji Webhook Palsu (T05)

```bash
curl -i -X POST https://<DOMAIN-VERCEL-ANDA>/api/notification \
  -H "Content-Type: application/json" \
  -d '{
    "order_id": "GT-2026-00001",
    "status_code": "200",
    "gross_amount": "275000.00",
    "transaction_status": "settlement",
    "signature_key": "signature-palsu-untuk-uji"
  }'
```
