"""Writes docs/ART_PROMPTS.md for the Rome game from the game's own data.

Run from the repository root: python3 <this file>. The people and chapter tables are made
from people.yaml and the chapter files, with hand-written looks for the figures the ancient
authors describe (each with its source).
"""

import glob
import yaml

PEOPLE = "src/anachronism/content/packs/rome/people.yaml"
CHAPTERS = sorted(
    f for f in glob.glob("src/anachronism/content/packs/europe/chapters_rome_*.yaml")
)
ACT_OF = {"509": "I", "390": "II", "340": "III", "264": "IV", "133": "V", "49": "VI"}

# Looks the sources give, or the moment the game shows the person at.
SPECIAL = {
    "l_iunius_brutus": "the founder of the Republic in 509 BC, about 45, full dark beard, grim and resolute, a dagger-sharp stare; he has just sworn the people never again to suffer a king",
    "l_tarquinius_collatinus": "about 40, full beard, a grieving and uneasy face (the husband of Lucretia, soon exiled for his royal name)",
    "p_valerius_publicola": "about 45, full beard, open and friendly face, 'the people's friend', lowering the consul's rods (fasces) before the assembly",
    "sp_cassius_vecellinus": "about 50, full beard, proud and ambitious, a reformer who proposed the first land law and was killed for it",
    "cn_marcius_coriolanus": "about 35, full beard, haughty, bronze cuirass of an early Roman warrior, the oak-leaf civic crown of a man who saved a citizen",
    "agrippa_menenius_lanatus": "about 60, grey beard, kindly and patient, the man who told the plebs the fable of the belly and the limbs",
    "l_quinctius_cincinnatus": "about 60, grey beard, sunburnt farmer, plain rough tunic with the dictator's toga being placed on his shoulders, a ploughman's hands",
    "ap_claudius_crassus_decemvir": "about 45, full beard, cold and imperious, the decemvir who wrote the laws and made himself a tyrant",
    "sp_maelius": "about 45, full beard, rich plebeian grain dealer, warm and generous face, a basket of grain at his shoulder",
    "m_furius_camillus": "the saviour of Rome after the Gauls, about 55 in 390 BC, full grey-streaked beard, pious and stern, bronze cuirass and the laurel wreath of a triumphing general",
    "m_manlius_capitolinus": "about 40, full beard, a soldier's face, the man woken by the sacred geese who threw the Gauls off the Capitol",
    "t_manlius_torquatus": "about 30, full beard, hard and grim, wears a twisted gold torque (neck ring) taken from a giant Gaul he killed in single combat (Livy 7.10)",
    "m_valerius_corvus": "about 25, beard, a raven perched on his bronze helmet: a raven fought beside him against a Gaul (Livy 7.26)",
    "p_decius_mus_340": "about 45, full beard, calm and resolved, his toga drawn over his head and girt for battle (cinctus Gabinus): he is about to give his life for victory (Livy 8.9)",
    "p_decius_mus_295": "about 40, beard, calm and resolved, toga drawn over his head and girt for battle like his father before him (Livy 10.28)",
    "ap_claudius_caecus": "about 70, clean-shaven, old and blind with clouded eyes, proud and fierce, the builder of the Appian Way and the first aqueduct",
    "cn_flavius": "about 30, clean-shaven, son of a freed slave, a clerk's ink-stained fingers holding a wax tablet, sharp and ambitious",
    "m_curius_dentatus": "about 50, clean-shaven, a farmer-general eating turnips by his hearth, plain rough clothes, incorruptible",
    "c_fabricius_luscinus": "about 50, clean-shaven, poor and incorruptible, plain toga, the man Pyrrhus could neither bribe nor frighten",
    "c_duilius": "about 45, clean-shaven, Rome's first sea victor, bronze cuirass, a ship's bronze ram (rostrum) behind him",
    "m_atilius_regulus": "about 50, clean-shaven, gaunt and proud, a prisoner of Carthage in a plain tunic, keeping his word to go back to die",
    "q_fabius_maximus_cunctator": "the Delayer, about 65 in 217 BC, clean-shaven, patient and shrewd, a small wart on his upper lip (his name Verrucosus, Plutarch Fabius 1)",
    "m_claudius_marcellus": "'the sword of Rome', about 55, clean-shaven, battle-hardened, bronze cuirass, a fierce and fearless face",
    "c_terentius_varro": "about 45, clean-shaven, a butcher's son turned consul, confident and rash, the man who led Rome to Cannae",
    "l_aemilius_paullus_216": "about 50, clean-shaven, grave and doomed, bronze cuirass, the consul who died at Cannae",
    "p_cornelius_scipio_africanus": "the conqueror of Hannibal, about 30, clean-shaven, handsome, long hair swept back, calm and magnetic, muscled cuirass and red cloak",
    "m_porcius_cato": "Cato the Elder, about 50, clean-shaven, red hair and grey eyes (Plutarch Cato Major 1), weathered farmer's face, plain undyed toga, severe and blunt",
    "t_quinctius_flamininus": "about 30, short curly beard as on his Greek gold coin, Greek-loving and charming, muscled cuirass",
    "l_aemilius_paullus_macedonicus": "about 60, clean-shaven, dignified and austere, the conqueror of Macedon at Pydna, triumphal laurel",
    "p_cornelius_scipio_aemilianus": "about 40, clean-shaven, cultured and stern, the destroyer of Carthage in 146 BC, muscled cuirass",
    "ti_sempronius_gracchus_133": "Tiberius Gracchus, about 30, clean-shaven, earnest and idealistic, tribune of the plebs in a plain white toga, speaking for land for the poor",
    "c_sempronius_gracchus": "Gaius Gracchus, about 32, clean-shaven, fiery and passionate orator, plain white toga slipping off one shoulder as he speaks",
    "p_cornelius_scipio_nasica_serapio": "about 50, clean-shaven, a hard patrician, the hem of his toga wrapped round his head, leading the senators who clubbed Tiberius Gracchus",
    "c_marius": "Gaius Marius, about 55, clean-shaven, rough and craggy soldier's face, heavy brows, a 'new man' with no famous ancestors, muscled cuirass and red cloak",
    "l_cornelius_sulla": "Sulla, about 55, clean-shaven, piercing pale blue-grey eyes, reddish-gold hair, his face blotched red and white 'like a mulberry sprinkled with meal' (Plutarch Sulla 2), cold and dangerous",
    "q_sertorius": "about 45, clean-shaven, a scarred general who lost an eye in battle (Plutarch Sertorius 4), a white fawn's head near his shoulder",
    "cn_pompeius_magnus": "Pompey the Great, about 45, clean-shaven, round fleshy face, his hair swept up in a quiff over the forehead like Alexander's (Plutarch Pompey 2), proud",
    "m_licinius_crassus": "Crassus, about 55, clean-shaven, the richest man in Rome, shrewd and calculating, fine toga, a heavy gold ring",
    "l_licinius_lucullus": "about 50, clean-shaven, refined and luxurious, conqueror in the East, fine purple-bordered toga",
    "m_tullius_cicero": "Cicero, about 60, clean-shaven, long thin neck (Plutarch Cicero 3), intelligent worried eyes, toga praetexta, a scroll of a speech in hand",
    "c_iulius_caesar": "Julius Caesar, about 55, clean-shaven, tall and fair-skinned, keen dark eyes, thin face, thinning hair combed forward, the laurel wreath he loved to wear (Suetonius Julius 45)",
    "m_porcius_cato_uticensis": "Cato the Younger, about 45, clean-shaven, stern and unbending, a dark toga worn without a tunic as the old Romans did (Plutarch Cato Minor 6)",
    "l_sergius_catilina": "Catiline, about 45, clean-shaven, a ruined aristocrat, restless and menacing eyes",
    "p_clodius_pulcher": "Clodius, about 35, clean-shaven, a patrician turned plebeian rabble-rouser, cocky grin",
    "t_annius_milo": "about 40, clean-shaven, a street-gang leader in a toga, broad shoulders, a boxer's nose",
    "m_iunius_brutus": "Brutus the tyrannicide, about 40, short dark beard (as on his coins after 44 BC), brooding and earnest",
    "c_cassius_longinus": "Cassius, about 42, clean-shaven, lean and hungry-looking, sharp and resentful",
    "m_antonius": "Mark Antony, about 45, short curly beard, broad forehead and hooked nose like a Hercules (Plutarch Antony 4), powerful build, muscled cuirass and red cloak",
    "m_aemilius_lepidus_triumvir": "about 45, clean-shaven, the weakest of the three triumvirs, uneasy, pontifex's toga",
    "c_iulius_caesar_octavianus": "Octavian, about 25 (later Augustus), clean-shaven, fair slightly curly hair, clear bright eyes (Suetonius Augustus 79), slight and cool, calculating",
    "m_vipsanius_agrippa": "Agrippa, about 30, clean-shaven, heavy brow and stern square face, the naval crown with ships' rams (corona rostrata)",
    "sex_pompeius": "about 30, short beard of mourning for his father, sea-king of Sicily, cuirass, the sea behind him",
    "q_hortensius_hortalus": "about 60, clean-shaven, vain and elegant orator, carefully arranged toga folds",
    "t_labienus": "about 45, clean-shaven, a hard veteran general, muscled cuirass",
}


def prime_year(p):
    offs = sorted(o["year"] for o in p.get("offices", []) if o["office"] in ("consul", "dictator", "consular_tribune", "decemvir", "triumvir"))
    offs = offs or sorted(o["year"] for o in p.get("offices", []))
    if offs:
        return offs[0]
    if p.get("died"):
        return p["died"]
    if p.get("born"):
        return p["born"] + 40
    return None


def generic(p):
    y = prime_year(p)
    traits = set(p.get("traits", []))
    offices = {o["office"] for o in p.get("offices", [])}
    age = (y - p["born"]) if (y and p.get("born")) else (32 if offices <= {"tribune_plebs", "quaestor"} else 45)
    beard = "full beard" if (y is not None and y < -300) else "clean-shaven"
    if "general" in traits or "admiral" in traits:
        if y is not None and y < -300:
            dress = "early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm"
        else:
            dress = "bronze muscled cuirass and a red general's cloak"
    elif offices & {"consul", "praetor", "dictator", "censor", "aedile_curule", "consular_tribune", "decemvir"}:
        dress = "white wool toga with the purple border of a magistrate (toga praetexta)"
    else:
        dress = "plain off-white wool toga"
    if "pious" in traits and "general" not in traits:
        dress += ", a fold of the toga drawn over the head as at a sacrifice"
    mood = []
    for t, w in [("bold", "bold"), ("stern", "stern"), ("cautious", "wary"), ("proud", "proud"), ("cruel", "cold"),
                 ("popular", "warm and persuasive"), ("learned", "thoughtful"), ("honest", "honest"),
                 ("greedy", "calculating"), ("conservative", "severe"), ("reformer", "earnest"), ("violent", "hard"),
                 ("reckless", "rash"), ("frugal", "plain-living"), ("wealthy", "prosperous")]:
        if t in traits and len(mood) < 2:
            mood.append(w)
    era = f"in {-y} BC" if y else ""
    face = (" and ".join(mood) + " expression") if mood else "dignified expression"
    return f"a Roman of the Republic {era}, about {age}, {beard}, {face}, {dress}"


def people_rows():
    data = yaml.safe_load(open(PEOPLE))
    ppl = data.get("people", data)
    rows = []
    for p in sorted(ppl, key=lambda p: (prime_year(p) or 0)):
        desc = SPECIAL.get(p["id"]) or generic(p)
        y = prime_year(p)
        when = f"{-y} BC" if y else "?"
        rows.append(f"| `person_{p['id']}.png` | {when} | **{p['name']}**: {desc}. |")
    return rows


def chapter_rows():
    rows = []
    for f in CHAPTERS:
        start = f.rsplit("_", 1)[1].split(".")[0]
        act = ACT_OF.get(start, "?")
        for c in yaml.safe_load(open(f))["chapters"]:
            story = " ".join(str(c.get("story", "")).split())
            first = story.split(". ")[0].rstrip(".") + "."
            place = c.get("place", "")
            rows.append(f"| `chapter_{c['id']}.png` | {act} | {-int(c['year'])} BC | **{c['title']}** ({place}). {first} |")
    return rows


HEAD = open(__file__.replace("make_art_prompts.py", "art_head.md")).read()
TAIL = open(__file__.replace("make_art_prompts.py", "art_tail.md")).read()
out = HEAD.replace("{{PEOPLE}}", "\n".join(people_rows())).replace("{{CHAPTERS}}", "\n".join(chapter_rows())) + TAIL
open("docs/ART_PROMPTS.md", "w").write(out)
print(len(people_rows()), "people,", len(chapter_rows()), "chapters")
