# Skripsyit (Flutter)

Implementasi Flutter dari desain Figma **Skripsyit**: 6 layar + pop-up opsi data,
tema Dark/Light, bahasa EN/ID.

## Menjalankan
Butuh Flutter >= 3.27.

```bash
flutter create . --platforms=android,ios   # buat folder android/ios (sekali saja)
flutter pub get
flutter run
```

Untuk `image_picker` di iOS tambahkan `NSPhotoLibraryUsageDescription` di `ios/Runner/Info.plist`.

## WAJIB: export gambar dari Figma ke `assets/images/`
Gambar foto tidak bisa saya unduh otomatis. Di Figma pilih node, lalu Export (PNG, 2x):

| File                   | Node di Figma (frame EN Dark)                               |
|------------------------|-------------------------------------------------------------|
| `lesion_a.png`         | `7:176` (Riwayat, thumbnail Melanoma)                       |
| `lesion_b.png`         | `7:190` (thumbnail Nevus)                                   |
| `lesion_c.png`         | `7:204` (thumbnail Keratosis)                               |
| `lesion_d.png`         | `7:218` (thumbnail Dermatofibroma)                          |
| `lesion_original.png`  | `7:272` (Hasil Analisis, "Original lesion")                 |
| `sample_b.png`         | `7:380` (Pilih Gambar, Sample B)                            |
| `sample_c.png`         | `7:384` (Pilih Gambar, Sample C)                            |

Sebelum file ada, aplikasi tetap jalan dan menampilkan placeholder.

## Struktur
- `lib/app/colors.dart` token warna Dark + Light dari Figma
- `lib/app/strings.dart` teks EN->ID (diambil dari frame [ID])
- `lib/app/app_state.dart` tema, bahasa, riwayat, pengaturan
- `lib/app/icons.dart` semua ikon Lucide (kalau nama ikon beda di versi paket, perbaiki di sini saja)
- `lib/screens/` Dashboard, Riwayat, Pengaturan, Pilih Gambar, Kamera, Hasil
- `lib/widgets/data_options.dart` bottom sheet + dialog hapus + dialog berhasil

## Yang masih demo / perlu dihubungkan
- Kamera memakai gambar ilustrasi; ganti `_Viewfinder` dengan `CameraPreview` (paket `camera`).
- Hasil analisis (Melanoma 94%, kualitas gambar) masih nilai demo; sambungkan ke enhancement + YOLO.
- `AppState.uploadAsSupplementary()` dan `clearRecords()` belum menyentuh SQLite / cloud.
- Export Report, Export history, About masih `TODO`.
- Wording "metadata anonim" di pop-up masih asumsi; ubah di `strings.dart` dan `data_options.dart`.

## Catatan keputusan desain
- Status bar dan gesture handle palsu di mockup tidak digambar; dipakai system bar asli (edge-to-edge).
- Keadaan kosong di Riwayat (setelah Hapus data) tidak ada di Figma; saya tambahkan teks sederhana.
- Warna border kartu Light (`#C5D4CB`) dan toggle Off adalah asumsi.
