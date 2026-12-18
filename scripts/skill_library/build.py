"""Build the three-tier academy catalog while preserving the first seven guides."""

import json
from pathlib import Path

import advanced
import foundations
import intermediate
from catalog import ROOT
from sources import DEMOS, SOURCES

DATA = ROOT / "assets" / "data"


def read(name):
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def main():
    original = read("skill_academy_v1.json")
    base = {entry["id"]: entry for entry in original["skills"]}
    paths = foundations.paths(base) + intermediate.paths(base) + advanced.paths(base)
    # The authoring script files predate the generated catalogue and its Hindi
    # literals were double-encoded. Repair only the affected Hindi fields at
    # generation time, leaving English/Hinglish text and source metadata intact.
    def repair(value):
        if isinstance(value, str):
            for _ in range(2):
                try:
                    fixed = value.encode("latin-1").decode("utf-8")
                except (UnicodeEncodeError, UnicodeDecodeError):
                    break
                if fixed == value:
                    break
                value = fixed
            return value
        if isinstance(value, list):
            return [repair(item) for item in value]
        if isinstance(value, dict):
            return {key: repair(item) for key, item in value.items()}
        return value

    paths = repair(paths)
    assert [path["order"] for path in paths] == list(range(1, 37))
    assert len({path["id"] for path in paths}) == len(paths)
    old_demos = read("skill_demos.json")
    known_sources = {entry["id"] for entry in read("skill_sources.json")["sources"]} | SOURCES.keys()
    known_demos = old_demos.keys() | DEMOS.keys()
    for path in paths:
        assert set(path["sourceIds"]) <= known_sources, path["id"]
        used_demos = {path["demoAction"], *(stage["demo"] for stage in path["stages"])}
        assert used_demos <= known_demos, (path["id"], used_demos - known_demos)

    output = {"version": 3, "skills": paths, "sources": SOURCES, "demos": DEMOS}
    file = DATA / "skill_library.json"
    file.write_text(json.dumps(output, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Built {len(paths)} paths and {sum(len(path['stages']) for path in paths)} stages in {file.name}")


if __name__ == "__main__":
    main()
