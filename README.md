# Skripsyit

Prototipe penelitian Flutter untuk Android yang mengklasifikasikan gambar lesi
kulit secara luring. Aplikasi menggunakan model klasifikasi YOLO11 yang dilatih
secara lokal, sepuluh gambar referensi HAM10000, dan riwayat analisis yang
disimpan di perangkat. Foto maupun hasil analisis tidak diunggah ke layanan
cloud.

## Menjalankan aplikasi

Persyaratan: Flutter 3.24 atau lebih baru, Android SDK 35, dan Android NDK 27.

```powershell
flutter pub get
flutter run
```

Latih dan ekspor model sebelum menggunakan fitur pemindaian. Jika model TFLite
belum tersedia, aplikasi akan menampilkan kesalahan pemuatan model dan tidak
membuat hasil prediksi palsu.

## Menyiapkan HAM10000

Dataset harus sudah diekstrak dan disimpan di luar proyek Flutter. Folder utama
dataset perlu berisi `HAM10000_metadata.csv` serta folder
`HAM10000_images_part_1` dan `HAM10000_images_part_2`. Skrip persiapan membuat
folder train/validasi/test dengan tautan ke gambar, lalu menyalin sepuluh gambar
contoh yang ukurannya sudah disesuaikan ke aset aplikasi. Pemisahan data
dilakukan berdasarkan `lesion_id` agar gambar dari lesi yang sama tidak tersebar
ke beberapa bagian dataset.

```powershell
python -m venv .venv-yolo11
.\.venv-yolo11\Scripts\python.exe -m pip install ultralytics pillow
.\.venv-yolo11\Scripts\python.exe -m pip install --force-reinstall --no-deps `
  torch==2.11.0+cu128 torchvision==0.26.0+cu128 `
  --index-url https://download.pytorch.org/whl/cu128
.\.venv-yolo11\Scripts\python.exe tools\prepare_ham10000.py `
  --root "D:\Fwz\Kuliah\Smes 7\Data" `
  --output "D:\Fwz\Kuliah\Smes 7\Data\ham10000_yolo11_cls" `
  --demo-dir "assets\images\ham10000_demo" `
  --demo-json "assets\data\ham10000_demo.json" `
  --demo-count 10
```

Perintah pemasangan CUDA di atas ditujukan untuk komputer pengembangan yang
menggunakan RTX 4050. Jika komputer hanya menggunakan CPU, lewati perintah
tersebut dan gunakan `--device cpu` pada skrip pelatihan. Di Windows, siapkan
lingkungan konversi Python 3.11 sebelum pelatihan:

```powershell
python -m pip install uv
uv python install 3.11
uv venv .venv-tflite --python 3.11
uv pip install --python .venv-tflite\Scripts\python.exe `
  tensorflow==2.15.1 tf-keras==2.15.0 onnx2tf==1.22.3 `
  onnx==1.17.0 onnxruntime sng4onnx onnx-graphsurgeon psutil
```

## Melatih dan mengekspor YOLO11-cls

```powershell
.\.venv-yolo11\Scripts\python.exe tools\train_yolo11_cls.py `
  --data "D:\Fwz\Kuliah\Smes 7\Data\ham10000_yolo11_cls" `
  --output "D:\Fwz\Kuliah\Smes 7\Data\yolo11_runs" `
  --android-assets "assets\models" `
  --epochs 30 --batch 16 --device 0
flutter pub get
flutter run
```

Di Windows, model diekspor ke ONNX lalu dikonversi ke TFLite menggunakan
lingkungan `.venv-tflite` yang terpisah. Untuk menggunakan lingkungan konversi
lain, berikan lokasi program Python-nya melalui `--converter-python`.

Aset Android yang digunakan adalah
`assets/models/ham10000_yolo11n_cls_float32.tflite`. Tujuh label CSV adalah
`akiec`, `bcc`, `bkl`, `df`, `mel`, `nv`, dan `vasc`. Layar contoh menjalankan
prediksi model dan menampilkan label CSV secara terpisah sebagai referensi;
label tersebut bukan hasil prediksi model.

## Kamera langsung dan peningkatan gambar

Kamera menjalankan klasifikasi lokal secara otomatis dari aliran gambarnya,
tanpa perlu mengambil foto untuk melihat prediksi yang diperbarui. Ketuk
**Lihat hasil terbaru** untuk membuka bingkai yang sudah diproses dan, jika
diinginkan, menyimpannya ke riwayat lokal. Galeri, sampel dataset, dan kamera
menggunakan pemrosesan yang sama pada ukuran 224×224: filter median 3×3 untuk
mengurangi noise, dilanjutkan dengan CLAHE (pemerataan histogram adaptif
terbatas kontras). Pengaturan aplikasi mengubah batas kliping dan ukuran kisi
CLAHE. Aliran kamera dianalisis secara berkala agar pratinjau tetap responsif.

## Data lokal dan batasan

- Riwayat disimpan menggunakan SharedPreferences. Foto hasil analisis disalin
  ke folder dokumen privat aplikasi. Menghapus riwayat juga menghapus foto-foto
  tersebut.
- Aliran kamera dan pemilihan gambar dari galeri menjalankan inferensi secara
  lokal di perangkat.
- HAM10000 adalah dataset penelitian dengan distribusi kelas yang tidak
  seimbang. Label dataset dan tingkat keyakinan model bukan diagnosis klinis
  atau ukuran akurasi klinis.
- Model saat ini dilatih tanpa pemrosesan peningkatan gambar yang diterapkan
  saat inferensi. Evaluasi ulang dan, idealnya, latih ulang model dengan
  pemrosesan yang sama sebelum melaporkan akurasi. Metrik pengujian gambar
  mentah yang sudah ada belum membuktikan kinerja pada gambar yang telah
  ditingkatkan. Prototipe ini tidak ditujukan untuk pengambilan keputusan
  medis.
- `D:\Fwz\Kuliah\Smes 7\Data\prepare_and_upload.py` adalah skrip lama untuk
  mengunggah data ke cloud. Skrip tersebut tidak digunakan oleh aplikasi atau
  skrip pelatihan lokal.
