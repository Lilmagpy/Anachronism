# Art prompts for Gemini (Meritus: Rome, 509–27 BC)

These are painted pictures to replace the game's code-drawn cartoon faces and plain cards. All of
it is for the Rome game: the old prompts for other civilisations are gone (they are still in
the repository's history if ever needed). The tables of people and chapters are made from the
game's own data by a script, so every name and id here is one the game knows.

## How to use these prompts

1. **Paste the set's style block first**, word for word, then the subject's line. The style
   block is what makes 300 pictures look like one game.
2. **After the first picture of a set comes out the way you like**, attach it to every later
   prompt in that set and add: *"Match the style, lighting and framing of the attached image
   exactly."*
3. **Ask for the shape in words** (Gemini follows it): portraits are *"portrait format, 4:5"*,
   scenes are *"wide 16:9"*, icons and medals are *"square, 1:1"*.
4. **Reject and regenerate** anything with the mistakes listed at the end ("What to reject"):
   it takes one more try, and an anachronism in a game about anachronisms is the wrong kind.
5. **Save each picture under the file name given** (PNG if you can; JPG is fine).

**Getting them to me:** on GitHub open the repository **Lilmagpy/Anachronism**, switch to the
branch `claude/phase-2-3d`, open the folder `client/art/incoming/`, then
**Add file → Upload files**. Any number at a time. Tell me when a batch is up and I will fit
them into the game (portraits by file name, so the names matter).

**Order** (by how much each improves the game):

1. The advisers and act narrators: they speak on every screen of the new campaign.
2. The title picture and the six act pictures.
3. Glory, Liberty, the medals and the end cards.
4. The place icons for the city.
5. The famous Romans and Rome's enemies.
6. The other Romans.
7. The chapter illustrations.

---

## 1. Portraits

**Use for:** the advisers' speech boxes, the act intro, the chapter cards, the Senate and the
people lists. **Shape:** portrait format, 4:5, at least 800 × 1000.

**Style block (paste with every portrait):**

> Painted portrait for a historical strategy game set in the Roman Republic, in the style of a
> richly coloured storybook illustration: confident visible brush strokes, warm golden light
> from the upper left, soft painted shading, slightly stylised but realistic proportions,
> dignified and full of character (not cartoonish, not photographic, not a marble statue).
> Head and shoulders, facing three-quarters to the viewer's left, centred, the top of the head
> near the top of the frame and the shoulders filling the bottom. Clothing, hair and objects
> exactly as in the Roman Republic of the year given: wool togas and tunics, bronze armour,
> no later Imperial or medieval details. Plain flat pale grey background (#D9D9D9) with nothing
> else behind the figure. Portrait format, 4:5. No text, no letters, no frame, no border, no
> watermark.

**About beards.** Romans wore beards until barbers came to Rome about 300 BC (Varro, in Pliny,
*Natural History* 7.211). After that a grown Roman man was clean-shaven, except for a short
beard worn in mourning. The tables follow this, and so should the pictures.

### 1a. The advisers and narrators (do these first)

These speak to the player throughout the campaign. The ids match the game's speakers.

| File | Prompt (after the style block) |
|---|---|
| `adviser_diviner.png` | **The Augur**, Rome's reader of the gods' signs, about 60, clean-shaven, grave and watchful, white toga with a purple border drawn up over the back of his head, holding the augur's curved staff (lituus) upright. |
| `adviser_steward.png` | **The Quaestor of the treasury**, about 35, clean-shaven, careful and clever, plain white toga, holding a hinged wax writing tablet and a stylus, a small bronze coin-box beside him. |
| `adviser_general.png` | **The General**, a Roman legate, about 45, clean-shaven, weathered and scarred, bronze muscled cuirass with leather straps, a red cloak over one shoulder, a crested bronze helmet under his arm. |
| `adviser_scholar.png` | **The Greek freedman scholar**, about 50, short grey Greek beard, kind sharp eyes, plain undyed Greek himation, a papyrus scroll in his hand. |
| `adviser_pontifex.png` | **The Pontifex Maximus**, Rome's chief priest, about 65, clean-shaven, solemn, toga praetexta drawn over his head, a small bronze libation bowl (patera) in hand. |
| `adviser_censor.png` | **The Censor**, keeper of the citizen roll and of public morals, about 60, clean-shaven, severe and incorruptible, purple-bordered toga, holding a scroll of the census list. |
| `adviser_princeps.png` | **The Princeps of the Senate**, the senior senator, about 70, clean-shaven, white hair, deeply lined and wise, purple-bordered toga, the gold ring of a senator. |
| `adviser_tribune.png` | **A Tribune of the plebs**, the people's champion, about 30, clean-shaven, earnest and defiant, plain white toga without a purple border, one hand raised as if saying "Veto" (I forbid). |
| `narrator_camillus.png` | **Camillus**, narrator of Act II (390 BC), about 55, full grey-streaked beard, pious and stern, bronze breastplate, the laurel wreath of a triumphing general; behind his eyes, the ruins of a burnt city. |
| `narrator_cicero.png` | **Cicero**, narrator of Act VI (49 BC), about 57, clean-shaven, long thin neck (Plutarch, *Cicero* 3), intelligent worried eyes, toga praetexta, a scroll of a speech in hand. |

### 1b. Rome's people (148 Romans in the game)

**Who:** every named Roman in the game, in the order they matter (the year shown is when the
game meets them). The famous ones carry the looks the ancient authors give, with the source.
The rest are described from their offices and character in the game's data.

**Doing them all is optional.** If you only do some, do these first: Brutus, Publicola,
Cincinnatus, Camillus, Appius Claudius Caecus, Fabius Maximus, Scipio Africanus, Cato the
Elder, the two Gracchi, Marius, Sulla, Pompey, Crassus, Cicero, Caesar, Cato the Younger, Mark
Antony, Brutus the tyrannicide, Octavian and Agrippa.

| File | Year | Prompt (after the style block) |
|---|---|---|
{{PEOPLE}}

### 1c. Rome's enemies, allies and rivals

| File | Prompt (after the style block) |
|---|---|
| `foe_tarquinius_superbus.png` | **Tarquin the Proud**, the last king of Rome, exiled in 509 BC, about 60, long curled grey beard, cruel and arrogant, an Etruscan king's purple robe embroidered with gold, a gold wreath of oak leaves. |
| `foe_porsenna.png` | **Lars Porsenna**, Etruscan king of Clusium, 508 BC, about 55, full curled beard, powerful and calm, an Etruscan purple-bordered mantle (tebenna) pinned with a gold brooch, a gold band in his hair. |
| `foe_brennus.png` | **Brennus**, chief of the Senones Gauls who sacked Rome in 390 BC, about 40, long drooping moustache, lime-whitened spiky hair, a gold torque at his throat, checked wool cloak; the man who said "Woe to the vanquished". |
| `foe_pyrrhus.png` | **Pyrrhus**, king of Epirus, 280 BC, about 38, clean-shaven, fierce and restless, a tall crested Hellenistic helmet with goat's horns (Plutarch, *Pyrrhus* 11), purple Macedonian cloak. |
| `foe_cineas.png` | **Cineas**, Pyrrhus's Greek envoy, about 55, short grey beard, silver-tongued and smiling, a fine Greek himation. |
| `foe_hiero.png` | **Hiero II**, king of Syracuse, 264 BC, about 40, clean-shaven, shrewd and cautious, a white Greek king's diadem band, purple himation. |
| `foe_archimedes.png` | **Archimedes** of Syracuse, 213 BC, about 75, long white beard, absorbed and absent-minded, plain Greek himation, a bronze compass in his hand. |
| `foe_hamilcar.png` | **Hamilcar Barca**, Carthaginian general, 241 BC, about 45, dark curled beard, olive skin, proud and implacable, a bronze Hellenistic cuirass over a long Punic tunic, a gold earring. |
| `foe_hannibal.png` | **Hannibal**, Carthage's great general, 216 BC, about 31, short dark beard, olive skin, brilliant and controlled, blind in his right eye from a fever in the Etruscan marshes (Livy 22.2), a plain soldier's cloak over a bronze cuirass. |
| `foe_hasdrubal.png` | **Hasdrubal Barca**, Hannibal's brother, 207 BC, about 35, dark curled beard, olive skin, determined, bronze cuirass, a Punic soldier's cloak. |
| `foe_massinissa.png` | **Masinissa**, king of the Numidians and Rome's ally, 204 BC, about 35, curly black hair and a pointed beard, dark brown skin, a Numidian royal diadem, a light cloak pinned at the shoulder, a horseman's look. |
| `foe_philip_v.png` | **Philip V**, king of Macedon, 197 BC, about 40, short curly beard as on his coins, proud and volatile, white diadem band, purple chlamys. |
| `foe_antiochus_iii.png` | **Antiochus III "the Great"**, Seleucid king, 190 BC, about 50, clean-shaven, heavy and imperious, white diadem band, purple and gold robes. |
| `foe_perseus.png` | **Perseus**, last king of Macedon, 168 BC, about 45, short beard, uneasy and proud, white diadem band, purple chlamys. |
| `foe_viriathus.png` | **Viriathus**, Lusitanian shepherd-general, 140 BC, about 40, long hair and beard, weathered, a plain dark wool cloak, a curved falcata sword at his shoulder. |
| `foe_jugurtha.png` | **Jugurtha**, king of Numidia, 112 BC, about 45, curly black beard, dark brown skin, cunning and charming, Numidian royal diadem, a gold-pinned cloak. |
| `foe_mithridates.png` | **Mithridates VI**, king of Pontus, 88 BC, about 45, clean-shaven, long wild windswept hair like Alexander's (as on his coins), fierce eyes, a royal diadem, purple and gold robes. |
| `foe_spartacus.png` | **Spartacus**, the Thracian gladiator who led the slave revolt, 73 BC, about 35, short beard, strong and defiant, a rough tunic, a gladiator's scars. |
| `foe_vercingetorix.png` | **Vercingetorix**, leader of the Gauls, 52 BC, about 30, long hair and drooping moustache, proud and tragic, a gold torque, a checked wool cloak. |
| `foe_ariovistus.png` | **Ariovistus**, king of the Germanic Suebi, 58 BC, about 45, long hair and beard, fur-trimmed cloak, fierce and contemptuous. |
| `foe_cleopatra.png` | **Cleopatra VII**, queen of Egypt, 48 BC, about 21, hair in the "melon" style tied in a bun at the back as on her coins, a white royal diadem band, a strong aquiline nose, intelligent and commanding, Greek dress with a pearl necklace (she was a Macedonian Greek; not a Hollywood Egyptian headdress). |
| `foe_ptolemy_xiii.png` | **Ptolemy XIII**, boy-king of Egypt, 48 BC, about 14, clean-shaven, sullen and nervous, white diadem band, Greek royal robes. |
| `foe_juba.png` | **Juba I**, king of Numidia, 46 BC, about 40, curled hair and full pointed beard (as on his coins), dark brown skin, royal diadem, proud. |

### 1d. Ordinary Romans (for crowds, petitioners and unnamed speakers)

| File | Prompt (after the style block) |
|---|---|
| `type_plebeian_farmer.png` | A Roman small farmer and soldier-citizen, about 35, sunburnt, plain brown wool tunic, a sickle over his shoulder, tired but proud. (Before 300 BC: bearded. Make two versions: `_early` bearded, `_late` clean-shaven.) |
| `type_plebeian_woman.png` | A Roman plebeian woman, about 30, hair parted in the middle and tied back, plain wool tunic and a dark mantle (palla) over her head, strong and wary. |
| `type_matron.png` | A Roman matron of a senatorial family, about 45, hair in braided bands, a long stola over her tunic and a fine mantle (palla), dignified and formidable. |
| `type_vestal.png` | A Vestal Virgin, about 25, white woollen headband (infula) in six braided bands of hair, a white veil (suffibulum) pinned at the throat, serene and solemn. |
| `type_legionary_early.png` | A Roman citizen-soldier of about 400 BC, bearded, bronze crested helmet, round shield, bronze breastplate disc, a thrusting spear. |
| `type_legionary_manipular.png` | A Roman legionary of about 200 BC (the hastatus of Polybius 6.23), clean-shaven, bronze Montefortino helmet with a tall feather crest, a bronze square chest plate, a long oval shield (scutum), two javelins (pila). |
| `type_legionary_marian.png` | A Roman legionary of about 50 BC, clean-shaven, Montefortino or Coolus bronze helmet, iron mail shirt (lorica hamata), oval scutum, a pilum, a short sword (gladius) on the right hip. |
| `type_freedman.png` | A Roman freedman shopkeeper, about 45, clean-shaven, the felt cap of freedom (pileus), a working tunic, shrewd and cheerful. |
| `type_slave.png` | A slave on a Roman estate, about 30, short hair, a rough sleeveless tunic, a downcast but unbroken look. |
| `type_merchant_greek.png` | A Greek merchant in Rome, about 50, trimmed beard, travelling hat (petasos) pushed back, a fine himation, a bag of coins. |

---

## 2. The title picture and the six acts

**Use for:** the title screen behind the menu, and the act intro and act result cards.
**Shape:** wide 16:9, at least 1920 × 1080.

**Style block (paste with every scene):**

> Painted scene for a historical strategy game set in the Roman Republic, in the style of a
> richly coloured storybook illustration with the grandeur of a 19th-century history painting:
> confident brush strokes, warm dramatic light, deep shadows, a clear focal point, figures
> small enough that the place and the moment read first. Everything exactly as in the Roman
> Republic of the year given: buildings of tufa, wood, terracotta and (later) marble, wool
> clothing, bronze armour, no later Imperial or medieval details. Wide 16:9. No text, no
> letters, no frame, no border, no watermark.

| File | Prompt (after the style block) |
|---|---|
| `title_rome.png` | Rome in the late Republic seen at golden hour from the Janiculum hill across the Tiber: the Capitol with the great Temple of Jupiter's red-tiled roof and gilded gable, the Forum valley below, the Palatine, red-tile roofs climbing the hills, smoke rising from hearths, a boat on the river; a single Roman in a white toga stands in the foreground with his back to us, looking at the city. Leave the upper middle third calm sky for the game's title. |
| `act1_republic_born.png` | Act I, 509 BC: in the small early Rome of timber and tufa houses, at dawn, a bearded Brutus stands on a rough wooden platform holding up a bloody dagger and swearing the crowd never to have a king again; the people's arms raised; the half-built Temple of Jupiter on the Capitol behind. |
| `act2_ashes.png` | Act II, 390 BC: Rome after the Gauls' sack, smoke over burnt roofs; in the foreground citizens clear rubble and begin rebuilding, and masons lay the first great blocks of grey tufa for a new city wall; Camillus, bearded, in a bronze breastplate, oversees them. |
| `act3_italy.png` | Act III, 312 BC: the Appian Way being built straight across the green plain south of Rome toward the Alban hills, workers laying polygonal paving stones, a line of a legion marching along the finished part, the first aqueduct's channel nearby. |
| `act4_carthage.png` | Act IV, 260 BC: a new Roman war fleet of quinqueremes with the boarding bridge (corvus) raised at the bow rows out to meet the Carthaginian fleet on a bright sea, oars flashing, Sicily's coast behind. |
| `act5_crisis.png` | Act V, 133 BC: the Capitol in Rome during an assembly: a riot breaks out, senators with the hems of their togas wrapped round their heads and carrying broken bench legs push through a crowd of farmers toward a young tribune in a white toga; the Temple of Jupiter above; a tense, ominous sky. |
| `act6_last_republic.png` | Act VI, 49 BC: at night, on the bank of the small river Rubicon, a general in a red cloak on horseback hesitates at the water's edge, torches behind him, a legion waiting in the dark, the far bank and the road to Rome ahead. |
| `act_won_bg.png` | A Roman triumph entering the Forum: a general in a purple embroidered toga with his face painted red rides a four-horse chariot; laurel branches, crowds, trumpets, the temples of the Forum behind. Joyful, golden light. |
| `act_lost_bg.png` | Rome's Senate house at dusk, empty benches, a single toga left on the floor, a broken bundle of rods (fasces) on the steps; quiet, melancholy, cold blue light. |

---

## 3. Glory, Liberty, the medals and the end cards

**Shape:** square 1:1, at least 1024 × 1024.

**Style block (paste with every one):**

> A single emblem for a historical strategy game, painted like an engraved and gilded Roman
> coin or medallion, rich metal with soft highlights and fine relief, centred, filling about
> 80% of the frame. Plain flat pure white background (#FFFFFF) with nothing else. Square 1:1.
> No text, no letters, no numbers, no frame, no watermark.

| File | Prompt (after the style block) |
|---|---|
| `emblem_glory.png` | **Glory**: a gold laurel wreath of a triumphing general, tied with a red ribbon. |
| `emblem_liberty.png` | **Liberty**: the felt cap of freedom (pileus) given to a freed slave, between two crossed rods (vindicta), on a bronze disc, as on Roman coins of Libertas. |
| `medal_bronze.png` | A bronze medallion: in relief, the front of the Senate house of Rome with a single citizen in a toga before it, a laurel border. Warm brown bronze. |
| `medal_silver.png` | A silver medallion: in relief, two clasped hands (concordia, the citizens at peace) above an olive branch, a laurel border. Bright silver. |
| `medal_gold.png` | A gold medallion: in relief, the goddess Roma seated on a pile of shields, a small globe in her hand, ships' rams around her, a laurel border. Rich gold. |
| `medal_none.png` | A cracked, tarnished dark bronze medallion: in relief, a single man's head with a laurel wreath (one man rules), a broken laurel border. |
| `end_won.png` | (Use the scene style of section 2, wide 16:9.) The Roman Forum at sunrise in 27 BC: citizens in white togas gather peacefully before the Senate house, two consuls with their lictors walk side by side, the Republic still free. |
| `end_lost.png` | (Use the scene style of section 2, wide 16:9.) The Roman Forum under a dark sky: soldiers line the steps of the Senate house, senators bow before one man on a raised chair whose face we do not see. |

---

## 4. Place icons for the city

**Use for:** the markers that float over the buildings that matter, and the list of Rome's
places. **Shape:** square 1:1, at least 512 × 512. They are seen small, so they must read at a
glance.

**Style block (paste with every icon):**

> A single bold game icon, a simple flat silhouette in warm gold (#E8B84A) with a thin dark
> brown outline (#3A2210), centred, filling about 75% of the frame, readable at 32 pixels.
> Plain flat pure white background (#FFFFFF). Square 1:1. No text, no letters, no frame, no
> shadow, no watermark.

| File | Prompt (after the style block) |
|---|---|
| `icon_senate.png` | The Senate: a Roman curule chair (sella curulis) with crossed curved legs. |
| `icon_temple.png` | A temple: a small Roman temple front with four columns and a triangular gable on a podium with steps. |
| `icon_treasury.png` | The treasury: a strongbox with a lock and a few coins in front of it. |
| `icon_assembly.png` | The people's assembly: a voting urn with a hand dropping a small tablet into it. |
| `icon_games.png` | The games: a two-horse racing chariot seen from the side. |
| `icon_harbour.png` | The harbour and the fleet: the bronze ram and curved prow of a warship. |
| `icon_army.png` | The army: a Roman manipular standard, a pole with a raised open hand on top and discs below. |
| `icon_house.png` | A family's house: a Roman house front with a doorway between two pilasters and a tiled roof. |
| `icon_law.png` | The law: two bronze tablets with rounded tops, side by side (the Twelve Tables), blank. |
| `icon_market.png` | A market: a set of balance scales. |
| `icon_objective.png` | An objective: a laurel-wrapped Roman military standard planted in the ground, bright. |

---

## 5. Chapter illustrations

**Use for:** the picture at the top of each history chapter card (the decisions the player
makes). **Shape:** wide 16:9, at least 1600 × 900. **Style:** the scene style block of section
2, then the subject. These are optional and many: do the ones in the act you are playing.

**How each prompt is made:** "Act" and "Year" place it; the text is the chapter's title, its
place and the first line of its story in the game. For any chapter, paste:

> [scene style block] The moment: [the text from the table]. Show the place and the people
> at the moment of decision, in the year given.

| File | Act | Year | The moment |
|---|---|---|---|
{{CHAPTERS}}

