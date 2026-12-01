"""Files the owner's uploaded art (client/art/incoming) under the names the game looks for.

Run from the repository root. Portraits and scenes are JPEG (portraits keep their pale grey
ground); icons, emblems and medals lose their white ground (made transparent).
Needs ImageMagick (`convert`).
"""

import subprocess
from pathlib import Path

INCOMING = Path("client/art/incoming")
ART = Path("client/art")

# uploaded file name (without extension) -> where it goes under client/art
NAMES = {
    "Camillus narator of arc 2": "portraits/narrator_camillus",
    "Cicero narrator of act VI": "portraits/narrator_cicero",
    "General": None,  # the sharper copy below is used
    "Gemini_Generated_Image_n5ybehn5ybehn5yb": "portraits/adviser_general",
    "Greek freedman scholar": "portraits/adviser_scholar",
    "Quasetors of treasury": "portraits/adviser_steward",
    "The censor": "portraits/adviser_censor",
    "The pontifex maximum": "portraits/adviser_pontifex",
    "The princeps of senate": "portraits/adviser_princeps",
    "The tribune of plebs": "portraits/adviser_tribune",
    "Unsure who this is": "portraits/adviser_diviner",  # the Augur (staff, veiled toga)
    "FOE PTOLEMY XIII": "portraits/foe_ptolemy_xiii",
    "foe archimedes": "portraits/foe_archimedes",
    "foe brennas": "portraits/foe_brennus",
    "foe cleopatra": "portraits/foe_cleopatra",
    "foe hannibal": "portraits/foe_hannibal",
    "foe juba": "portraits/foe_juba",
    "foe jugurtha": "portraits/foe_jugurtha",
    "foe mithridates": "portraits/foe_mithridates",
    "foe porsenna": "portraits/foe_porsenna",
    "foe puyrrhus": "portraits/foe_pyrrhus",
    "foe tarquinius superbux": "portraits/foe_tarquinius_superbus",
    "foe vercingetorix": "portraits/foe_vercingetorix",
    "perosn p cornelius scipio aemilianus": "portraits/person_p_cornelius_scipio_aemilianus",
    "person ap claudius caecus": "portraits/person_ap_claudius_caecus",
    "person c claudius nero": "portraits/person_c_claudius_nero",
    "person c iulius caesar octvianus": "portraits/person_c_iulius_caesar_octavianus",
    "person c iulius caesar": "portraits/person_c_iulius_caesar",
    "person c laelius": "portraits/person_c_laelius_sapiens",
    "person c licinius stolo": "portraits/person_c_licinius_stolo",
    "person c maenius": "portraits/person_c_maenius",
    "person c marcius rutilus": "portraits/person_c_marcius_rutilus",
    "person c marius": "portraits/person_c_marius",
    "person c sempronius grachus": "portraits/person_c_sempronius_gracchus",
    "person cn pompeius magnus": "portraits/person_cn_pompeius_magnus",
    "person cornelia africana": "portraits/person_cornelia_africana",
    "person l aemilius paullus macedonicus": "portraits/person_l_aemilius_paullus_macedonicus",
    "person l cornelius scipio asiaticus": "portraits/person_l_cornelius_scipio_asiaticus",
    "person l cornelius sulla": "portraits/person_l_cornelius_sulla",
    "person l papirius cursor": "portraits/person_l_papirius_cursor",
    "person l quinctius cincinnatus": "portraits/person_l_quinctius_cincinnatus",
    "person m atnonius": "portraits/person_m_antonius",
    "person m furius camillus": "portraits/person_m_furius_camillus",
    "person m iunius brutus": "portraits/person_m_iunius_brutus",
    "person m licinius crassus": "portraits/person_m_licinius_crassus",
    "person m livius drusu minor": "portraits/person_m_livius_drusus_91",
    "person m livius salinator": "portraits/person_m_livius_salinator",
    "person m porcius cato": "portraits/person_m_porcius_cato",
    "person m porucius cato uticensis": "portraits/person_m_porcius_cato_uticensis",
    "person m valerius corvus": "portraits/person_m_valerius_corvus",
    "person p cornelius scipio africanus": "portraits/person_p_cornelius_scipio_africanus",
    "person p cornelius scipio nasica serpaio": (
        "portraits/person_p_cornelius_scipio_nasica_serapio"
    ),
    "person p decius mus 340": "portraits/person_p_decius_mus_340",
    "person q caecilius metellus": "portraits/person_q_caecilius_metellus_numidicus",
    "person q fabius maximum cunctator": "portraits/person_q_fabius_maximus_cunctator",
    "person q fabius maximus rullianus": "portraits/person_q_fabius_maximus_rullianus",
    "person q publilius philo": "portraits/person_q_publilius_philo",
    "person sp postumius albinus 321": "portraits/person_sp_postumius_albinus_321",
    "person t manlius torquatus": "portraits/person_t_manlius_torquatus",
    "person t quinctius falmininun": "portraits/person_t_quinctius_flamininus",
    "person ti sempronius grachus 133": "portraits/person_ti_sempronius_gracchus_133",
    "person ti sempronius grachus elder": "portraits/person_ti_sempronius_gracchus_177",
    "person_l_iunius_brutus": "portraits/person_l_iunius_brutus",
    "person_p_velerius_publicola": "portraits/person_p_valerius_publicola",
    "type legionary early": "portraits/type_legionary_early",
    "type legionary manipular": "portraits/type_legionary_manipular",
    "type legionary marian": "portraits/type_legionary_marian",
    "type matron": "portraits/type_matron",
    "type plebeian farmer early": "portraits/type_plebeian_farmer_early",
    "type plebeian farmer late": "portraits/type_plebeian_farmer_late",
    "type plebeian woman": "portraits/type_plebeian_woman",
    "type vestal": "portraits/type_vestal",
    "Title scren": "scenes/title_rome",
    "act1 republic born": "scenes/act1_republic_born",
    "act 2 from the ashes": "scenes/act2_ashes",
    "act 3 across italy": "scenes/act3_italy",
    "act 4 war with carthage": "scenes/act4_carthage",
    "act5 crisis png": "scenes/act5_crisis",
    "act vI the last republic": "scenes/act6_last_republic",
    "act won": "scenes/act_won_bg",
    "act lost background": "scenes/act_lost_bg",
    "end won": "scenes/end_won",
    "end lost": "scenes/end_lost",
    "emblem glory": "icons/emblem_glory",
    "emblem liberty": "icons/emblem_liberty",
    "medal bronze": "icons/medal_bronze",
    "medal. silver": "icons/medal_silver",
    "medal gold": "icons/medal_gold",
    "medal none": "icons/medal_none",
    "icon army": "icons/icon_army",
    "icon assemnbly": "icons/icon_assembly",
    "icon games": "icons/icon_games",
    "icon harbour": "icons/icon_harbour",
    "icon house": "icons/icon_house",
    "icon law": "icons/icon_law",
    "icon market": "icons/icon_market",
    "icon objective": "icons/icon_objective",
    "icon senate": "icons/icon_senate",
    "icon temple": "icons/icon_temple",
    "icon treasury": "icons/icon_treasury",
}

SIZES = {"portraits": "640x800!", "scenes": "1920x1080^", "icons": "256x256"}
EXT = {
    "portraits": ".jpg",
    "scenes": ".jpg",
    "icons": ".png",
}  # no alpha needed: JPEG keeps the repository small


def main() -> None:
    """Convert every known upload to PNG at its game path; list any unknown upload."""
    for f in sorted(INCOMING.iterdir()):
        if f.suffix.lower() not in (".webp", ".png", ".jpg", ".jpeg"):
            continue
        key = f.stem.strip()
        if key not in NAMES:
            print("unknown:", f.name)
            continue
        target = NAMES[key]
        if target is None:
            continue
        kind = target.split("/")[0]
        out = ART / f"{target}{EXT[kind]}"
        out.parent.mkdir(parents=True, exist_ok=True)
        cmd = ["convert", str(f), "-resize", SIZES[kind]]
        if kind == "scenes":
            cmd += ["-gravity", "center", "-extent", "1920x1080"]
        if kind == "icons" and target.startswith("icons/icon_"):
            # flat icons: every white pixel is ground (their holes too)
            cmd += ["-fuzz", "12%", "-transparent", "white", "-trim", "+repage"]
        elif kind == "icons":
            # painted medals: only the ground joined to the corners
            cmd += ["-alpha", "set", "-bordercolor", "white", "-border", "1", "-fuzz", "10%"]
            cmd += ["-fill", "none", "-draw", "color 0,0 floodfill", "-shave", "1x1"]
            cmd += ["-trim", "+repage"]
        if EXT[kind] == ".jpg":
            cmd += ["-quality", "88"]
        subprocess.run([*cmd, str(out)], check=True)
        print(f.name, "->", out)


if __name__ == "__main__":
    main()


FOE_NAMES = {
    "foe_tarquinius_superbus": [
        "Tarquinius Superbus",
        "Tarquin the Proud",
        "Lucius Tarquinius Superbus",
    ],
    "foe_porsenna": ["Lars Porsenna", "Porsenna"],
    "foe_brennus": ["Brennus"],
    "foe_pyrrhus": ["Pyrrhus"],
    "foe_archimedes": ["Archimedes"],
    "foe_hannibal": ["Hannibal", "Hannibal Barca"],
    "foe_jugurtha": ["Jugurtha"],
    "foe_mithridates": ["Mithridates", "Mithridates Eupator"],
    "foe_vercingetorix": ["Vercingetorix"],
    "foe_cleopatra": ["Cleopatra"],
    "foe_ptolemy_xiii": ["Ptolemy XIII"],
    "foe_juba": ["Juba"],
    "person_cornelia_africana": ["Cornelia"],
}


def names_file() -> None:
    """client/data/portraits.json: each painted portrait's names, for Portrait.painted()."""
    import json

    import yaml

    people = yaml.safe_load(Path("src/anachronism/content/packs/rome/people.yaml").read_text())
    people = people.get("people", people)
    have = {p.stem for p in (ART / "portraits").glob("*.jpg")}
    out: dict[str, list[str]] = {}
    for p in people:
        key = "person_" + p["id"]
        if key in have:
            out[key] = [p["name"]]
    for key, names in FOE_NAMES.items():
        if key in have:
            out[key] = names
    Path("client/data/portraits.json").write_text(json.dumps(out, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    names_file()
