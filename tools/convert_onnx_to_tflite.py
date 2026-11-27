import argparse
import os
import shutil
import tempfile
from pathlib import Path

import onnx2tf
import numpy as np


def parse_args():
    parser = argparse.ArgumentParser(description="Convert an ONNX classifier to float32 TFLite.")
    parser.add_argument("--onnx", type=Path, required=True, help="Input ONNX model")
    parser.add_argument("--output", type=Path, required=True, help="Output TFLite model path")
    return parser.parse_args()


def main():
    args = parse_args()
    onnx_path = args.onnx.resolve()
    output_path = args.output.resolve()
    if not onnx_path.is_file():
        raise FileNotFoundError(f"ONNX model not found: {onnx_path}")

    with tempfile.TemporaryDirectory(prefix="ham10000_tflite_") as temporary_dir:
        work_dir = Path(temporary_dir)
        # onnx2tf's bundled validation sample URL is stale; zeros are only for conversion checks.
        np.save(
            work_dir / "calibration_image_sample_data_20x128x128x3_float32.npy",
            np.zeros((20, 224, 224, 3), dtype=np.float32),
        )
        previous_directory = Path.cwd()
        try:
            os.chdir(work_dir)
            onnx2tf.convert(
                input_onnx_file_path=str(onnx_path),
                output_folder_path=str(work_dir / "export"),
                not_use_onnxsim=True,
                verbosity="error",
            )
        finally:
            os.chdir(previous_directory)
        candidates = list(work_dir.rglob("*float32.tflite"))
        if len(candidates) != 1:
            raise FileNotFoundError(
                f"Expected one float32 TFLite model, found {len(candidates)}."
            )
        output_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(candidates[0], output_path)

    print(f"TFLite model: {output_path} ({output_path.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
