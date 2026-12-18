from copy import deepcopy
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[2]
LOCALES = ("en", "hi", "hinglish")


def loc(en, hi, hinglish):
    return dict(zip(LOCALES, (en, hi, hinglish), strict=True))


def translated(template, **values):
    return {
        language: template[language].format(**{
            key: value[language] for key, value in values.items()
        }) for language in LOCALES
    }


def reps(sets, count):
    return loc(f"{sets} × {count} controlled reps",
               f"{sets} सेट × {count} नियंत्रित रेप",
               f"{sets} sets × {count} controlled reps")


def hold(sets, seconds):
    return loc(f"{sets} × {seconds} second holds",
               f"{sets} सेट × {seconds} सेकंड पकड़",
               f"{sets} sets × {seconds} second holds")


COACH_CHECK = loc("Coach checks the position and exit",
                  "कोच से मुद्रा और बाहर आने की जाँच",
                  "Coach position aur exit check kare")
COACH_ONLY = loc(
    "Work with a qualified coach on rated equipment. Progress only after they check your position and exit.",
    "प्रमाणित उपकरण पर योग्य कोच के साथ अभ्यास करें। मुद्रा और बाहर आने की जाँच के बाद ही आगे बढ़ें।",
    "Rated equipment par qualified coach ke saath practice karo. Coach position aur exit check kare tab aage badho.",
)
CONTROL = loc(
    "Keep the same body position from the first attempt to the last and return under control.",
    "पहली से आखिरी कोशिश तक शरीर की स्थिति एक जैसी रखें और धीरे वापस आएँ।",
    "Pehli se aakhri attempt tak body position same rakho aur control se waapas aao.",
)
ADVANCE = loc(
    "Meet this goal with consistent form and a controlled exit before moving on.",
    "आगे बढ़ने से पहले सही मुद्रा और सुरक्षित वापसी के साथ यह लक्ष्य पूरा करें।",
    "Aage badhne se pehle steady form aur controlled exit ke saath goal poora karo.",
)
PRACTICE = loc(
    "Start at a stage you can control. Keep each set short enough to maintain the position.",
    "उस चरण से शुरू करें जिसे आप संभाल सकें। उतनी देर अभ्यास करें जितनी देर मुद्रा सही रहे।",
    "Us stage se start karo jo control mein ho. Set utna hi rakho jitne der form steady ho.",
)
LOCAL_SETUP = loc(
    "Use a firm, clear space. Use only securely mounted equipment where needed.",
    "सख्त, खाली जगह चुनें। ज़रूरत हो तो केवल मज़बूती से लगा उपकरण इस्तेमाल करें।",
    "Firm aur clear jagah use karo. Zarurat par securely fitted equipment hi use karo.",
)
CHECK = loc(
    "Check the equipment, the easiest stage, and a controlled way to stop before training.",
    "अभ्यास से पहले उपकरण, सबसे आसान चरण और सुरक्षित तरीके से रुकने की जाँच करें।",
    "Training se pehle equipment, easiest stage aur control se rukne ka tareeka check karo.",
)
EQUIPMENT = {
    "Floor": loc("Non-slip floor", "न फिसलने वाला फर्श", "Non-slip floor"),
    "Wall": loc("Clear wall", "खाली दीवार", "Clear wall"),
    "Stable bench": loc("Stable bench or box", "स्थिर बेंच या बॉक्स", "Stable bench ya box"),
    "Pull-up bar": loc("Secure pull-up bar", "मज़बूत पुल-अप बार", "Secure pull-up bar"),
    "Low bar": loc("Secure low bar", "मज़बूत निचला बार", "Secure low bar"),
    "Parallel bars": loc("Stable parallel bars", "स्थिर पैरेलल बार", "Stable parallel bars"),
    "Rings": loc("Load-rated rings and anchor", "भार सहने वाले रिंग और मज़बूत माउंट", "Rated rings aur strong anchor"),
    "Parallettes": loc("Stable parallettes", "स्थिर पैरेललेट", "Stable parallettes"),
    "Vertical pole": loc("Secure vertical pole", "मज़बूत खड़ा पोल", "Secure upright pole"),
    "Mat": loc("Landing mat", "लैंडिंग मैट", "Landing mat"),
}


def step(id_, name, instructions, goal, demo=None, *, level="Building",
         purpose=None, mistake=None, coach=False):
    return {
        "id": id_,
        "title": name,
        "steps": instructions,
        "goal": goal,
        "criteria": goal,
        "demo": demo or id_,
        "level": level,
        "focus": purpose,
        "mistake": mistake,
        "unlock": COACH_ONLY if coach else ADVANCE,
    }


def finish_stages(stages, mistake):
    purposes = (
        loc("Learn the setup and the starting position.",
            "सेटअप और शुरुआत की मुद्रा सीखें।", "Setup aur start position seekho."),
        loc("Build control before increasing the difficulty.",
            "कठिनाई बढ़ाने से पहले नियंत्रण बनाएँ।", "Difficulty badhane se pehle control banao."),
        loc("Practice this variation with consistent form.",
            "इस रूप का अभ्यास सही मुद्रा के साथ करें।", "Is variation ko steady form ke saath karo."),
    )
    return [{
        **stage,
        "focus": stage["focus"] or purposes[min(i, len(purposes) - 1)],
        "mistake": stage["mistake"] or mistake,
    } for i, stage in enumerate(stages)]


def guide(order, id_, name, category, level, equipment, muscles, supports,
          intro, mistakes, refs, stages, *, demo=None, risk="standard",
          aliases=(), coach_only=False):
    stages = finish_stages(stages, mistakes)
    first, last = stages[0], stages[-1]
    equipment_text = {
        language: " · ".join(EQUIPMENT[item][language] for item in equipment)
        for language in LOCALES
    }
    return {
        "id": id_, "order": order, "name": name["en"], "displayNames": name,
        "alternativeNames": list(aliases) or [name["en"]],
        "category": category, "difficulty": level, "risk": risk,
        "coachLedOnly": coach_only, "compact": True,
        "equipment": equipment, "sourceIds": refs,
        "demoAction": demo or last["demo"],
        "content": {
            "intro": intro, "appearance": last["steps"], "benefits": last["focus"],
            "primary_muscles": muscles, "supporting_muscles": supports,
            "equipment_detail": equipment_text,
            "alternatives": first["title"], "beginner_start": first["steps"],
            "prerequisites": first["goal"],
            "mobility": LOCAL_SETUP, "control": CONTROL, "readiness": CHECK,
            "steps": last["steps"], "supporting_exercises": first["title"],
            "practice": COACH_ONLY if coach_only else PRACTICE,
            "mistakes": mistakes, "corrections": CONTROL,
            "advancement": COACH_ONLY if coach_only else ADVANCE,
            "easier": first["title"], "harder": last["title"],
            "safety": COACH_ONLY if risk != "standard" else LOCAL_SETUP,
        },
        "stages": stages,
    }


def extend(base, order, id_, name, *, stages=(), insert_before=None, refs=(),
           aliases=(), demo=None, level=None):
    skill = deepcopy(base[id_])
    skill.update(order=order, name=name["en"], displayNames=name)
    skill["sourceIds"] = list(dict.fromkeys([*skill["sourceIds"], *refs]))
    skill["alternativeNames"] = list(dict.fromkeys([
        base[id_]["name"], *skill["alternativeNames"], *aliases,
    ]))
    at = len(skill["stages"])
    if insert_before:
        at = next(i for i, item in enumerate(skill["stages"]) if item["id"] == insert_before)
    skill["stages"][at:at] = finish_stages(stages, BASE_MISTAKE)
    if demo is not None:
        skill["demoAction"] = demo
    if level is not None:
        skill["difficulty"] = level
    return skill


BASE_MISTAKE = loc(
    "Don't increase the difficulty if you lose the position or rush the return.",
    "मुद्रा बिगड़े या वापसी में जल्दी हो तो कठिनाई न बढ़ाएँ।",
    "Position bigde ya return jaldi ho to difficulty mat badhao.",
)
