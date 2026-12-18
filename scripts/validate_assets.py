"""Validate REP X JSON counts, mandatory instruction fields, and asset references."""
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
items=json.loads((ROOT/"assets/data/exercises.json").read_text(encoding="utf-8"))
schedule=json.loads((ROOT/"assets/data/workout_schedule.json").read_text(encoding="utf-8"))
required=("id","name","muscle_group","primary_muscles","equipment","difficulty","classification","recommended_sets","recommended_reps_or_duration","recommended_rest","setup","starting_position","execution_steps","finishing_position","breathing","posture","common_mistakes","safety_precautions","media")
errors=[]
if len(items)!=71: errors.append(f"Expected 71 records; found {len(items)}")
if len({x.get("id") for x in items})!=len(items): errors.append("Exercise IDs are not unique")
for x in items:
    for k in required:
        if not x.get(k): errors.append(f"{x.get('id')}: missing {k}")
    for key in ("thumbnail", "starting_position", "finishing_position", "animation", "anatomy", "muscle_map"):
        p=x.get("media",{}).get(key)
        if p and not (ROOT/p).is_file(): errors.append(f"{x['id']}: missing media file {p}")
    if not isinstance(x.get("alternative_exercise_ids"), list): errors.append(f"{x['id']}: alternatives must be a list")
if schedule.get("Sunday")!=[] or schedule.get("daily_exercise")!="Dead Hang": errors.append("Sunday rest / daily Dead Hang mapping is invalid")
if errors:
    print("VALIDATION FAILED\n"+"\n".join(errors)); raise SystemExit(1)
print(f"Validated {len(items)} unique exercises; instructional fields and all linked movement/anatomy assets are present.")
illustrated=sum(1 for x in items if x["media"].get("starting_position") and x["media"].get("finishing_position"))
maps=sum(1 for x in items if x["media"].get("muscle_map"))
animation_missing=sum(1 for x in items if not x["media"].get("animation"))
print(f"Movement illustration pairs: {illustrated}/{len(items)}; highlighted muscle maps: {maps}/{len(items)}; animations not bundled: {animation_missing}.")
