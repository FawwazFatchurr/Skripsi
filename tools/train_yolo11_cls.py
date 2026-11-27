import argparse
import os
import shutil
import subprocess
from pathlib import Path

from ultralytics import YOLO

IMAGE_SIZE = 224


def parse_args():
    parser = argparse.ArgumentParser(description="Train and export a local YOLO11 classification model for HAM10000.")
    parser.add_argument("--data", type=Path, required=True, help="Prepared dataset with train/val/test class folders")
    parser.add_argument("--output", type=Path, required=True, help="Output directory for training runs")
    parser.add_argument("--android-assets", type=Path, required=True, help="Flutter assets/models directory")
    parser.add_argument("--epochs", type=int, default=30)
    parser.add_argument("--batch", type=int, default=16)
    parser.add_argument("--device", default="0", help="CUDA device index, or 'cpu'")
    parser.add_argument(
        "--converter-python",
        type=Path,
        help="Python executable with TensorFlow and onnx2tf installed (required on Windows)",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    data = args.data.resolve()
    output = args.output.resolve()
    android_assets = args.android_assets.resolve()
    for split in ("train", "val", "test"):
        if not (data / split).is_dir():
            raise FileNotFoundError(f"Missing {split} split: {data / split}")
    if args.epochs < 1 or args.batch < 1:
        raise ValueError("epochs and batch must be positive.")

    model = YOLO("yolo11n-cls.pt")
    result = model.train(
        data=str(data),
        epochs=args.epochs,
        imgsz=IMAGE_SIZE,
        batch=args.batch,
        device=args.device,
        workers=4,
        project=str(output),
        name="ham10000_yolo11n_cls",
        exist_ok=True,
        patience=8,
        seed=42,
        plots=True,
    )
    best_model = Path(result.save_dir) / "weights" / "best.pt"
    if not best_model.is_file():
        raise FileNotFoundError(f"Training completed without a best checkpoint: {best_model}")

    exported_model = YOLO(str(best_model))
    test_metrics = exported_model.val(
        data=str(data),
        split="test",
        imgsz=IMAGE_SIZE,
        device=args.device,
    )
    print(f"Held-out test top-1 accuracy: {test_metrics.top1:.4f}")
    print(f"Held-out test top-5 accuracy: {test_metrics.top5:.4f}")
    android_assets.mkdir(parents=True, exist_ok=True)
    destination = android_assets / "ham10000_yolo11n_cls_float32.tflite"
    if os.name == "nt":
        onnx_path = Path(exported_model.export(format="onnx", imgsz=IMAGE_SIZE))
        if not onnx_path.is_file():
            raise FileNotFoundError(f"ONNX export did not create a model file: {onnx_path}")
        converter_python = args.converter_python or (
            Path(__file__).resolve().parents[1]
            / ".venv-tflite"
            / "Scripts"
            / "python.exe"
        )
        if not converter_python.is_file():
            raise FileNotFoundError(
                "Windows TFLite conversion requires Python 3.11 with TensorFlow "
                "and onnx2tf installed. See the Windows conversion setup in README.md "
                "or pass --converter-python."
            )
        subprocess.run(
            [
                str(converter_python.resolve()),
                str(Path(__file__).with_name("convert_onnx_to_tflite.py")),
                "--onnx",
                str(onnx_path),
                "--output",
                str(destination),
            ],
            check=True,
        )
    else:
        tflite_path = Path(exported_model.export(format="tflite", imgsz=IMAGE_SIZE))
        if tflite_path.is_dir():
            tflite_models = list(tflite_path.rglob("*float32.tflite"))
            if len(tflite_models) != 1:
                raise FileNotFoundError(
                    f"Expected one float32 TFLite model in {tflite_path}, "
                    f"found {len(tflite_models)}."
                )
            tflite_path = tflite_models[0]
        if not tflite_path.is_file():
            raise FileNotFoundError(f"TFLite export did not create a model file: {tflite_path}")
        shutil.copy2(tflite_path, destination)
    print(f"Best checkpoint: {best_model}")
    print(f"Android TFLite model: {destination}")


if __name__ == "__main__":
    main()
