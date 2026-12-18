"""Bundle CC0 movement illustrations and matching muscle maps for REP X."""

import json
import shutil
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "assets/data/exercises.json"
SOURCE = ROOT / "tmp/exercise_images/unpacked/exercise-images-main"
SOURCE_ARCHIVE = "https://github.com/MarvinNazari/exercise-images/archive/refs/heads/main.zip"

# Match each REP X movement to the closest exact exercise illustration.
MATCHES = {
    "chest_01": "bench-press", "chest_02": "incline-bench-press",
    "chest_03": "decline-bench-press", "chest_04": "dumbbell-chest-press",
    "chest_05": "incline-dumbbell-press", "chest_06": "dumbbell-fly",
    "chest_07": "cable-fly-high-to-low", "chest_08": "pec-deck",
    "chest_09": "chest-press-machine", "chest_10": "push-up",
    "back_01": "lat-pulldown", "back_02": "close-grip-lat-pulldown",
    "back_03": "seated-cable-row", "back_04": "bent-over-row",
    "back_05": "dumbbell-row", "back_06": "t-bar-row",
    "back_07": "pull-up", "back_08": "assisted-pull-up",
    "back_09": "straight-arm-pulldown", "back_10": "chest-supported-dumbbell-row",
    "back_11": "machine-high-row", "back_12": "back-extensions",
    "biceps_01": "barbell-curl", "biceps_02": "ez-bar-curl",
    "biceps_03": "alternating-dumbbell-curl", "biceps_04": "hammer-curls",
    "biceps_05": "preacher-curl", "biceps_06": "concentration-curl",
    "biceps_07": "cable-curl", "biceps_08": "incline-dumbbell-curl",
    "biceps_09": "reverse-curl", "biceps_10": "spider-curl",
    "triceps_01": "tricep-pushdowns", "triceps_02": "tricep-pushdowns",
    "triceps_03": "tricep-pushdowns", "triceps_04": "overhead-triceps-extension",
    "triceps_05": "cable-overhead-triceps-extension", "triceps_06": "skull-crushers",
    "triceps_07": "close-grip-bench-press", "triceps_08": "dips",
    "triceps_09": "dumbbell-kickback", "triceps_10": "tricep-pushdowns",
    "shoulders_01": "dumbbell-shoulder-press", "shoulders_02": "overhead-press",
    "shoulders_03": "shoulder-press-machine", "shoulders_04": "lateral-raises",
    "shoulders_05": "cable-lateral-raise", "shoulders_06": "front-raises",
    "shoulders_07": "arnold-press", "shoulders_08": "reverse-pec-deck",
    "shoulders_09": "face-pulls", "shoulders_10": "rear-delt-fly",
    "legs_01": "squat", "legs_02": "leg-press", "legs_03": "leg-extension",
    "legs_04": "seated-leg-curl", "legs_05": "leg-curl",
    "legs_06": "romanian-deadlift", "legs_07": "dumbbell-lunge",
    "legs_08": "bulgarian-split-squat", "legs_09": "calf-raises",
    "legs_10": "seated-calf-raise", "abs_01": "crunches",
    "abs_02": "reverse-crunch", "abs_03": "leg-raises",
    "abs_04": "hanging-knee-raise", "abs_05": "cable-crunch",
    "abs_06": "russian-twists", "abs_07": "plank",
    "abs_08": "bicycle-crunch", "dead_hang_01": "dead-hang",
}

MUSCLE_SLUGS = {
    "biceps brachii": "biceps", "brachialis": "biceps", "brachioradialis": "forearm",
    "calves": "calves", "gastrocnemius": "calves", "soleus": "calves",
    "deltoid": "deltoids", "anterior deltoid": "deltoids", "lateral deltoid": "deltoids",
    "posterior deltoid": "deltoids", "forearm flexors": "forearm",
    "erector spinae": "lower-back",
    "gluteals": "gluteal", "gluteus maximus": "gluteal", "grip muscles": "forearm",
    "hamstrings": "hamstring", "biceps femoris": "hamstring",
    "latissimus dorsi": "upper-back", "obliques": "obliques", "external obliques": "obliques",
    "pectoralis major": "chest",
    "quadriceps": "quadriceps", "rectus abdominis": "abs", "rhomboids": "upper-back",
    "trapezius": "trapezius", "triceps brachii": "triceps", "core stabilizers": "abs",
}


def get_muscle_svg(slugs):
    layers = [f"DC2626:{slug}" for slug in slugs[0]]
    layers += [f"F59E0B:{slug}" for slug in slugs[1]]
    query = urllib.parse.urlencode({
        "gender": "male", "view": "dual", "layers": "|".join(layers), "output": "raw",
    })
    request = urllib.request.Request(
        f"https://api.anatome.dev/generateImage?{query}",
        headers={"User-Agent": "REP-X-offline-exercise-guide/1.0"},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode("utf-8")


def ensure_source():
    if (SOURCE / "exercises.json").is_file():
        return
    download_dir = SOURCE.parent.parent
    download_dir.mkdir(parents=True, exist_ok=True)
    archive_path = download_dir / "source.zip"
    request = urllib.request.Request(SOURCE_ARCHIVE, headers={"User-Agent": "REP-X-media-bundler/1.0"})
    with urllib.request.urlopen(request, timeout=60) as response:
        archive_path.write_bytes(response.read())
    unpacked = SOURCE.parent
    unpacked.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(archive_path) as archive:
        root = unpacked.resolve()
        for member in archive.infolist():
            target = (unpacked / member.filename).resolve()
            if not target.is_relative_to(root):
                raise ValueError("Downloaded exercise archive contains an unsafe path")
        archive.extractall(unpacked)


def main():
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--maps-only", action="store_true", help="Regenerate muscle maps without downloading or replacing movement art")
    args = parser.parse_args()
    records = json.loads(DATA.read_text(encoding="utf-8"))
    if len(records) != 71 or set(MATCHES) != {record["id"] for record in records}:
        raise ValueError("The image map must cover every REP X exercise record exactly once.")

    movement_root = ROOT / "assets/exercises/illustrations"
    muscle_root = ROOT / "assets/anatomy/muscle_maps"
    muscle_root.mkdir(parents=True, exist_ok=True)
    combinations = {}
    for record in records:
        primary = tuple(sorted({MUSCLE_SLUGS[m] for m in record["primary_muscles"] if m in MUSCLE_SLUGS}))
        secondary = tuple(sorted({MUSCLE_SLUGS[m] for m in record["secondary_muscles"] if m in MUSCLE_SLUGS} - set(primary)))
        combinations[record["id"]] = (primary, secondary)

    unique_combinations = sorted(set(combinations.values()))
    map_files = {}
    for primary, secondary in unique_combinations:
        key = "__".join(primary) + ("__plus__" + "__".join(secondary) if secondary else "")
        path = muscle_root / f"{key}.svg"
        if not path.exists():
            svg = get_muscle_svg((primary, secondary))
            if not svg.lstrip().startswith("<svg"):
                raise ValueError(f"Anatome returned a non-SVG payload for {key}")
            path.write_text(svg, encoding="utf-8")
        map_files[(primary, secondary)] = path.relative_to(ROOT).as_posix()

    retained_maps = {Path(path).resolve() for path in map_files.values()}
    for old_map in muscle_root.glob("*.svg"):
        if old_map.resolve() not in retained_maps:
            old_map.unlink()

    if args.maps_only:
        for record in records:
            media = record.setdefault("media", {})
            muscle_map = map_files[combinations[record["id"]]]
            media["muscle_map"] = muscle_map
            media["anatomy"] = muscle_map
            media["verification_status"] = "muscle map generated from exercise-specific primary and supporting targets"
        DATA.write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        credits_path = ROOT / "assets/data/media_credits.json"
        credits = json.loads(credits_path.read_text(encoding="utf-8")) if credits_path.exists() else {}
        credits["muscle_maps"] = {
            "source": "https://github.com/NextSolutionsStudio/anatome",
            "generator": "https://api.anatome.dev/generateImage",
            "licence": "Anatome Apache-2.0; anatomy paths by Hicham El Boussarghini, MIT",
            "primary_colour": "#DC2626",
            "secondary_colour": "#F59E0B",
            "map_count": len(unique_combinations),
            "paths": sorted(set(map_files.values())),
        }
        credits_path.write_text(json.dumps(credits, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Updated muscle maps for {len(records)} exercises; unique maps: {len(unique_combinations)}")
        return

    ensure_source()
    source_data = json.loads((SOURCE / "exercises.json").read_text(encoding="utf-8"))
    source_by_id = {item["id"]: item for item in source_data["exercises"]}

    exercise_credits = []
    for record in records:
        source_id = MATCHES[record["id"]]
        source_exercise = source_by_id[source_id]
        available_frames = source_exercise["images"]
        start_key = "start" if "start" in available_frames else "hold"
        end_key = "end" if "end" in available_frames else start_key
        start_source = (SOURCE / available_frames[start_key]).resolve()
        end_source = (SOURCE / available_frames[end_key]).resolve()
        if not start_source.is_relative_to(SOURCE.resolve()) or not end_source.is_relative_to(SOURCE.resolve()):
            raise ValueError("Exercise image path escaped the downloaded source directory")
        movement_root.mkdir(parents=True, exist_ok=True)
        start_path = movement_root / f"{record['id']}_start.webp"
        end_path = movement_root / f"{record['id']}_end.webp"
        shutil.copyfile(start_source, start_path)
        if start_source == end_source:
            shutil.copyfile(start_source, end_path)
        else:
            shutil.copyfile(end_source, end_path)

        primary, secondary = combinations[record["id"]]
        muscle_map = map_files[(primary, secondary)]
        record["media"] = {
            **record.get("media", {}),
            "thumbnail": start_path.relative_to(ROOT).as_posix(),
            "starting_position": start_path.relative_to(ROOT).as_posix(),
            "finishing_position": end_path.relative_to(ROOT).as_posix(),
            "muscle_map": muscle_map,
            "animation": None,
            "anatomy": muscle_map,
            "verification_status": "matched to CC0 movement illustration; muscle map generated from exercise targets",
        }
        record["media_source"] = f"https://github.com/MarvinNazari/exercise-images/tree/main/images/{source_id}"
        record["media_creator"] = "MarvinNazari / Open Exercise Illustrations contributors"
        record["media_licence"] = "CC0 1.0 Universal"
        exercise_credits.append({
            "exercise_id": record["id"], "exercise": record["name"],
            "matched_illustration": source_exercise["name"], "source_id": source_id,
            "start": record["media"]["starting_position"],
            "end": record["media"]["finishing_position"],
            "source": "https://github.com/MarvinNazari/exercise-images",
            "licence": "CC0 1.0 Universal",
        })

    DATA.write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    credits = {
        "exercise_illustrations": {
            "source": "https://github.com/MarvinNazari/exercise-images",
            "licence": "CC0 1.0 Universal",
            "notes": "Illustrations are AI-generated; the source states they were checked by eye but not reviewed by a qualified coach or medical professional.",
            "exercises": exercise_credits,
        },
        "muscle_maps": {
            "source": "https://github.com/NextSolutionsStudio/anatome",
            "generator": "https://api.anatome.dev/generateImage",
            "licence": "Anatome Apache-2.0; anatomy paths by Hicham El Boussarghini, MIT",
            "primary_colour": "#DC2626",
            "secondary_colour": "#F59E0B",
            "map_count": len(unique_combinations),
            "paths": sorted(set(map_files.values())),
        },
    }
    (ROOT / "assets/data/media_credits.json").write_text(
        json.dumps(credits, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"Illustrations: {len(exercise_credits)}/{len(records)}; muscle maps: {len(unique_combinations)}")


if __name__ == "__main__":
    main()
