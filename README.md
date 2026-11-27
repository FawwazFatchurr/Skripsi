# Skripsyit

Flutter Android research prototype for offline skin-lesion image classification.
The app uses a locally trained YOLO11 classification model, ten HAM10000
reference images, and on-device analysis history. It does not upload photos or
results to a cloud service.

## Run the app

Requires Flutter 3.24 or newer, Android SDK 35, and Android NDK 27.

```powershell
flutter pub get
flutter run
```

Train/export the model before using the scan actions. Without the TFLite model,
the app reports the model-loading error instead of showing a fabricated result.

## Prepare HAM10000

The dataset stays outside the Flutter project. The preparation script creates
hard-linked train/validation/test folders and copies only ten resized demo
images into app assets. Splits are grouped by `lesion_id` to keep images of the
same lesion from leaking across splits.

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

The CUDA wheel command targets the RTX 4050 in this development environment.
On a CPU-only computer, omit it and pass `--device cpu` to the training script.
On Windows, install a Python 3.11 conversion environment before training:

```powershell
python -m pip install uv
uv python install 3.11
uv venv .venv-tflite --python 3.11
uv pip install --python .venv-tflite\Scripts\python.exe `
  tensorflow==2.15.1 tf-keras==2.15.0 onnx2tf==1.22.3 `
  onnx==1.17.0 onnxruntime sng4onnx onnx-graphsurgeon psutil
```

## Train and export YOLO11-cls

```powershell
.\.venv-yolo11\Scripts\python.exe tools\train_yolo11_cls.py `
  --data "D:\Fwz\Kuliah\Smes 7\Data\ham10000_yolo11_cls" `
  --output "D:\Fwz\Kuliah\Smes 7\Data\yolo11_runs" `
  --android-assets "assets\models" `
  --epochs 30 --batch 16 --device 0
flutter pub get
flutter run
```

On Windows, training exports ONNX and converts it to TFLite with the isolated
`.venv-tflite` environment. To use a different converter environment, pass its
Python executable with `--converter-python`.

The Android asset is `assets/models/ham10000_yolo11n_cls_float32.tflite`.
The seven CSV labels are `akiec`, `bcc`, `bkl`, `df`, `mel`, `nv`, and `vasc`.
The demo screen runs model inference and displays the CSV label separately as a
reference; that label is not presented as the model's prediction.

## Live camera and image enhancement

The camera starts local classification automatically from its image stream; no
capture is required to see an updated prediction. Use **View latest result** to
open the current enhanced frame and optionally save it to local history. The
gallery, dataset samples, and live camera share the same 224×224 preprocessing:
a 3×3 median filter for noise reduction followed by CLAHE (contrast-limited
adaptive histogram equalization). The Settings controls adjust CLAHE's clip
limit and tile grid. Camera frames are analyzed at a limited rate to keep the
preview responsive.

## Local data and limitations

- Saved history is stored with SharedPreferences; saved photos are copied to the
  app's private documents directory. Deleting history removes both.
- Camera streaming and gallery selection run inference locally on the device.
- HAM10000 is an imbalanced research dataset. Dataset labels and model
  confidence are not a clinical diagnosis or a measure of clinical accuracy.
- The current model was trained without this inference-time enhancement
  pipeline. Re-evaluate and, ideally, retrain using the same preprocessing
  before reporting accuracy; existing raw-image test metrics do not validate
  enhanced-input predictions. This prototype is not suitable for
  medical decision-making.
- `D:\Fwz\Kuliah\Smes 7\Data\prepare_and_upload.py` is an older cloud-upload
  helper; it is not used by this app or by the local training scripts.
