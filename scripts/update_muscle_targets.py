"""Replace broad REP X muscle templates with per-exercise wger targets.

The public wger exercise-info endpoint supplies the source exercise names,
primary/secondary muscles, authors, and licenses. This script records the
source on each REP X item and applies a small set of documented corrections
where the source has missing or misleading muscle roles.
"""

from __future__ import annotations

import argparse
import json
import urllib.request
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATA_PATH = ROOT / "assets/data/exercises.json"
SOURCES_PATH = ROOT / "assets/data/muscle_target_sources.json"
LICENSE_PATH = ROOT / "assets/licenses/WGER_MUSCLE_DATA_ATTRIBUTION.txt"
API_URL = "https://wger.de/api/v2/exerciseinfo/?language=2&limit=100"
LICENSE_BY_SPOK = "https://creativecommons.org/licenses/by-sa/"

# Source exercise ID chosen to match each REP X movement.
WGER_IDS = {
    "chest_01": 73, "chest_02": 538, "chest_03": 185, "chest_04": 75,
    "chest_05": 537, "chest_06": 238, "chest_07": 323, "chest_08": 1904,
    "chest_09": 379, "chest_10": 1551,
    "back_01": 723, "back_02": 1127, "back_03": 1117, "back_04": 2762,
    "back_05": 81, "back_06": 919, "back_07": 475, "back_08": 1929,
    "back_09": 1726, "back_10": 1283, "back_11": 1492, "back_12": 1348,
    "biceps_01": 91, "biceps_02": 94, "biceps_03": 1012, "biceps_04": 272,
    "biceps_05": 465, "biceps_06": 202, "biceps_07": 95, "biceps_08": 204,
    "biceps_09": 495, "biceps_10": 1465,
    "triceps_01": 1900, "triceps_02": 805, "triceps_03": 1185,
    "triceps_04": 211, "triceps_05": 1513, "triceps_06": 246,
    "triceps_07": 76, "triceps_08": 194, "triceps_09": 655, "triceps_10": 1969,
    "shoulders_01": 567, "shoulders_02": 566, "shoulders_03": 543,
    "shoulders_04": 2724, "shoulders_05": 1378, "shoulders_06": 256,
    "shoulders_07": 20, "shoulders_08": 139, "shoulders_09": 222,
    "shoulders_10": 1825,
    "legs_01": 1801, "legs_02": 2749, "legs_03": 369, "legs_04": 366,
    "legs_05": 365, "legs_06": 507, "legs_07": 206, "legs_08": 988,
    "legs_09": 622, "legs_10": 590,
    "abs_01": 167, "abs_02": 1772, "abs_03": 377, "abs_04": 283,
    "abs_05": 173, "abs_06": 1193, "abs_07": 458, "abs_08": 1412,
    "dead_hang_01": 182,
}

# wger's English names map to the anatomical labels used by REP X and its maps.
MUSCLE_LABELS = {
    "Abs": "rectus abdominis",
    "Biceps": "biceps brachii",
    "Brachialis": "brachialis",
    "Calves": "calves",
    "Chest": "pectoralis major",
    "Glutes": "gluteals",
    "Hamstrings": "hamstrings",
    "Lats": "latissimus dorsi",
    "Obliquus externus abdominis": "obliques",
    "Quads": "quadriceps",
    "Serratus anterior": "serratus anterior",
    "Shoulders": "deltoid",
    "Soleus": "soleus",
    "Trapezius": "trapezius",
    "Triceps": "triceps brachii",
}
ANATOMICAL_NAMES = {
    "Anterior deltoid": "anterior deltoid",
    "Gluteus maximus": "gluteus maximus",
    "Rectus abdominis": "rectus abdominis",
    "Latissimus dorsi": "latissimus dorsi",
    "Quadriceps femoris": "quadriceps",
    "Triceps brachii": "triceps brachii",
    "Biceps brachii": "biceps brachii",
    "Pectoralis major": "pectoralis major",
    "Biceps femoris": "hamstrings",
    "Trapezius": "trapezius",
    "Obliquus externus abdominis": "external obliques",
    "Gastrocnemius": "gastrocnemius",
    "Brachialis": "brachialis",
    "Serratus anterior": "serratus anterior",
    "Soleus": "soleus",
}

# Each override records the corrected roles and why the API assignment was
# changed. Unlisted entries retain their wger primary/secondary assignments.
EDITORIAL_OVERRIDES = {
    "back_02": {
        "primary": ["latissimus dorsi"],
        "secondary": ["biceps brachii", "brachialis"],
        "note": "Added the elbow flexors assisting the close-grip supinated pulldown.",
    },
    "back_03": {
        "primary": ["latissimus dorsi"],
        "secondary": ["biceps brachii", "trapezius", "rhomboids"],
        "note": "Added the scapular retractors engaged in the horizontal row.",
    },
    "back_04": {
        "primary": ["latissimus dorsi"],
        "secondary": ["biceps brachii", "trapezius", "rhomboids", "erector spinae"],
        "note": "Added scapular retractors and spinal stabilizers for the bent-over row.",
    },
    "back_05": {
        "primary": ["latissimus dorsi"],
        "secondary": ["biceps brachii", "trapezius", "rhomboids"],
        "note": "Added the elbow flexors and scapular retractors engaged in the row.",
    },
    "back_06": {
        "primary": ["latissimus dorsi"],
        "secondary": ["biceps brachii", "trapezius", "rhomboids"],
        "note": "Moved trapezius to supporting role and added rhomboids for the T-bar row.",
    },
    "back_10": {
        "primary": ["latissimus dorsi"],
        "secondary": ["biceps brachii", "trapezius", "rhomboids"],
        "note": "Separated the row's main back target from the assisting elbow flexors and scapular retractors.",
    },
    "back_11": {
        "primary": ["latissimus dorsi"],
        "secondary": ["trapezius", "rhomboids", "biceps brachii"],
        "note": "Added the scapular retractors and elbow flexors assisting the machine high row.",
    },
    "back_12": {
        "primary": ["erector spinae"],
        "secondary": ["gluteals", "hamstrings"],
        "note": "The matched wger entry has no assigned muscles; targets were supplied for a standard back extension.",
    },
    "biceps_04": {
        "primary": ["brachialis", "brachioradialis"],
        "secondary": ["biceps brachii"],
        "note": "Emphasized brachialis and brachioradialis for the neutral-grip hammer curl.",
    },
    "biceps_05": {
        "primary": ["biceps brachii"],
        "secondary": ["brachialis"],
        "note": "Promoted the source's secondary biceps assignment and added the elbow flexor assisting preacher curls.",
    },
    "biceps_06": {
        "primary": ["biceps brachii"],
        "secondary": ["brachialis"],
        "note": "Promoted the source's secondary biceps assignment; the source had no primary assignment.",
    },
    "biceps_09": {
        "primary": ["brachioradialis", "brachialis"],
        "secondary": ["biceps brachii"],
        "note": "Corrected the reverse-grip curl emphasis toward brachioradialis and brachialis.",
    },
    "biceps_10": {
        "primary": ["biceps brachii"],
        "secondary": ["brachialis"],
        "note": "Added the elbow flexor assisting spider curls.",
    },
    "triceps_01": {
        "primary": ["triceps brachii"],
        "secondary": [],
        "note": "Removed an unrelated latissimus assignment from cable rope pushdowns.",
    },
    "triceps_04": {
        "primary": ["triceps brachii"],
        "secondary": ["deltoid"],
        "note": "Removed chest from the supporting targets; the overhead position uses the deltoid for stabilization.",
    },
    "shoulders_02": {
        "primary": ["anterior deltoid"],
        "secondary": ["triceps brachii"],
        "note": "Added the elbow extensors that assist the overhead press.",
    },
    "shoulders_04": {
        "primary": ["lateral deltoid"],
        "secondary": ["supraspinatus", "trapezius"],
        "note": "Corrected the broad shoulder label to the lateral deltoid emphasis of a dumbbell lateral raise.",
    },
    "shoulders_05": {
        "primary": ["lateral deltoid"],
        "secondary": ["supraspinatus", "trapezius"],
        "note": "Corrected the broad shoulder label to the lateral deltoid emphasis of a cable lateral raise.",
    },
    "shoulders_06": {
        "primary": ["anterior deltoid"],
        "secondary": [],
        "note": "Specified the anterior deltoid targeted by a front raise.",
    },
    "shoulders_08": {
        "primary": ["posterior deltoid"],
        "secondary": ["trapezius", "rhomboids"],
        "note": "Specified the rear deltoid and scapular retractors for a reverse pec-deck movement.",
    },
    "shoulders_09": {
        "primary": ["posterior deltoid", "trapezius"],
        "secondary": ["rhomboids", "biceps brachii"],
        "note": "The matched wger face-pull entry has no assigned muscles; targets were supplied for the rope face pull.",
    },
    "shoulders_10": {
        "primary": ["posterior deltoid"],
        "secondary": ["trapezius", "rhomboids"],
        "note": "Specified the rear deltoid and scapular retractors for a bent-over rear-delt fly.",
    },
    "legs_01": {
        "primary": ["quadriceps", "gluteals"],
        "secondary": ["hamstrings", "calves", "rectus abdominis"],
        "note": "Prioritized quadriceps and gluteals for a standard squat; hamstrings, calves, and trunk assist.",
    },
    "legs_06": {
        "primary": ["hamstrings", "gluteus maximus"],
        "secondary": ["erector spinae"],
        "note": "Reclassified spinal extensors as stabilizers for the Romanian deadlift; removed trapezius from the source assignment.",
    },
    "legs_10": {
        "primary": ["soleus"],
        "secondary": ["gastrocnemius"],
        "note": "The source only listed general calves as a secondary target; seated raises emphasize the soleus.",
    },
    "abs_03": {
        "primary": ["rectus abdominis"],
        "secondary": ["hip flexors"],
        "note": "Added the hip flexors that assist straight-leg raises.",
    },
    "abs_01": {
        "primary": ["rectus abdominis"],
        "secondary": [],
        "note": "Removed a non-target serratus assignment from the standard crunch.",
    },
    "abs_04": {
        "primary": ["rectus abdominis"],
        "secondary": ["hip flexors"],
        "note": "Added the hip flexors that assist hanging knee raises.",
    },
    "abs_06": {
        "primary": ["obliques"],
        "secondary": ["rectus abdominis"],
        "note": "Corrected a broad latissimus assignment; trunk rotation primarily loads the obliques.",
    },
    "abs_07": {
        "primary": ["rectus abdominis", "obliques"],
        "secondary": ["deltoid", "gluteals"],
        "note": "Removed unrelated arm and thigh assignments from the plank and listed the trunk and shoulder stabilizers.",
    },
    "abs_08": {
        "primary": ["rectus abdominis"],
        "secondary": ["obliques"],
        "note": "Added the obliques that assist the bicycle crunch's alternating trunk rotation.",
    },
    "dead_hang_01": {
        "primary": ["forearm flexors", "grip muscles"],
        "secondary": ["latissimus dorsi", "deltoid"],
        "note": "The matched wger entry has no assigned muscles; grip and shoulder-girdle support were supplied for the dead hang.",
    },
}


def fetch_all() -> list[dict]:
    url: str | None = API_URL
    rows: list[dict] = []
    while url:
        request = urllib.request.Request(url, headers={"User-Agent": "REP-X/1.0 muscle-data attribution"})
        with urllib.request.urlopen(request, timeout=45) as response:
            payload = json.loads(response.read().decode("utf-8"))
        rows.extend(payload["results"])
        url = payload.get("next")
    return rows


def english_name(row: dict) -> str:
    for translation in row.get("translations", []):
        if translation.get("language") == 2 and translation.get("name"):
            return translation["name"]
    return ""


def labels(muscles: list[dict]) -> list[str]:
    result = []
    for muscle in muscles:
        anatomical_name = muscle.get("name", "").strip()
        english_name = muscle.get("name_en", "").strip()
        label = ANATOMICAL_NAMES.get(anatomical_name)
        if not label:
            label = MUSCLE_LABELS.get(english_name, english_name.lower()) if english_name else ""
        if label and label not in result:
            result.append(label)
    return result


def license_url(license_info: dict) -> str:
    url = license_info.get("url")
    if url:
        return url
    short_name = license_info.get("short_name", "")
    if short_name == "CC0":
        return "https://creativecommons.org/publicdomain/zero/1.0/"
    version = short_name.removeprefix("CC-BY-SA ").replace(" ", ".")
    return f"{LICENSE_BY_SPOK}{version}/deed.en"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", type=Path, help="Use a saved wger API response instead of fetching it")
    args = parser.parse_args()

    source_rows = json.loads(args.input.read_text(encoding="utf-8")) if args.input else fetch_all()
    by_id = {row["id"]: row for row in source_rows}
    records = json.loads(DATA_PATH.read_text(encoding="utf-8"))
    if len(records) != 71 or set(WGER_IDS) != {item["id"] for item in records}:
        raise ValueError("The wger match table must cover every REP X exercise exactly once.")

    credits = []
    for record in records:
        source_id = WGER_IDS[record["id"]]
        source = by_id.get(source_id)
        if source is None:
            raise ValueError(f"wger exercise {source_id} is missing from the downloaded API data")
        source_name = english_name(source)
        if not source_name:
            raise ValueError(f"wger exercise {source_id} has no English exercise name")

        primary = labels(source.get("muscles", []))
        secondary = [muscle for muscle in labels(source.get("muscles_secondary", [])) if muscle not in primary]
        changes = "Muscle labels normalized to anatomical names used in REP X."
        override = EDITORIAL_OVERRIDES.get(record["id"])
        if override:
            primary = override["primary"]
            secondary = [muscle for muscle in override["secondary"] if muscle not in primary]
            changes = override["note"]
        elif not primary and secondary:
            primary = secondary
            secondary = []
            changes = "Promoted the source's only assigned muscles to primary because no primary targets were supplied."
        elif not primary:
            raise ValueError(f"{record['id']} needs an explicit correction because wger has no muscle targets")

        record["primary_muscles"] = primary
        record["secondary_muscles"] = secondary
        license_info = source.get("license") or {}
        attribution = {
            "source": "wger exercise database",
            "source_exercise_id": source_id,
            "source_exercise_name": source_name,
            "source_url": f"https://wger.de/api/v2/exerciseinfo/{source_id}/",
            "creator": source.get("license_author") or "wger community contributor",
            "license": license_info.get("short_name") or "Unknown",
            "license_url": license_url(license_info),
            "changes": changes,
        }
        record["muscle_target_source"] = attribution
        record["content_references"] = [
            reference for reference in record.get("content_references", [])
            if reference.get("type") != "muscle_targets"
        ] + [{"type": "muscle_targets", **attribution}]
        credits.append({"rep_x_exercise_id": record["id"], **attribution})

    DATA_PATH.write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    source_document = {
        "title": "REP X muscle target source and attribution list",
        "source_dataset": "wger public exercise-info API",
        "api_endpoint": "https://wger.de/api/v2/exerciseinfo/?language=2",
        "api_documentation": "https://wger.readthedocs.io/en/latest/api/api.html",
        "method": "Matched each REP X movement to a wger exercise. English primary and secondary muscle assignments were normalized; listed records include documented REP X corrections for empty, overly broad, or misleading assignments.",
        "license_note": "wger licenses are attached per source record because licenses vary. CC BY-SA records remain under their source version; CC0 records remain CC0.",
        "exercises": credits,
    }
    SOURCES_PATH.write_text(json.dumps(source_document, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    LICENSE_PATH.write_text(
        "REP X muscle target data attribution\n"
        "======================================\n\n"
        "Muscle target names and source assignments were adapted from individual exercise records in the wger public exercise database.\n"
        "Each matching source exercise, creator, source URL, license, and REP X changes are listed in assets/data/muscle_target_sources.json and on each exercise record.\n"
        "Source records carry their own license. The selected records include CC BY-SA 3.0, CC BY-SA 4.0, and CC0.\n"
        "CC BY-SA 3.0: https://creativecommons.org/licenses/by-sa/3.0/\n"
        "CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/\n"
        "CC0 1.0: https://creativecommons.org/publicdomain/zero/1.0/\n"
        "The REP X target assignments are normalized and, where noted, edited for clearer anatomical roles.\n",
        encoding="utf-8",
    )
    print(f"Updated {len(records)} exercises with per-exercise wger muscle sources and attribution.")
    print(f"Editorial corrections recorded: {len(EDITORIAL_OVERRIDES)}")


if __name__ == "__main__":
    main()
