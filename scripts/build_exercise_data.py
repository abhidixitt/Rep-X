"""Generate the bundled, structured REP X exercise catalogue.

Run with: python scripts/build_exercise_data.py
The exercise names and weekly split are maintained here as the source of truth.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GROUPS = {
    "Chest": ["Flat Barbell Bench Press", "Incline Barbell Bench Press", "Decline Barbell Bench Press", "Flat Dumbbell Press", "Incline Dumbbell Press", "Dumbbell Fly", "Cable Crossover", "Pec Deck Fly", "Machine Chest Press", "Push-Ups"],
    "Back": ["Wide-Grip Lat Pulldown", "Close-Grip Lat Pulldown", "Seated Cable Row", "Bent-Over Barbell Row", "Single-Arm Dumbbell Row", "T-Bar Row", "Pull-Ups", "Assisted Pull-Ups", "Straight-Arm Pulldown", "Chest-Supported Row", "Machine High Row", "Back Extension"],
    "Biceps": ["Standing Barbell Curl", "EZ-Bar Curl", "Alternating Dumbbell Curl", "Hammer Curl", "Preacher Curl", "Concentration Curl", "Cable Curl", "Incline Dumbbell Curl", "Reverse Curl", "Spider Curl"],
    "Triceps": ["Rope Pushdown", "Straight-Bar Pushdown", "V-Bar Pushdown", "Overhead Dumbbell Extension", "Overhead Cable Extension", "EZ-Bar Skull Crusher", "Close-Grip Bench Press", "Parallel-Bar Triceps Dips", "Dumbbell Kickback", "Single-Arm Cable Pushdown"],
    "Shoulders": ["Seated Dumbbell Shoulder Press", "Barbell Overhead Press", "Machine Shoulder Press", "Dumbbell Lateral Raise", "Cable Lateral Raise", "Dumbbell Front Raise", "Arnold Press", "Reverse Pec Deck Fly", "Rope Face Pull", "Bent-Over Rear Delt Fly"],
    "Legs": ["Barbell Squat", "Leg Press", "Leg Extension", "Seated Leg Curl", "Lying Leg Curl", "Romanian Deadlift", "Walking Lunges", "Bulgarian Split Squat", "Standing Calf Raise", "Seated Calf Raise"],
    "Abs": ["Crunches", "Reverse Crunches", "Lying Leg Raises", "Hanging Knee Raises", "Cable Crunches", "Russian Twists", "Forearm Plank", "Bicycle Crunches"],
    "Dead Hang": ["Dead Hang"],
}
MUSCLES = {
    "Chest": ["pectoralis major"], "Back": ["latissimus dorsi", "trapezius", "rhomboids"],
    "Biceps": ["biceps brachii", "brachialis"], "Triceps": ["triceps brachii"],
    "Shoulders": ["deltoid"], "Legs": ["quadriceps", "hamstrings", "gluteals", "calves"],
    "Abs": ["rectus abdominis", "obliques"], "Dead Hang": ["forearm flexors", "grip muscles"],
}
SYNONYMS = {
    "Flat Barbell Bench Press": "Barbell bench press", "Incline Barbell Bench Press": "Incline bench press",
    "Decline Barbell Bench Press": "Decline bench press", "Flat Dumbbell Press": "Dumbbell bench press",
    "Incline Dumbbell Press": "Incline dumbbell bench press", "Dumbbell Fly": "Dumbbell chest fly",
    "Cable Crossover": "Cable fly", "Pec Deck Fly": "Machine chest fly", "Push-Ups": "Push-up",
    "Wide-Grip Lat Pulldown": "Wide grip pulldown", "Close-Grip Lat Pulldown": "Close grip pulldown",
    "Seated Cable Row": "Low cable row", "Bent-Over Barbell Row": "Barbell bent over row",
    "Single-Arm Dumbbell Row": "One arm dumbbell row", "Pull-Ups": "Pull-up", "Dead Hang": "Passive bar hang",
}

def equipment(name):
    n = name.lower()
    for needle, value in [("dumbbell", "Dumbbell"), ("barbell", "Barbell"), ("ez-bar", "EZ-Bar"),
        ("cable", "Cable"), ("pushdown", "Cable"), ("pulldown", "Cable"), ("face pull", "Cable"),
        ("machine", "Machine"), ("pec deck", "Machine"), ("leg press", "Machine"),
        ("leg extension", "Machine"), ("leg curl", "Machine")]:
        if needle in n: return value
    if name == "T-Bar Row": return "Barbell"
    return "Bodyweight"

def body(name, group):
    low = name.lower()
    if group == "Chest":
        setup = "Lie on the bench with feet planted and shoulder blades gently set against the pad. Grip the bar just outside shoulder width, or hold the dumbbells over the chest with wrists stacked."
        start = "Begin with the load over the mid-chest and elbows angled comfortably below shoulder level. For fly variations, keep a soft bend in the elbows and hands above the chest."
        execution = "Lower with control toward the mid-chest, then press the load back over the shoulders without bouncing. On fly patterns, open the arms in a wide arc only as far as the shoulders remain comfortable, then bring the hands together above the chest."
        finish = "Finish with the load stable over the chest and elbows not forcefully locked. Keep the shoulder blades supported throughout."
    elif group == "Back":
        setup = "Set the seat, pad, or stance so the torso is supported and the handle can be reached without rounding the spine. Brace the trunk and keep the neck aligned."
        start = "Start with arms extended in a comfortable stretch and shoulders controlled rather than shrugged. For unsupported rows, hinge at the hips and keep the back neutral."
        execution = "Draw the elbow or elbows toward the torso, guiding the handle toward the lower ribs or hip as the exercise path allows. Pause briefly, then return slowly until the arms lengthen without losing trunk position."
        finish = "Finish tall or firmly supported, with the load controlled and no twisting or momentum."
    elif group == "Biceps":
        setup = "Stand or sit with feet stable, ribs stacked over the pelvis, and the selected handle held with a comfortable grip. Keep upper arms close to the torso unless the incline or preacher bench supports them."
        start = "Begin with arms long but not forcefully locked. Keep wrists straight and shoulders relaxed."
        execution = "Bend the elbows to raise the hand or handle toward the shoulder while keeping the upper arm quiet. Lower slowly to the starting range; do not swing the trunk or roll the wrists."
        finish = "Return to a controlled long-arm position and reset posture before the next repetition."
    elif group == "Triceps":
        setup = "Secure the cable, bar, dumbbell, or bench position before loading. Stand or lie with a stable base and brace lightly through the trunk."
        start = "Position the upper arms so the elbow joints can bend freely. Keep wrists aligned with the forearms and shoulders comfortable."
        execution = "Extend the elbows smoothly against the resistance while keeping upper arms steady where the exercise allows. Return under control through a comfortable bend; avoid bouncing or forcing a deep stretch."
        finish = "Reach a controlled elbow extension without snapping or locking aggressively, then maintain balance and shoulder position."
    elif group == "Shoulders":
        setup = "Choose a stable seated or standing position. Brace lightly, keep ribs from flaring, and hold the dumbbells or handle with wrists stacked over the forearms."
        start = "Set the arms in the exercise's natural start path: beside the torso for raises, near shoulder level for presses, or in front for rear-delt movements."
        execution = "Move the arms through a smooth, pain-free arc. For presses, guide the load overhead without leaning back; for raises, lead with the elbows and stop around shoulder height if comfortable. Lower slowly."
        finish = "Return to the same controlled start position, keeping the neck relaxed and avoiding shrugging or torso swing."
    elif group == "Legs":
        setup = "Set the rack, machine, or floor space before starting. Place feet about hip to shoulder width as the movement suits you; brace the trunk and keep the whole foot supported."
        start = "Begin with knees and hips softly unlocked. For hinges, send hips back with a neutral spine; for squats and presses, keep knees tracking in line with the toes."
        execution = "Lower only to a depth you can control while maintaining balance and comfortable joint alignment. Drive through the feet to return; for curls or extensions, move at the knee without lifting the hips from the pad."
        finish = "Stand or return to the machine without snapping the knees into lockout. Reset balance before the next repetition."
    elif group == "Abs":
        setup = "Use a stable mat, bench, or cable attachment and keep the head and neck relaxed. Brace gently as if preparing for a cough."
        start = "Set the pelvis and ribs in a comfortable stacked position. For leg movements, keep the lower back supported rather than allowing it to arch."
        execution = "Curl or rotate through the trunk in a small controlled range, or move the legs only as far as the pelvis stays steady. Avoid pulling on the head and use a slow return."
        finish = "Pause with the trunk braced, then return to the starting position without dropping the legs or using momentum."
    else:
        setup = "Use a stable pull-up bar rated for bodyweight and check that it is securely mounted. Position a step beneath it so you can reach and leave the bar safely."
        start = "Take a comfortable overhand or neutral grip around shoulder width. Let the arms lengthen while keeping the shoulders gently engaged rather than forcing them into an extreme stretch."
        execution = "Lift the feet from the step and hold a steady, pain-free hang. Breathe normally; keep the body quiet and avoid swinging. A supported hang keeps some weight through the feet."
        finish = "Place the feet back on the step before releasing the grip. Do not drop suddenly from the bar."
    if "incline" in low: execution += " Use a modest bench angle and keep the wrists stacked above the forearms."
    if "decline" in low: execution += " Secure the legs on the decline bench before unracking, and use a spotter for challenging loads."
    if "single-arm" in low or "one-arm" in low or "alternating" in low: execution += " Work one side at a time and resist rotation through the trunk."
    if "overhead" in low or "skull crusher" in low: execution += " Keep the upper arms steady and choose a range that does not pinch the shoulders or elbows."
    if "lunge" in low or "split squat" in low: execution += " Use a stance long enough to keep balance, and let each knee track in the direction of its toes."
    if "plank" in low: execution = "Hold a straight line from head through hips to heels, breathe steadily, and stop the hold as soon as the low back sags or the shoulders become uncomfortable."
    if "dead hang" in low: execution = "Start with a short, comfortable interval and step down before grip fatigue causes an uncontrolled drop. Reduce bodyweight support gradually only if the position remains comfortable."
    breath = "Breathe out during the lifting or effort phase and breathe in during the controlled return. Do not hold your breath for long repetitions."
    posture = "Keep the neck neutral, move without bouncing, and stop the set when you can no longer maintain a comfortable range and stable posture."
    mistakes = f"Common errors include rushing the lowering phase, using momentum, and changing the intended path of the {name.lower()} to move a heavier load. Avoid forcing range or letting discomfort become pain."
    safety = "Use a conservative load while learning the movement. Secure adjustable equipment, keep the workout area clear, and stop for sharp pain, numbness, or dizziness. Ask a qualified coach for in-person help when unsure."
    return setup, start, execution, finish, breath, posture, mistakes, safety

def main():
    rows = []
    for group, names in GROUPS.items():
        for number, name in enumerate(names, 1):
            setup, start, execute, finish, breath, posture, mistakes, safety = body(name, group)
            equipment_name = equipment(name)
            compound = group in ("Chest", "Back", "Legs") and not any(x in name.lower() for x in ("fly", "extension", "curl", "raise", "pulldown", "pushdown"))
            if name in ("Dead Hang", "Forearm Plank"): compound = False
            reps = "20–40 seconds" if name == "Dead Hang" else ("20–45 seconds" if name == "Forearm Plank" else "8–12")
            rows.append({
                "id": f"{group.lower().replace(' ', '_')}_{number:02d}", "name": name,
                "alternative_names": [SYNONYMS[name]] if name in SYNONYMS else [],
                "muscle_group": group, "primary_muscles": MUSCLES[group],
                "secondary_muscles": ["core stabilizers"] if group not in ("Abs", "Dead Hang") else [],
                "equipment": equipment_name, "difficulty": "Beginner" if name in ("Push-Ups", "Crunches", "Forearm Plank", "Dead Hang", "Machine Chest Press", "Leg Press") else "Intermediate",
                "classification": "Compound" if compound else "Isolation / accessory", "recommended_sets": "3", "recommended_reps_or_duration": reps,
                "recommended_rest": "60–120 seconds", "setup": setup, "starting_position": start,
                "execution_steps": [execute], "finishing_position": finish, "breathing": breath,
                "posture": posture, "common_mistakes": mistakes, "safety_precautions": safety,
                "alternative_exercise_ids": [], "media": {"thumbnail": None, "starting_position": None, "finishing_position": None, "animation": None, "anatomy": None, "verification_status": "unavailable"},
                "content_references": [], "media_source": None, "media_creator": None, "media_licence": None,
            })
    by_group = {group: [r for r in rows if r["muscle_group"] == group] for group in GROUPS}
    for group, members in by_group.items():
        for row in members:
            row["alternative_exercise_ids"] = [r["id"] for r in members if r["id"] != row["id"]][:3]
    by_id = {row["id"]: row for row in rows}
    by_id["dead_hang_01"]["alternative_exercise_ids"] = ["back_07", "back_08"]
    out = ROOT / "assets/data/exercises.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(rows, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    schedule = {"Monday": ["Legs", "Shoulders"], "Tuesday": ["Back", "Biceps"], "Wednesday": ["Chest", "Triceps"], "Thursday": ["Shoulders", "Abs"], "Friday": ["Back", "Biceps"], "Saturday": ["Chest", "Triceps"], "Sunday": [], "daily_exercise": "Dead Hang"}
    (ROOT / "assets/data/workout_schedule.json").write_text(json.dumps(schedule, indent=2) + "\n", encoding="utf-8")
    assert len(rows) == 71 and len({r["id"] for r in rows}) == 71
    print(f"Wrote {len(rows)} unique exercises to {out.relative_to(ROOT)}")

if __name__ == "__main__": main()
