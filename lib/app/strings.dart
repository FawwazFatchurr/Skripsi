/// Lightweight i18n: English text is the key, Indonesian is looked up here.
/// Strings come straight from the [ID] frames in Figma.
String translate(bool indonesian, String key) =>
    indonesian ? (_id[key] ?? key) : key;

const Map<String, String> _id = {
  // Dashboard
  'Good morning, Fawwaz': 'Selamat pagi, Fawwaz',
  'Skin analysis, made simple.': 'Analisis kulit, lebih mudah.',
  'YOLO11 model configured for offline analysis':
      'Model YOLO11 disiapkan untuk analisis offline',
  'Start an analysis': 'Mulai analisis',
  'Scan with Camera': 'Pindai dengan Kamera',
  'Instant results, right on your device.':
      'Hasil instan, langsung di perangkat Anda.',
  'Choose from Gallery': 'Pilih dari Galeri',
  'Analyze a saved image': 'Analisis gambar tersimpan',
  'Saved Analyses': 'Analisis Tersimpan',
  'Review past results': 'Tinjau hasil sebelumnya',
  'Recent activity': 'Aktivitas terbaru',
  'Total scans': 'Total Pemindaian',
  'Average model confidence': 'Rata-rata keyakinan model',
  'ON-DEVICE DATA': 'DATA DI PERANGKAT',
  'History is stored on this device only.':
      'Riwayat hanya tersimpan di perangkat ini.',
  'Local analysis history · Not a medical diagnosis':
      'Riwayat analisis lokal · Bukan diagnosis medis',
  'Home': 'Beranda',
  'History': 'Riwayat',
  'Settings': 'Pengaturan',
  // History
  'Analysis History': 'Riwayat Analisis',
  'Analyses saved on this device.': 'Analisis yang tersimpan di perangkat ini.',
  'Search findings or dates': 'Cari temuan atau tanggal',
  'Newest first': 'Terbaru dulu',
  'Oldest first': 'Terlama dulu',
  'AI finding': 'Temuan AI',
  'Clarity': 'Kejernihan',
  'Predictions, not confirmed diagnoses.': 'Prediksi, bukan diagnosis pasti.',
  'Consult a dermatologist for clinical assessment.':
      'Konsultasikan ke dokter kulit untuk penilaian klinis.',
  'No saved analyses yet.': 'Belum ada analisis tersimpan.',
  // Results
  'Analysis Results': 'Hasil Analisis',
  'AI analysis · On device': 'Analisis AI · Di perangkat',
  'YOLO11 CLASSIFICATION': 'KLASIFIKASI YOLO11',
  'YOLO11-CLS': 'YOLO11-CLS',
  'Confidence': 'Keyakinan',
  'On-device model prediction': 'Prediksi model di perangkat',
  'CSV reference': 'Label CSV',
  'New photo': 'Foto baru',
  'Input photo': 'Foto masukan',
  'Model prediction': 'Prediksi model',
  'HAM10000 reference': 'Label referensi HAM10000',
  'Age': 'Usia',
  'Sex': 'Jenis kelamin',
  'Location': 'Lokasi',
  'Save Result': 'Simpan Hasil',
  'Export Report': 'Ekspor Laporan',
  'Research model only · Not a medical diagnosis.\nConsult a dermatologist for clinical assessment.':
      'Model penelitian · Bukan diagnosis medis.\nKonsultasikan ke dokter kulit untuk penilaian klinis.',
  // Gallery
  'Select Image from Gallery': 'Pilih Gambar dari Galeri',
  'A clearer look at the lesion.': 'Lihat lesi dengan lebih jelas.',
  'Choose a close-up lesion photo. Noise reduction and adaptive contrast are applied before analysis.':
      'Pilih foto lesi jarak dekat. Reduksi noise dan kontras adaptif diterapkan sebelum analisis.',
  'Tap to choose a skin lesion photo': 'Ketuk untuk memilih foto lesi kulit',
  'JPG or PNG · Up to 20 MB': 'JPG atau PNG · Maks. 20 MB',
  'Selected image is larger than 20 MB.':
      'Ukuran gambar yang dipilih lebih dari 20 MB.',
  'Try a HAM10000 sample': 'Coba sampel HAM10000',
  'Reference labels from the dataset': 'Label referensi dari dataset',
  'No dataset demo samples are available.':
      'Sampel demo dataset tidak tersedia.',
  'Reference label': 'Label referensi',
  '1 sample selected': '1 sampel dipilih',
  '1 photo selected': '1 foto dipilih',
  'Stays on device': 'Tetap di perangkat',
  'Analyze with YOLO11': 'Analisis dengan YOLO11',
  // Camera
  'Skin assessment': 'Penilaian kulit',
  'Live analysis runs automatically on this device.':
      'Analisis langsung berjalan otomatis di perangkat ini.',
  'Capture a photo to view the model result.':
      'Ambil foto untuk melihat hasil model.',
  'Analyzing live view...': 'Menganalisis tampilan kamera...',
  'View latest result': 'Lihat hasil terbaru',
  'Analysis updates automatically; tap to view and save a result.':
      'Analisis diperbarui otomatis; ketuk untuk melihat dan menyimpan hasil.',
  'Noise reduction · CLAHE': 'Reduksi noise · CLAHE',
  'Enhancement details': 'Detail peningkatan gambar',
  'A 3×3 median filter reduces image noise. CLAHE improves local contrast before on-device classification.':
      'Filter median 3×3 mengurangi noise gambar. CLAHE meningkatkan kontras lokal sebelum klasifikasi di perangkat.',
  'Retry': 'Coba lagi',
  'Live camera · Not a medical diagnosis':
      'Kamera langsung · Bukan diagnosis medis',
  'Offline AI active': 'AI offline aktif',
  'LIVE VIEW': 'TAMPILAN LANGSUNG',
  'Hold steady. Keep the lesion in focus.':
      'Tahan stabil. Jaga lesi tetap fokus.',
  'Gallery': 'Galeri',
  'Details': 'Detail',
  // Settings
  'Application Settings': 'Pengaturan Aplikasi',
  'Adjust how images are analyzed.': 'Atur cara gambar dianalisis.',
  'Median noise reduction and CLAHE are applied before each prediction.':
      'Reduksi noise median dan CLAHE diterapkan sebelum setiap prediksi.',
  'Image Enhancement': 'Peningkatan Gambar',
  'Noise reduction': 'Reduksi noise',
  'Median filter · 3×3': 'Filter median · 3×3',
  'Contrast boost': 'Penguat kontras',
  'Mild': 'Ringan',
  'Strong': 'Kuat',
  'Detail level': 'Tingkat detail',
  'Enhancement size': 'Ukuran peningkatan',
  'Broad': 'Luas',
  'Standard': 'Standar',
  'Fine': 'Halus',
  'Detection Sensitivity': 'Sensitivitas Deteksi',
  'Minimum certainty to flag': 'Kepastian minimum untuk menandai',
  'Data Management': 'Manajemen Data',
  'Manage saved data': 'Kelola data tersimpan',
  'Add as extra data or delete': 'Tambahkan sebagai data tambahan atau hapus',
  'Export analysis history': 'Ekspor riwayat analisis',
  'Save a copy of your analysis history':
      'Simpan salinan riwayat analisis Anda',
  'Appearance': 'Tampilan',
  'Dark mode': 'Mode gelap',
  'Language': 'Bahasa',
  'English': 'Bahasa Indonesia',
  'About this app': 'Tentang aplikasi',
  'Version 1.0.0 · Privacy & licenses': 'Versi 1.0.0 · Privasi & lisensi',
  // Data options (sheet + dialogs)
  'Delete data': 'Hapus data',
  'Permanently remove all saved analyses from this device.':
      'Hapus semua analisis tersimpan dari perangkat ini secara permanen.',
  'Includes skin photos and analysis results.':
      'Termasuk foto kulit dan hasil analisis.',
  'Local storage only': 'Penyimpanan lokal saja',
  'Photos and analysis results stay on this device. No cloud upload is used.':
      'Foto dan hasil analisis tetap di perangkat ini. Tidak ada unggahan ke cloud.',
  'Cancel': 'Batal',
  'Delete all saved data?': 'Hapus semua data tersimpan?',
  'Delete': 'Hapus',
  'Done': 'Selesai',
  'Saved to history': 'Tersimpan ke riwayat',
  'Saving': 'Menyimpan',
  'HAM10000 sample': 'Sampel HAM10000',
  'On-device scan': 'Pemindaian di perangkat',
  'Local': 'Lokal',
};
