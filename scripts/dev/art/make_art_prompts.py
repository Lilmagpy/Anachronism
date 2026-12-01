"""Writes docs/ART_PROMPTS.md for the Rome game from the game's own data.

Run from the repository root: python3 <this file>. The people and chapter tables are made
from people.yaml and the chapter files, with hand-written looks for the figures the ancient
authors describe (each with its source).
"""

import glob
from pathlib import Path
from typing import Any

import yaml

HERE = Path(__file__).parent

PEOPLE = "src/anachronism/content/packs/rome/people.yaml"
CHAPTERS = sorted(f for f in glob.glob("src/anachronism/content/packs/europe/chapters_rome_*.yaml"))
ACT_OF = {"509": "I", "390": "II", "340": "III", "264": "IV", "133": "V", "49": "VI"}

# Looks the sources give, or the moment the game shows the person at.
SPECIAL: dict[str, str] = yaml.safe_load((HERE / "looks.yaml").read_text())


def prime_year(p: dict[str, Any]) -> int | None:
    """The year the game meets the person: first high office, else death or birth + 40."""
    offs = sorted(
        o["year"]
        for o in p.get("offices", [])
        if o["office"] in ("consul", "dictator", "consular_tribune", "decemvir", "triumvir")
    )
    offs = offs or sorted(o["year"] for o in p.get("offices", []))
    if offs:
        return offs[0]
    if p.get("died"):
        return p["died"]
    if p.get("born"):
        return p["born"] + 40
    return None


def generic(p: dict[str, Any]) -> str:
    """A portrait line from the person's offices, traits and era."""
    y = prime_year(p)
    traits = set(p.get("traits", []))
    offices = {o["office"] for o in p.get("offices", [])}
    age = (
        (y - p["born"])
        if (y and p.get("born"))
        else (32 if offices <= {"tribune_plebs", "quaestor"} else 45)
    )
    beard = "full beard" if (y is not None and y < -300) else "clean-shaven"
    if "general" in traits or "admiral" in traits:
        if y is not None and y < -300:
            dress = (
                "early Roman bronze breastplate, "
                "a crested Etruscan-style bronze helmet under one arm"
            )
        else:
            dress = "bronze muscled cuirass and a red general's cloak"
    elif offices & {
        "consul",
        "praetor",
        "dictator",
        "censor",
        "aedile_curule",
        "consular_tribune",
        "decemvir",
    }:
        dress = "white wool toga with the purple border of a magistrate (toga praetexta)"
    else:
        dress = "plain off-white wool toga"
    if "pious" in traits and "general" not in traits:
        dress += ", a fold of the toga drawn over the head as at a sacrifice"
    mood = []
    for t, w in [
        ("bold", "bold"),
        ("stern", "stern"),
        ("cautious", "wary"),
        ("proud", "proud"),
        ("cruel", "cold"),
        ("popular", "warm and persuasive"),
        ("learned", "thoughtful"),
        ("honest", "honest"),
        ("greedy", "calculating"),
        ("conservative", "severe"),
        ("reformer", "earnest"),
        ("violent", "hard"),
        ("reckless", "rash"),
        ("frugal", "plain-living"),
        ("wealthy", "prosperous"),
    ]:
        if t in traits and len(mood) < 2:
            mood.append(w)
    era = f"in {-y} BC" if y else ""
    face = (" and ".join(mood) + " expression") if mood else "dignified expression"
    return f"a Roman of the Republic {era}, about {age}, {beard}, {face}, {dress}"


def people_rows() -> list[str]:
    """One table row per person, in the order the game meets them."""
    data = yaml.safe_load(Path(PEOPLE).read_text())
    ppl = data.get("people", data)
    rows = []
    for p in sorted(ppl, key=lambda p: prime_year(p) or 0):
        desc = SPECIAL.get(p["id"]) or generic(p)
        y = prime_year(p)
        when = f"{-y} BC" if y else "?"
        rows.append(f"| `person_{p['id']}.png` | {when} | **{p['name']}**: {desc}. |")
    return rows


def chapter_rows() -> list[str]:
    """One table row per history chapter of the six acts."""
    rows = []
    for f in CHAPTERS:
        start = f.rsplit("_", 1)[1].split(".")[0]
        act = ACT_OF.get(start, "?")
        for c in yaml.safe_load(Path(f).read_text())["chapters"]:
            story = " ".join(str(c.get("story", "")).split())
            first = story.split(". ")[0].rstrip(".") + "."
            place = c.get("place", "")
            rows.append(
                f"| `chapter_{c['id']}.png` | {act} | {-int(c['year'])} BC "
                f"| **{c['title']}** ({place}). {first} |"
            )
    return rows


HEAD = (HERE / "art_head.md").read_text()
TAIL = (HERE / "art_tail.md").read_text()
out = HEAD.replace("{{PEOPLE}}", "\n".join(people_rows()))
out = out.replace("{{CHAPTERS}}", "\n".join(chapter_rows())) + TAIL
Path("docs/ART_PROMPTS.md").write_text(out)
print(len(people_rows()), "people,", len(chapter_rows()), "chapters")
