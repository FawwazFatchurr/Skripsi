import argparse
import csv
import json
import random
import shutil
from collections import defaultdict
from pathlib import Path

from PIL import Image


LABELS = {
    "akiec": "Actinic keratoses",
    "bcc": "Basal cell carcinoma",
    "bkl": "Benign keratosis-like lesions",
    "df": "Dermatofibroma",
    "mel": "Melanoma",
    "nv": "Melanocytic nevi",
    "vasc": "Vascular lesions",
}
PARTS = ("HAM10000_images_part_1", "HAM10000_images_part_2")


def parse_args():
    parser = argparse.ArgumentParser(
        description="Create lesion-grouped YOLO classification splits and a small offline demo gallery."
    )
    parser.add_argument("--root", type=Path, required=True, help="HAM10000 folder containing CSV and both image parts")
    parser.add_argument("--output", type=Path, required=True, help="Output directory for YOLO train/val/test data")
    parser.add_argument("--demo-dir", type=Path, required=True, help="Flutter assets/images/ham10000_demo directory")
    parser.add_argument("--demo-json", type=Path, required=True, help="Flutter assets/data/ham10000_demo.json output")
    parser.add_argument("--demo-count", type=int, default=10)
    parser.add_argument("--seed", type=int, default=42)
    return parser.parse_args()


def main():
    args = parse_args()
    root = args.root.resolve()
    output = args.output.resolve()
    demo_dir = args.demo_dir.resolve()
    demo_json = args.demo_json.resolve()
    csv_path = root / "HAM10000_metadata.csv"

    if not csv_path.is_file():
        raise FileNotFoundError(f"Metadata CSV not found: {csv_path}")
    if output.exists():
        raise FileExistsError(f"Output already exists; move or remove it first: {output}")
    if args.demo_count < len(LABELS):
        raise ValueError(f"--demo-count must be at least {len(LABELS)} to include every class")

    images = {}
    for part in PARTS:
        part_dir = root / part
        if not part_dir.is_dir():
            raise FileNotFoundError(f"Image directory not found: {part_dir}")
        for path in part_dir.glob("ISIC_*.jpg"):
            if path.stem in images:
                raise ValueError(f"Duplicate image ID found: {path.stem}")
            images[path.stem] = path

    records = []
    with csv_path.open("r", encoding="utf-8-sig", newline="") as stream:
        for row in csv.DictReader(stream):
            image_id = row["image_id"]
            if image_id not in images:
                raise FileNotFoundError(f"Image missing for CSV row: {image_id}")
            if row["dx"] not in LABELS:
                raise ValueError(f"Unknown diagnosis label for {image_id}: {row['dx']}")
            records.append({**row, "_path": images[image_id]})

    if not records:
        raise ValueError("No matching image rows were found in the CSV.")

    groups = defaultdict(list)
    for record in records:
        groups[record["lesion_id"]].append(record)
    grouped_by_label = defaultdict(list)
    for lesion_id, group in groups.items():
        labels = {record["dx"] for record in group}
        if len(labels) != 1:
            raise ValueError(f"Lesion {lesion_id} has conflicting labels: {sorted(labels)}")
        grouped_by_label[labels.pop()].append(group)

    rng = random.Random(args.seed)
    split_groups = {"train": [], "val": [], "test": []}
    for label in LABELS:
        label_groups = grouped_by_label[label]
        rng.shuffle(label_groups)
        if len(label_groups) < 3:
            raise ValueError(f"Not enough lesion groups to split class {label}: {len(label_groups)}")
        train_end = max(1, round(len(label_groups) * 0.8))
        val_end = max(train_end + 1, round(len(label_groups) * 0.9))
        val_end = min(val_end, len(label_groups) - 1)
        split_groups["train"].extend(label_groups[:train_end])
        split_groups["val"].extend(label_groups[train_end:val_end])
        split_groups["test"].extend(label_groups[val_end:])

    split_records = {name: [] for name in split_groups}
    output.mkdir(parents=True)
    for split_name, lesion_groups in split_groups.items():
        for group in lesion_groups:
            for record in group:
                destination_dir = output / split_name / record["dx"]
                destination_dir.mkdir(parents=True, exist_ok=True)
                destination = destination_dir / f"{record['image_id']}.jpg"
                destination.hardlink_to(record["_path"])
                split_records[split_name].append(record)

    test_by_label = defaultdict(list)
    for record in split_records["test"]:
        test_by_label[record["dx"]].append(record)

    demo_records = []
    for label in LABELS:
        demo_records.append(rng.choice(test_by_label[label]))
    remaining = [record for record in split_records["test"] if record not in demo_records]
    demo_records.extend(rng.sample(remaining, args.demo_count - len(demo_records)))

    demo_dir.mkdir(parents=True, exist_ok=True)
    demo_json.parent.mkdir(parents=True, exist_ok=True)
    manifest = []
    for record in demo_records:
        filename = f"{record['image_id']}.jpg"
        image_path = demo_dir / filename
        with Image.open(record["_path"]) as image:
            image = image.convert("RGB")
            image.thumbnail((512, 512))
            image.save(image_path, format="JPEG", quality=88, optimize=True)
        manifest.append({
            "imageId": record["image_id"],
            "lesionId": record["lesion_id"],
            "label": record["dx"],
            "labelName": LABELS[record["dx"]],
            "age": record["age"] or None,
            "sex": record["sex"] or None,
            "localization": record["localization"] or None,
            "asset": f"assets/images/ham10000_demo/{filename}",
        })

    demo_json.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"Matched images: {len(records)}")
    for split_name, values in split_records.items():
        print(f"{split_name}: {len(values)} images")
    print(f"Demo images: {len(manifest)} (selected from the held-out test split)")
    print(f"YOLO dataset: {output}")
    print(f"Flutter sample manifest: {demo_json}")


if __name__ == "__main__":
    main()
