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
| `person_l_iunius_brutus.png` | 509 BC | **Lucius Iunius Brutus**: the founder of the Republic in 509 BC, about 45, full dark beard, grim and resolute, a dagger-sharp stare; he has just sworn the people never again to suffer a king. |
| `person_l_tarquinius_collatinus.png` | 509 BC | **Lucius Tarquinius Collatinus**: about 40, full beard, a grieving and uneasy face (the husband of Lucretia, soon exiled for his royal name). |
| `person_m_horatius_pulvillus.png` | 509 BC | **Marcus Horatius Pulvillus**: a Roman of the Republic in 509 BC, about 45, full beard, dignified expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_p_valerius_publicola.png` | 509 BC | **Publius Valerius Publicola**: about 45, full beard, open and friendly face, 'the people's friend', lowering the consul's rods (fasces) before the assembly. |
| `person_t_lucretius_tricipitinus.png` | 508 BC | **Titus Lucretius Tricipitinus**: a Roman of the Republic in 508 BC, about 45, full beard, dignified expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_agrippa_menenius_lanatus.png` | 503 BC | **Agrippa Menenius Lanatus**: about 60, grey beard, kindly and patient, the man who told the plebs the fable of the belly and the limbs. |
| `person_sp_cassius_vecellinus.png` | 502 BC | **Spurius Cassius Vecellinus**: about 50, full beard, proud and ambitious, a reformer who proposed the first land law and was killed for it. |
| `person_t_larcius_flavus.png` | 501 BC | **Titus Larcius Flavus**: a Roman of the Republic in 501 BC, about 45, full beard, stern expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_a_postumius_albus_regillensis.png` | 499 BC | **Aulus Postumius Albus Regillensis**: a Roman of the Republic in 499 BC, about 45, full beard, dignified expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_ap_claudius_sabinus.png` | 495 BC | **Appius Claudius Sabinus Inregillensis**: a Roman of the Republic in 495 BC, about 45, full beard, stern and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_cn_marcius_coriolanus.png` | 488 BC | **Gnaeus Marcius Coriolanus**: about 35, full beard, haughty, bronze cuirass of an early Roman warrior, the oak-leaf civic crown of a man who saved a citizen. |
| `person_ap_claudius_crassus_decemvir.png` | 471 BC | **Appius Claudius Crassus Inregillensis Sabinus**: about 45, full beard, cold and imperious, the decemvir who wrote the laws and made himself a tyrant. |
| `person_t_quinctius_capitolinus_barbatus.png` | 471 BC | **Titus Quinctius Capitolinus Barbatus**: a Roman of the Republic in 471 BC, about 45, full beard, dignified expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_l_valerius_potitus_449.png` | 470 BC | **Lucius Valerius Potitus**: a Roman of the Republic in 470 BC, about 45, full beard, warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_quinctius_cincinnatus.png` | 460 BC | **Lucius Quinctius Cincinnatus**: about 60, grey beard, sunburnt farmer, plain rough tunic with the dictator's toga being placed on his shoulders, a ploughman's hands. |
| `person_l_icilius.png` | 456 BC | **Lucius Icilius**: a Roman of the Republic in 456 BC, about 32, full beard, warm and persuasive expression, plain off-white wool toga. |
| `person_m_horatius_barbatus.png` | 449 BC | **Marcus Horatius Barbatus**: a Roman of the Republic in 449 BC, about 45, full beard, warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_canuleius.png` | 445 BC | **Gaius Canuleius**: a Roman of the Republic in 445 BC, about 32, full beard, warm and persuasive and earnest expression, plain off-white wool toga. |
| `person_sp_maelius.png` | 439 BC | **Spurius Maelius**: about 45, full beard, rich plebeian grain dealer, warm and generous face, a basket of grain at his shoulder. |
| `person_m_furius_camillus.png` | 401 BC | **Marcus Furius Camillus**: the saviour of Rome after the Gauls, about 55 in 390 BC, full grey-streaked beard, pious and stern, bronze cuirass and the laurel wreath of a triumphing general. |
| `person_m_manlius_capitolinus.png` | 392 BC | **Marcus Manlius Capitolinus**: about 40, full beard, a soldier's face, the man woken by the sacred geese who threw the Gauls off the Capitol. |
| `person_l_sextius_lateranus.png` | 366 BC | **Lucius Sextius Sextinus Lateranus**: a Roman of the Republic in 366 BC, about 45, full beard, warm and persuasive and earnest expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_licinius_stolo.png` | 361 BC | **Gaius Licinius Stolo**: a Roman of the Republic in 361 BC, about 45, full beard, warm and persuasive and earnest expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_marcius_rutilus.png` | 357 BC | **Gaius Marcius Rutilus**: a Roman of the Republic in 357 BC, about 45, full beard, dignified expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_t_manlius_torquatus.png` | 353 BC | **Titus Manlius Imperiosus Torquatus**: about 30, full beard, hard and grim, wears a twisted gold torque (neck ring) taken from a giant Gaul he killed in single combat (Livy 7.10). |
| `person_m_valerius_corvus.png` | 348 BC | **Marcus Valerius Corvus**: about 25, beard, a raven perched on his bronze helmet: a raven fought beside him against a Gaul (Livy 7.26). |
| `person_p_decius_mus_340.png` | 340 BC | **Publius Decius Mus**: about 45, full beard, calm and resolved, his toga drawn over his head and girt for battle (cinctus Gabinus): he is about to give his life for victory (Livy 8.9). |
| `person_q_publilius_philo.png` | 339 BC | **Quintus Publilius Philo**: a Roman of the Republic in 339 BC, about 45, full beard, warm and persuasive expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_c_maenius.png` | 338 BC | **Gaius Maenius**: a Roman of the Republic in 338 BC, about 45, full beard, dignified expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_sp_postumius_albinus_321.png` | 334 BC | **Spurius Postumius Albinus Caudinus**: a Roman of the Republic in 334 BC, about 45, full beard, wary expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_papirius_cursor.png` | 326 BC | **Lucius Papirius Cursor**: a Roman of the Republic in 326 BC, about 45, full beard, stern expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_q_fabius_maximus_rullianus.png` | 322 BC | **Quintus Fabius Maximus Rullianus**: a Roman of the Republic in 322 BC, about 45, full beard, bold expression, early Roman bronze breastplate, a crested Etruscan-style bronze helmet under one arm. |
| `person_p_decius_mus_295.png` | 312 BC | **Publius Decius Mus**: about 40, beard, calm and resolved, toga drawn over his head and girt for battle like his father before him (Livy 10.28). |
| `person_ap_claudius_caecus.png` | 307 BC | **Appius Claudius Caecus**: about 70, clean-shaven, old and blind with clouded eyes, proud and fierce, the builder of the Appian Way and the first aqueduct. |
| `person_cn_flavius.png` | 304 BC | **Gnaeus Flavius**: about 30, clean-shaven, son of a freed slave, a clerk's ink-stained fingers holding a wax tablet, sharp and ambitious. |
| `person_m_atilius_regulus.png` | 294 BC | **Marcus Atilius Regulus**: about 50, clean-shaven, gaunt and proud, a prisoner of Carthage in a plain tunic, keeping his word to go back to die. |
| `person_m_curius_dentatus.png` | 290 BC | **Manius Curius Dentatus**: about 50, clean-shaven, a farmer-general eating turnips by his hearth, plain rough clothes, incorruptible. |
| `person_c_fabricius_luscinus.png` | 282 BC | **Gaius Fabricius Luscinus**: about 50, clean-shaven, poor and incorruptible, plain toga, the man Pyrrhus could neither bribe nor frighten. |
| `person_ti_coruncanius.png` | 280 BC | **Tiberius Coruncanius**: a Roman of the Republic in 280 BC, about 45, clean-shaven, dignified expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_ap_claudius_caudex.png` | 264 BC | **Appius Claudius Caudex**: a Roman of the Republic in 264 BC, about 45, clean-shaven, bold expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_m_fulvius_flaccus_264.png` | 264 BC | **Marcus Fulvius Flaccus**: a Roman of the Republic in 264 BC, about 45, clean-shaven, dignified expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_m_valerius_maximus_messalla.png` | 263 BC | **Manius Valerius Maximus Messalla**: a Roman of the Republic in 263 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_l_postumius_megellus.png` | 262 BC | **Lucius Postumius Megellus**: a Roman of the Republic in 262 BC, about 45, clean-shaven, dignified expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_duilius.png` | 260 BC | **Gaius Duilius**: about 45, clean-shaven, Rome's first sea victor, bronze cuirass, a ship's bronze ram (rostrum) behind him. |
| `person_cn_cornelius_scipio_asina.png` | 260 BC | **Gnaeus Cornelius Scipio Asina**: a Roman of the Republic in 260 BC, about 45, clean-shaven, dignified expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_a_atilius_caiatinus.png` | 258 BC | **Aulus Atilius Caiatinus**: a Roman of the Republic in 258 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_l_caecilius_metellus_251.png` | 251 BC | **Lucius Caecilius Metellus**: a Roman of the Republic in 251 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_p_claudius_pulcher_249.png` | 249 BC | **Publius Claudius Pulcher**: a Roman of the Republic in 249 BC, about 45, clean-shaven, proud expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_lutatius_catulus.png` | 242 BC | **Gaius Lutatius Catulus**: a Roman of the Republic in 242 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_ti_sempronius_gracchus_215.png` | 238 BC | **Tiberius Sempronius Gracchus**: a Roman of the Republic in 238 BC, about 45, clean-shaven, warm and persuasive expression, bronze muscled cuirass and a red general's cloak. |
| `person_q_fulvius_flaccus_237.png` | 237 BC | **Quintus Fulvius Flaccus**: a Roman of the Republic in 237 BC, about 45, clean-shaven, stern expression, bronze muscled cuirass and a red general's cloak. |
| `person_q_fabius_maximus_cunctator.png` | 233 BC | **Quintus Fabius Maximus Verrucosus**: the Delayer, about 65 in 217 BC, clean-shaven, patient and shrewd, a small wart on his upper lip (his name Verrucosus, Plutarch Fabius 1). |
| `person_c_flaminius.png` | 223 BC | **Gaius Flaminius**: a Roman of the Republic in 223 BC, about 45, clean-shaven, bold and warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_cn_cornelius_scipio_calvus.png` | 222 BC | **Gnaeus Cornelius Scipio Calvus**: a Roman of the Republic in 222 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_claudius_marcellus.png` | 222 BC | **Marcus Claudius Marcellus**: 'the sword of Rome', about 55, clean-shaven, battle-hardened, bronze cuirass, a fierce and fearless face. |
| `person_m_minucius_rufus.png` | 221 BC | **Marcus Minucius Rufus**: a Roman of the Republic in 221 BC, about 45, clean-shaven, bold expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_aemilius_paullus_216.png` | 219 BC | **Lucius Aemilius Paullus**: about 50, clean-shaven, grave and doomed, bronze cuirass, the consul who died at Cannae. |
| `person_m_livius_salinator.png` | 219 BC | **Marcus Livius Salinator**: a Roman of the Republic in 219 BC, about 45, clean-shaven, proud expression, bronze muscled cuirass and a red general's cloak. |
| `person_p_cornelius_scipio_218.png` | 218 BC | **Publius Cornelius Scipio**: a Roman of the Republic in 218 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_ti_sempronius_longus.png` | 218 BC | **Tiberius Sempronius Longus**: a Roman of the Republic in 218 BC, about 45, clean-shaven, bold expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_terentius_varro.png` | 216 BC | **Gaius Terentius Varro**: about 45, clean-shaven, a butcher's son turned consul, confident and rash, the man who led Rome to Cannae. |
| `person_c_claudius_nero.png` | 207 BC | **Gaius Claudius Nero**: a Roman of the Republic in 207 BC, about 45, clean-shaven, bold expression, bronze muscled cuirass and a red general's cloak. |
| `person_p_cornelius_scipio_africanus.png` | 205 BC | **Publius Cornelius Scipio Africanus**: the conqueror of Hannibal, about 30, clean-shaven, handsome, long hair swept back, calm and magnetic, muscled cuirass and red cloak. |
| `person_t_quinctius_flamininus.png` | 198 BC | **Titus Quinctius Flamininus**: about 30, short curly beard as on his Greek gold coin, Greek-loving and charming, muscled cuirass. |
| `person_m_porcius_cato.png` | 195 BC | **Marcus Porcius Cato**: Cato the Elder, about 50, clean-shaven, red hair and grey eyes (Plutarch Cato Major 1), weathered farmer's face, plain undyed toga, severe and blunt. |
| `person_l_cornelius_scipio_asiaticus.png` | 190 BC | **Lucius Cornelius Scipio Asiaticus**: a Roman of the Republic in 190 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_fulvius_nobilior.png` | 189 BC | **Marcus Fulvius Nobilior**: a Roman of the Republic in 189 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_aemilius_lepidus_187.png` | 187 BC | **Marcus Aemilius Lepidus**: a Roman of the Republic in 187 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_ap_claudius_pulcher_143.png` | 185 BC | **Appius Claudius Pulcher**: a Roman of the Republic in 185 BC, about 45, clean-shaven, proud and warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_aemilius_paullus_macedonicus.png` | 182 BC | **Lucius Aemilius Paullus**: about 60, clean-shaven, dignified and austere, the conqueror of Macedon at Pydna, triumphal laurel. |
| `person_ti_sempronius_gracchus_177.png` | 177 BC | **Tiberius Sempronius Gracchus**: a Roman of the Republic in 177 BC, about 45, clean-shaven, stern and honest expression, bronze muscled cuirass and a red general's cloak. |
| `person_p_cornelius_scipio_nasica_corculum.png` | 162 BC | **Publius Cornelius Scipio Nasica Corculum**: a Roman of the Republic in 162 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_p_cornelius_scipio_aemilianus.png` | 147 BC | **Publius Cornelius Scipio Aemilianus**: about 40, clean-shaven, cultured and stern, the destroyer of Carthage in 146 BC, muscled cuirass. |
| `person_l_mummius_achaicus.png` | 146 BC | **Lucius Mummius Achaicus**: a Roman of the Republic in 146 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_q_caecilius_metellus_macedonicus.png` | 143 BC | **Quintus Caecilius Metellus Macedonicus**: a Roman of the Republic in 143 BC, about 45, clean-shaven, severe expression, bronze muscled cuirass and a red general's cloak. |
| `person_c_laelius_sapiens.png` | 140 BC | **Gaius Laelius Sapiens**: a Roman of the Republic in 140 BC, about 45, clean-shaven, wary and thoughtful expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_p_cornelius_scipio_nasica_serapio.png` | 138 BC | **Publius Cornelius Scipio Nasica Serapio**: about 50, clean-shaven, a hard patrician, the hem of his toga wrapped round his head, leading the senators who clubbed Tiberius Gracchus. |
| `person_c_hostilius_mancinus.png` | 137 BC | **Gaius Hostilius Mancinus**: a Roman of the Republic in 137 BC, about 45, clean-shaven, wary expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_ti_sempronius_gracchus_133.png` | 137 BC | **Tiberius Sempronius Gracchus**: Tiberius Gracchus, about 30, clean-shaven, earnest and idealistic, tribune of the plebs in a plain white toga, speaking for land for the poor. |
| `person_l_calpurnius_piso_frugi.png` | 133 BC | **Lucius Calpurnius Piso Frugi**: a Roman of the Republic in 133 BC, about 45, clean-shaven, thoughtful and honest expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_m_octavius_133.png` | 133 BC | **Marcus Octavius**: a Roman of the Republic in 133 BC, about 32, clean-shaven, severe expression, plain off-white wool toga. |
| `person_p_mucius_scaevola_133.png` | 133 BC | **Publius Mucius Scaevola**: a Roman of the Republic in 133 BC, about 45, clean-shaven, wary expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_sempronius_gracchus.png` | 126 BC | **Gaius Sempronius Gracchus**: Gaius Gracchus, about 32, clean-shaven, fiery and passionate orator, plain white toga slipping off one shoulder as he speaks. |
| `person_m_fulvius_flaccus_125.png` | 125 BC | **Marcus Fulvius Flaccus**: a Roman of the Republic in 125 BC, about 45, clean-shaven, bold and warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_opimius.png` | 121 BC | **Lucius Opimius**: a Roman of the Republic in 121 BC, about 45, clean-shaven, cold and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_papirius_carbo_120.png` | 120 BC | **Gaius Papirius Carbo**: a Roman of the Republic in 120 BC, about 45, clean-shaven, warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_q_mucius_scaevola_pontifex.png` | 117 BC | **Quintus Mucius Scaevola**: a Roman of the Republic in 117 BC, about 23, clean-shaven, honest expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_m_aemilius_scaurus.png` | 115 BC | **Marcus Aemilius Scaurus**: a Roman of the Republic in 115 BC, about 48, clean-shaven, proud and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_cn_papirius_carbo_85.png` | 113 BC | **Gnaeus Papirius Carbo**: a Roman of the Republic in 113 BC, about 45, clean-shaven, warm and persuasive expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_livius_drusus_122.png` | 112 BC | **Marcus Livius Drusus**: a Roman of the Republic in 112 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_q_caecilius_metellus_numidicus.png` | 109 BC | **Quintus Caecilius Metellus Numidicus**: a Roman of the Republic in 109 BC, about 45, clean-shaven, stern and severe expression, bronze muscled cuirass and a red general's cloak. |
| `person_c_marius.png` | 107 BC | **Gaius Marius**: Gaius Marius, about 55, clean-shaven, rough and craggy soldier's face, heavy brows, a 'new man' with no famous ancestors, muscled cuirass and red cloak. |
| `person_p_rutilius_rufus.png` | 105 BC | **Publius Rutilius Rufus**: a Roman of the Republic in 105 BC, about 45, clean-shaven, stern and thoughtful expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_appuleius_saturninus.png` | 104 BC | **Lucius Appuleius Saturninus**: a Roman of the Republic in 104 BC, about 32, clean-shaven, bold and warm and persuasive expression, plain off-white wool toga. |
| `person_m_livius_drusus_91.png` | 102 BC | **Marcus Livius Drusus**: a Roman of the Republic in 102 BC, about 45, clean-shaven, proud and earnest expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_q_lutatius_catulus_102.png` | 102 BC | **Quintus Lutatius Catulus**: a Roman of the Republic in 102 BC, about 45, clean-shaven, thoughtful and severe expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_antonius_orator.png` | 99 BC | **Marcus Antonius**: a Roman of the Republic in 99 BC, about 44, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_cn_domitius_ahenobarbus_32.png` | 96 BC | **Gnaeus Domitius Ahenobarbus**: a Roman of the Republic in 96 BC, about 45, clean-shaven, bold and honest expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_licinius_crassus_orator.png` | 95 BC | **Lucius Licinius Crassus**: a Roman of the Republic in 95 BC, about 45, clean-shaven, thoughtful and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_marcius_philippus_91.png` | 91 BC | **Lucius Marcius Philippus**: a Roman of the Republic in 91 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_q_sertorius.png` | 90 BC | **Quintus Sertorius**: about 45, clean-shaven, a scarred general who lost an eye in battle (Plutarch Sertorius 4), a white fawn's head near his shoulder. |
| `person_cn_pompeius_strabo.png` | 89 BC | **Gnaeus Pompeius Strabo**: a Roman of the Republic in 89 BC, about 45, clean-shaven, calculating expression, bronze muscled cuirass and a red general's cloak. |
| `person_l_cornelius_sulla.png` | 88 BC | **Lucius Cornelius Sulla**: Sulla, about 55, clean-shaven, piercing pale blue-grey eyes, reddish-gold hair, his face blotched red and white 'like a mulberry sprinkled with meal' (Plutarch Sulla 2), cold and dangerous. |
| `person_p_sulpicius_rufus.png` | 88 BC | **Publius Sulpicius Rufus**: a Roman of the Republic in 88 BC, about 36, clean-shaven, bold and warm and persuasive expression, plain off-white wool toga. |
| `person_q_pompeius_rufus_88.png` | 88 BC | **Quintus Pompeius Rufus**: a Roman of the Republic in 88 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_cn_octavius_87.png` | 87 BC | **Gnaeus Octavius**: a Roman of the Republic in 87 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_l_cornelius_cinna.png` | 87 BC | **Lucius Cornelius Cinna**: a Roman of the Republic in 87 BC, about 45, clean-shaven, bold and warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_marius_minor.png` | 82 BC | **Gaius Marius**: a Roman of the Republic in 82 BC, about 27, clean-shaven, bold and cold expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_q_caecilius_metellus_pius.png` | 80 BC | **Quintus Caecilius Metellus Pius**: a Roman of the Republic in 80 BC, about 45, clean-shaven, severe expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_aemilius_lepidus_78.png` | 78 BC | **Marcus Aemilius Lepidus**: a Roman of the Republic in 78 BC, about 45, clean-shaven, bold and calculating expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_q_lutatius_catulus_78.png` | 78 BC | **Quintus Lutatius Catulus**: a Roman of the Republic in 78 BC, about 45, clean-shaven, honest and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_sergius_catilina.png` | 77 BC | **Lucius Sergius Catilina**: Catiline, about 45, clean-shaven, a ruined aristocrat, restless and menacing eyes. |
| `person_l_licinius_lucullus.png` | 74 BC | **Lucius Licinius Lucullus**: about 50, clean-shaven, refined and luxurious, conqueror in the East, fine purple-bordered toga. |
| `person_cn_pompeius_magnus.png` | 70 BC | **Gnaeus Pompeius Magnus**: Pompey the Great, about 45, clean-shaven, round fleshy face, his hair swept up in a quiff over the forehead like Alexander's (Plutarch Pompey 2), proud. |
| `person_m_licinius_crassus.png` | 70 BC | **Marcus Licinius Crassus**: Crassus, about 55, clean-shaven, the richest man in Rome, shrewd and calculating, fine toga, a heavy gold ring. |
| `person_q_hortensius_hortalus.png` | 69 BC | **Quintus Hortensius Hortalus**: about 60, clean-shaven, vain and elegant orator, carefully arranged toga folds. |
| `person_m_porcius_cato_uticensis.png` | 64 BC | **Marcus Porcius Cato**: Cato the Younger, about 45, clean-shaven, stern and unbending, a dark toga worn without a tunic as the old Romans did (Plutarch Cato Minor 6). |
| `person_c_antonius_hybrida.png` | 63 BC | **Gaius Antonius Hybrida**: a Roman of the Republic in 63 BC, about 45, clean-shaven, calculating expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_m_tullius_cicero.png` | 63 BC | **Marcus Tullius Cicero**: Cicero, about 60, clean-shaven, long thin neck (Plutarch Cicero 3), intelligent worried eyes, toga praetexta, a scroll of a speech in hand. |
| `person_t_labienus.png` | 63 BC | **Titus Labienus**: about 45, clean-shaven, a hard veteran general, muscled cuirass. |
| `person_p_clodius_pulcher.png` | 61 BC | **Publius Clodius Pulcher**: Clodius, about 35, clean-shaven, a patrician turned plebeian rabble-rouser, cocky grin. |
| `person_c_iulius_caesar.png` | 59 BC | **Gaius Iulius Caesar**: Julius Caesar, about 55, clean-shaven, tall and fair-skinned, keen dark eyes, thin face, thinning hair combed forward, the laurel wreath he loved to wear (Suetonius Julius 45). |
| `person_m_calpurnius_bibulus.png` | 59 BC | **Marcus Calpurnius Bibulus**: a Roman of the Republic in 59 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta), a fold of the toga drawn over the head as at a sacrifice. |
| `person_a_gabinius.png` | 58 BC | **Aulus Gabinius**: a Roman of the Republic in 58 BC, about 45, clean-shaven, warm and persuasive expression, bronze muscled cuirass and a red general's cloak. |
| `person_l_calpurnius_piso_caesoninus.png` | 58 BC | **Lucius Calpurnius Piso Caesoninus**: a Roman of the Republic in 58 BC, about 45, clean-shaven, wary and thoughtful expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_t_annius_milo.png` | 57 BC | **Titus Annius Milo**: about 40, clean-shaven, a street-gang leader in a toga, broad shoulders, a boxer's nose. |
| `person_c_scribonius_curio.png` | 54 BC | **Gaius Scribonius Curio**: a Roman of the Republic in 54 BC, about 30, clean-shaven, bold and calculating expression, plain off-white wool toga. |
| `person_l_domitius_ahenobarbus_54.png` | 54 BC | **Lucius Domitius Ahenobarbus**: a Roman of the Republic in 54 BC, about 45, clean-shaven, proud and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_cassius_longinus.png` | 53 BC | **Gaius Cassius Longinus**: Cassius, about 42, clean-shaven, lean and hungry-looking, sharp and resentful. |
| `person_m_iunius_brutus.png` | 53 BC | **Marcus Iunius Brutus**: Brutus the tyrannicide, about 40, short dark beard (as on his coins after 44 BC), brooding and earnest. |
| `person_q_caecilius_metellus_pius_scipio.png` | 52 BC | **Quintus Caecilius Metellus Pius Scipio**: a Roman of the Republic in 52 BC, about 45, clean-shaven, proud and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_ser_sulpicius_rufus.png` | 51 BC | **Servius Sulpicius Rufus**: a Roman of the Republic in 51 BC, about 55, clean-shaven, wary and thoughtful expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_claudius_marcellus_49.png` | 50 BC | **Gaius Claudius Marcellus**: a Roman of the Republic in 50 BC, about 45, clean-shaven, severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_cornelius_lentulus_crus.png` | 49 BC | **Lucius Cornelius Lentulus Crus**: a Roman of the Republic in 49 BC, about 45, clean-shaven, proud and severe expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_p_vatinius.png` | 47 BC | **Publius Vatinius**: a Roman of the Republic in 47 BC, about 45, clean-shaven, bold and warm and persuasive expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_m_aemilius_lepidus_triumvir.png` | 46 BC | **Marcus Aemilius Lepidus**: about 45, clean-shaven, the weakest of the three triumvirs, uneasy, pontifex's toga. |
| `person_c_trebonius.png` | 45 BC | **Gaius Trebonius**: a Roman of the Republic in 45 BC, about 45, clean-shaven, dignified expression, bronze muscled cuirass and a red general's cloak. |
| `person_d_iunius_brutus_albinus.png` | 45 BC | **Decimus Iunius Brutus Albinus**: a Roman of the Republic in 45 BC, about 36, clean-shaven, bold expression, bronze muscled cuirass and a red general's cloak. |
| `person_m_antonius.png` | 44 BC | **Marcus Antonius**: Mark Antony, about 45, short curly beard, broad forehead and hooked nose like a Hercules (Plutarch Antony 4), powerful build, muscled cuirass and red cloak. |
| `person_p_cornelius_dolabella.png` | 44 BC | **Publius Cornelius Dolabella**: a Roman of the Republic in 44 BC, about 26, clean-shaven, calculating and rash expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_a_hirtius.png` | 43 BC | **Aulus Hirtius**: a Roman of the Republic in 43 BC, about 45, clean-shaven, wary and thoughtful expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_iulius_caesar_octavianus.png` | 43 BC | **Gaius Iulius Caesar Octavianus**: Octavian, about 25 (later Augustus), clean-shaven, fair slightly curly hair, clear bright eyes (Suetonius Augustus 79), slight and cool, calculating. |
| `person_c_vibius_pansa.png` | 43 BC | **Gaius Vibius Pansa Caetronianus**: a Roman of the Republic in 43 BC, about 45, clean-shaven, wary expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_l_munatius_plancus.png` | 42 BC | **Lucius Munatius Plancus**: a Roman of the Republic in 42 BC, about 45, clean-shaven, wary expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_c_asinius_pollio.png` | 40 BC | **Gaius Asinius Pollio**: a Roman of the Republic in 40 BC, about 36, clean-shaven, thoughtful and honest expression, white wool toga with the purple border of a magistrate (toga praetexta). |
| `person_m_vipsanius_agrippa.png` | 37 BC | **Marcus Vipsanius Agrippa**: Agrippa, about 30, clean-shaven, heavy brow and stern square face, the naval crown with ships' rams (corona rostrata). |
| `person_sex_pompeius.png` | 35 BC | **Sextus Pompeius**: about 30, short beard of mourning for his father, sea-king of Sicily, cuirass, the sea behind him. |
| `person_m_valerius_messalla_corvinus.png` | 31 BC | **Marcus Valerius Messalla Corvinus**: a Roman of the Republic in 31 BC, about 33, clean-shaven, thoughtful expression, bronze muscled cuirass and a red general's cloak. |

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
| `chapter_r133_land_law.png` | V | 133 BC | **The Land Law of Tiberius Gracchus** (Rome, the Forum). A tribune of the plebs, Tiberius Sempronius Gracchus, stands before the assembly with a bill in his hand. |
| `chapter_r133_riot.png` | V | 133 BC | **Attalus's Will and the Riot on the Capitol** (The Capitol). News has come from Pergamum. |
| `chapter_r133_numantia.png` | V | 133 BC | **Numantia Starves** (Before Numantia). Scipio Aemilianus, who took Carthage, was voted a second consulship, the age law being set aside, to end a war the Romans were tired of. |
| `chapter_r133_aristonicus.png` | V | 131 BC | **Aristonicus Claims Asia** (The Senate House). Eumenes's son Aristonicus has taken the interior of the old kingdom of Pergamum in arms, saying that the cities were meant to be free, not Roman. |
| `chapter_r133_scipio_allies.png` | V | 129 BC | **The Allies' Champion** (The Senate House). The land commission has gone to work and the Italian allies are in trouble. |
| `chapter_r133_flaccus.png` | V | 125 BC | **Citizenship for the Italians?** (The Forum). The consul Marcus Fulvius Flaccus is also one of the land commissioners. |
| `chapter_r133_gaius_laws.png` | V | 123 BC | **Gaius Gracchus and the Grain Law** (The Forum). Gaius Gracchus, Tiberius's younger brother, is tribune and a more eloquent speaker than his brother. |
| `chapter_r133_gaius_fall.png` | V | 121 BC | **The Last Decree** (The Aventine). Gaius has lost the favour of the crowd. |
| `chapter_r133_gaul.png` | V | 120 BC | **Bituitus in Chains, Gaul in Reach** (The Senate House). The consul Quintus Fabius Maximus has beaten the Allobroges and the Arvernian king Bituitus on the Rhône; a hundred and twenty thousand of Bituitus's army are said to have fallen. |
| `chapter_r133_jugurtha.png` | V | 112 BC | **Cirta and the King Who Can Be Bought** (The Senate House). King Micipsa's adopted son Jugurtha has murdered Hiempsal and besieged Adherbal in Cirta. |
| `chapter_r133_marius.png` | V | 107 BC | **Marius Asks for Men** (The Forum). Gaius Marius, a new man raised to high office, has won the consulship. |
| `chapter_r133_arausio.png` | V | 105 BC | **Arausio** (The Senate House). Jugurtha is a prisoner. |
| `chapter_r133_vercellae.png` | V | 101 BC | **The Plain of Vercellae** (Vercellae). Marius has destroyed the Teutones and Ambrones near Aquae Sextiae and was made consul for the fifth time in his absence. |
| `chapter_r133_saturninus.png` | V | 100 BC | **Saturninus and the Veterans** (The Forum). Marius, in his sixth consulship, has made himself hated by supporting the tribune Saturninus in many things, including the murder of a rival for the tribunate. |
| `chapter_r133_drusus.png` | V | 91 BC | **Livius Drusus Promises Citizenship** (The Forum). The knights hold the courts, and the Senate cannot bear their power. |
| `chapter_r133_citizenship.png` | V | 90 BC | **The Franchise as the Price of Peace** (The Senate House). Italy is in flames from the Adriatic to the Liris. |
| `chapter_r133_sulla_march.png` | V | 88 BC | **Sulla Marches on Rome** (The road to Rome). King Mithridates has invaded Bithynia and Phrygia, and the consul Sulla has drawn the command of the war. |
| `chapter_r133_mithridates.png` | V | 88 BC | **The Day of the Italians in Asia** (Ephesus). King Mithridates has overrun Bithynia and Phrygia, and a decree goes out through the cities of Asia from his headquarters: all Italians, men, women and children, are to be killed on one day. |
| `chapter_r133_sulla_dictator.png` | V | 82 BC | **The Dictator Without a Term** (The Forum). Sulla has come home from the east and crushed the Marian side in Italy; Norba has fallen in fire and murder. |
| `chapter_r133_pompey_east.png` | V | 66 BC | **A Command Without a Limit** (The Rostra). Pompey has cleared the sea of pirates in less than three months: he divided the Mediterranean into thirteen districts, with five hundred ships and a hundred and twenty thousand foot, took ninety bronze-beaked ships in surrender, and spared more than twenty thousand pirate prisoners. |
| `chapter_r133_mithridates_end.png` | V | 63 BC | **The End of the King** (Panticapaeum). Mithridates, driven to the Bosporus, with his own son Pharnaces in revolt and his army against him, takes poison, but he has so long accustomed himself to antidotes that it has no effect. |
| `chapter_r264_messana.png` | IV | 264 BC | **The Appeal from Messana** (Rome, the Forum). Across the straits, in Messana, sit the Mamertines - the "sons of Mars", Campanian mercenaries who took the town a generation ago by murdering its men and marrying its women. |
| `chapter_r264_hiero.png` | IV | 263 BC | **Hiero Changes Sides** (Before the walls of Syracuse). Your consuls have marched to the very walls of Syracuse, and sixty-seven Sicilian towns have gone over to Rome. |
| `chapter_r264_fleet.png` | IV | 261 BC | **A Fleet from a Wreck** (The shipyards of Ostia). Agrigentum has fallen after a seven-month siege, but the war has not moved. |
| `chapter_r264_regulus.png` | IV | 256 BC | **Regulus in Africa** (Tunis, within sight of Carthage). At Ecnomus your fleet met Carthage's in what may be the greatest sea battle ever fought - some three hundred thousand men at the oars and on the decks - and won. |
| `chapter_r264_drepana.png` | IV | 249 BC | **The Sacred Chickens** (Off Drepana, at dawn). The consul Publius Claudius Pulcher means to surprise the Punic fleet in the harbour of Drepana at first light. |
| `chapter_r264_citizens_fleet.png` | IV | 242 BC | **The Citizens' Fleet** (The Senate house). The treasury is empty. |
| `chapter_r264_lutatius.png` | IV | 241 BC | **The Peace of Lutatius** (Mount Eryx, Sicily). Hamilcar Barca comes down from Eryx to treat with the consul. |
| `chapter_r264_sardinia.png` | IV | 238 BC | **The Mercenaries' Gift** (Rome). Carthage could not pay the army that fought for her in Sicily. |
| `chapter_r264_ebro.png` | IV | 226 BC | **A Line on the Ebro** (New Carthage, Spain). In Spain, Hamilcar Barca conquered half a country before he drowned in a river in 228 BC. |
| `chapter_r264_telamon.png` | IV | 225 BC | **The Gauls at Telamon** (Etruria). Seventy thousand Gauls - Boii, Insubres and spearmen from beyond the Alps, the Gaesatae, who fight naked for glory - have poured into Etruria and sacked it to within three days' march of Rome. |
| `chapter_r264_saguntum.png` | IV | 218 BC | **Peace or War in a Fold of a Toga** (The council chamber of Carthage). Hannibal, Hamilcar's son, was twenty-six when the army in Spain made him its general. |
| `chapter_r264_cannae.png` | IV | 216 BC | **The Delayer** (Apulia). Hannibal came down from the Alps with twenty-six thousand men left, and destroyed one Roman army at the Trebia and another at Lake Trasimene, where the consul Flaminius died with fifteen thousand of his men in the fog. |
| `chapter_r264_archimedes.png` | IV | 213 BC | **The Engines of Archimedes** (Syracuse). Old Hiero is dead; his young grandson went over to Carthage and was murdered, and Syracuse has shut its gates against Rome. |
| `chapter_r264_ad_portas.png` | IV | 211 BC | **Hannibal at the Gates** (Rome, the Colline Gate). Your armies have Capua - the second city of Italy, which went over to Hannibal after Cannae - under siege. |
| `chapter_r264_scipio_spain.png` | IV | 210 BC | **A Young Man for Spain** (The Campus Martius). In Spain both Scipio brothers, your generals there, have been killed in the same month, and their armies broken. |
| `chapter_r264_to_africa.png` | IV | 204 BC | **Carry the War to Africa** (The Senate house). Scipio is consul. |
| `chapter_r264_zama.png` | IV | 202 BC | **Zama** (The plain of Zama, Africa). The two greatest generals of the age meet between their armies, each with an interpreter. |
| `chapter_r264_delenda.png` | IV | 150 BC | **Carthago Delenda Est** (The Senate house). Old Marcus Porcius Cato has come back from an embassy to Africa. |
| `chapter_r264_fall_of_carthage.png` | IV | 146 BC | **The Fires of Carthage** (Carthage). For six days and nights your soldiers have fought their way up the streets from the harbour to the citadel, house by house, roof by roof. |
| `chapter_rome_latin_demand.png` | III | 340 BC | **The Latin Demand** (The Capitol, Rome). You are Titus Manlius Torquatus, consul for the third time, with Publius Decius Mus at your side. |
| `chapter_rome_manlian_discipline.png` | III | 340 BC | **Orders Out of Rank** (The Roman camp near Capua). The Latins speak your language, wear your armour, fight in your formations and have served beside your soldiers for generations; centurions have been comrades of centurions. |
| `chapter_rome_veseris.png` | III | 340 BC | **The Veseris** (The foot of Vesuvius). The night before, the same dream came to you and to Decius: a man larger than any mortal, saying that of the two sides one general and one army were owed to the gods below, and that whichever general devoted the enemy's army and himself would give his side the victory. |
| `chapter_rome_latin_settlement.png` | III | 338 BC | **The Settlement of Latium** (The Senate house, Rome). You are Lucius Furius Camillus, consul, and with your colleague Gaius Maenius you have broken the Latins: Maenius at the river Astura, you at Pedum, which you took by storm the same day you beat its allies. |
| `chapter_rome_privernum.png` | III | 329 BC | **Those Who Deserve Freedom** (The Senate house, Rome). You are Gaius Plautius, consul. |
| `chapter_rome_palaepolis.png` | III | 327 BC | **Palaepolis** (The coast of Campania). You are Quintus Publilius Philo, consul for the second time. |
| `chapter_rome_papirius_fabius.png` | III | 325 BC | **The Dictator and the Master of the Horse** (The Roman camp in Samnium). You are Lucius Papirius Cursor, dictator, called by Livy by far the most celebrated general of the age. |
| `chapter_rome_caudine.png` | III | 321 BC | **The Caudine Forks** (A mountain pass in Samnium). You are Spurius Postumius Albinus, consul. |
| `chapter_rome_appia.png` | III | 312 BC | **The Censor Who Would Not Go** (The Forum, Rome). You are Appius Claudius, censor, of the family whose men have always been proud and inflexible. |
| `chapter_rome_ciminian.png` | III | 310 BC | **The Ciminian Forest** (The Roman camp before Sutrium). You are Quintus Fabius Maximus, consul, who took over the army at Sutrium. |
| `chapter_rome_flavius.png` | III | 304 BC | **The Scribe's Calendar** (The Forum). You are Gnaeus Flavius, son of a freed slave, a scribe, now curule aedile. |
| `chapter_rome_ogulnian.png` | III | 300 BC | **The Tribunes Ogulnii** (The Forum). You are Marcus Valerius Corvus, consul with Quintus Appuleius. |
| `chapter_rome_lucania.png` | III | 298 BC | **Lucania Asks for Help** (The Senate house, Rome). You are Lucius Cornelius Scipio, consul, with Gnaeus Fulvius. |
| `chapter_rome_sentinum.png` | III | 295 BC | **Sentinum** (A plain in Umbria). You are Quintus Fabius Maximus Rullianus, consul with Publius Decius Mus, the son of the man who devoted himself at the Veseris. |
| `chapter_rome_sabines.png` | III | 290 BC | **The Sabine Triumphs** (The Forum). You are Manius Curius Dentatus, consul. |
| `chapter_rome_hortensia.png` | III | 287 BC | **The Plebeians on the Janiculum** (The Janiculum hill). You are Quintus Hortensius, made dictator in an emergency. |
| `chapter_rome_senones.png` | III | 283 BC | **The Envoys of Arretium** (The Senate house, Rome). You are a consul of the year, and the news from Etruria is bad. |
| `chapter_rome_tarentine_ships.png` | III | 282 BC | **The Ships off Tarentum** (The Gulf of Tarentum). You are a consul of the year. |
| `chapter_rome_heraclea.png` | III | 280 BC | **The River Siris** (The banks of the Siris, near Heraclea). You are Publius Valerius Laevinus, consul. |
| `chapter_rome_cineas.png` | III | 279 BC | **Cineas in the Senate** (The Senate house). You are Appius Claudius, called the Blind, who made the road and brought the water in thirty-three years ago. |
| `chapter_rome_beneventum.png` | III | 275 BC | **Pyrrhus Returns** (A hill camp near Beneventum). You are Manius Curius Dentatus, consul. |
| `chapter_rome_tarentum.png` | III | 272 BC | **The Fall of Tarentum** (Tarentum). You are Papirius Cursor, consul. |
| `chapter_rome_silver.png` | III | 268 BC | **Silver for Rome** (The Roman treasury). Rome is founding colonies at Ariminum and Beneventum, and she has beaten Pyrrhus. |
| `chapter_r390_allia.png` | II | 390 BC | **The Eleventh Milestone** (The Senate house, Rome). The Senonian Gauls who were besieging Clusium have broken off. |
| `chapter_r390_ransom.png` | II | 390 BC | **Woe to the Vanquished** (The Capitol, Rome). The Gauls reached the city at sunset, found the gates open and no guard on the walls, and for a night did not dare to enter. |
| `chapter_r390_rebuild.png` | II | 389 BC | **Rome or Veii?** (The Curia Hostilia, Rome). The city is a heap of ashes. |
| `chapter_r390_manlius.png` | II | 385 BC | **The Saviour of the Capitol** (The Forum, Rome). Marcus Manlius, who woke to the geese and saved the Capitol, has turned against his own order. |
| `chapter_r390_licinian.png` | II | 367 BC | **The Licinian-Sextian Rogations** (The Forum, Rome). For ten years the tribunes Gaius Licinius Stolo and Lucius Sextius Lateranus have been re-elected. |
| `chapter_r390_torquatus.png` | II | 361 BC | **The Torque and the Gaul** (The bridge over the Anio). The Gauls have come back. |
| `chapter_r390_samnite_caere.png` | II | 354 BC | **Friends in the Hills and on the Coast** (The Senate house, Rome). The Tarquinians sacrificed three hundred and seven Roman prisoners in their forum four years ago. |
| `chapter_r390_corvus.png` | II | 349 BC | **The Crow on the Helmet** (The Roman camp, Latium). The Gauls are in Latium again, and the Romans are encamped against them. |
| `chapter_r390_capua.png` | II | 343 BC | **Capua Surrenders to Rome** (The Senate house, Rome). Livy opens this year with the words that his history now turns to wars greater than any recorded before. |
| `chapter_r390_mutiny.png` | II | 342 BC | **The Garrison at Capua** (Between Rome and Capua). A force was left to winter in Capua and Suessa to check the Samnites. |
| `chapter_r49_rubicon.png` | VI | 49 BC | **The Letter and the River** (The Senate House, Rome). The consuls of the year, Lucius Lentulus and Gaius Claudius Marcellus, did not want to read Caesar's letter; the tribunes Antony and Cassius made them. |
| `chapter_r49_flight.png` | VI | 49 BC | **The Retreat from Italy** (Brundisium). A false rumour that Caesar's cavalry is at the gates has panicked the city: when the consul Lentulus came to open the treasury to pay Pompey, he fled as soon as the sacred door was open, and the other magistrates followed. |
| `chapter_r49_spain.png` | VI | 49 BC | **An Army Without a General** (Ilerda and Massalia). Caesar has gone west to Spain, saying to his friends: "I go to meet an army without a leader, and I shall return to meet a leader without an army." Pompey's strongest forces are in Spain under his three lieutenants, Afranius, Petreius and Varro. |
| `chapter_r49_pharsalus.png` | VI | 48 BC | **The Plains of Pharsalus** (Thessaly). Caesar crossed to Greece and, in Suetonius's words, blockaded Pompey for almost four months behind mighty ramparts. |
| `chapter_r49_pompey_death.png` | VI | 48 BC | **Where Can Pompey Go?** (Pelusium). Pompey has taken on board his wife and friends and reached Attaleia, where sixty senators join him and triremes from Cilicia. |
| `chapter_r49_egypt.png` | VI | 47 BC | **A Queen in a Carpet, a King at Zela** (Alexandria and Pontus). Caesar, in Egypt, holds that the quarrels of princes are a matter for the Roman people and for him as consul: the late king's league with Rome was made under a law and a decree of the Senate. |
| `chapter_r49_thapsus.png` | VI | 46 BC | **Thapsus and Utica** (Africa). The Republic's remaining armies are in Africa: Scipio, Afranius and King Juba, whose Numidian horse destroyed Curio's army three years ago. |
| `chapter_r49_munda.png` | VI | 45 BC | **Munda** (Baetica). The nobles who escaped from Africa have gathered in Spain around Pompey's son, the younger Gnaeus Pompeius, with soldiers from Pharsalus and Africa, Spaniards and Celtiberians, and a great number of freed slaves who have been four years under discipline. |
| `chapter_r49_ides.png` | VI | 44 BC | **The Ides of March** (The Hall of Pompey). Caesar has held the dictatorship for life, a statue among those of the kings, a golden throne in the House, temples and altars beside those of the gods, a month named after him, and a priest of his own. |
| `chapter_r49_triumvirate.png` | VI | 43 BC | **Three Men Hold the State** (The meeting of the three). The consuls of the year are Pansa and Hirtius, and Cicero has spoken against Antony in the Senate. |
| `chapter_r49_philippi.png` | VI | 42 BC | **The Plains of Philippi** (Philippi). Brutus and Cassius have brought their armies to Philippi, where the plains between the armies are called the Campi Philippi, and, Plutarch says, Roman forces of such size had never before met. |
| `chapter_r49_parthians.png` | VI | 40 BC | **The Parthians Cross the Euphrates** (Syria). Pacorus, son of King Orodes, and Labienus, son of Titus Labienus, have taken the Parthian army over the Euphrates. |
| `chapter_r49_sextus.png` | VI | 36 BC | **Agrippa's Fleet** (Sicily). Sextus Pompeius, the younger son of Pompey, holds Sicily. |
| `chapter_r49_donations.png` | VI | 34 BC | **Queen of Kings** (Alexandria). In Alexandria Antony feasts the Alexandrians and, in the assembly, makes Cleopatra and her children sit by his side. |
| `chapter_r49_actium.png` | VI | 31 BC | **Actium** (The Ambracian Gulf). Antony lies at anchor off Actium, where Nicopolis now stands. |
| `chapter_r49_egypt_falls.png` | VI | 30 BC | **The Fall of Alexandria** (Alexandria). Antony has stabbed himself on a false message that Cleopatra is dead. |
| `chapter_r49_settlement.png` | VI | 27 BC | **The Settlement** (The Senate House). In the year of Caesar's seventh consulship and Agrippa's third, Octavian is to give up what he holds (Dio gives him a speech to that effect). |
| `chapter_r509_collatinus.png` | I | 509 BC | **The Name of Tarquin** (The assembly, Rome). The kings are gone. |
| `chapter_r509_conspiracy.png` | I | 509 BC | **The Consul's Sons** (The tribunal, Rome). Envoys have come from the Tarquins. |
| `chapter_r509_porsenna.png` | I | 508 BC | **Porsenna at the Janiculum** (The Sublician bridge, Rome). The Tarquins have taken refuge with Lars Porsenna, king of Clusium, and told him that if kings can be driven out the idea will spread. |
| `chapter_r509_clausus.png` | I | 504 BC | **A Sabine Comes to Rome** (The Senate house, Rome). The Sabines are in two minds about war with Rome, and have split. |
| `chapter_r509_regillus.png` | I | 496 BC | **Lake Regillus** (The Roman camp above the lake). The Latin war has smouldered for years. |
| `chapter_r509_secession.png` | I | 494 BC | **The Plebs on the Sacred Mount** (The Forum, Rome). The poor of Rome are heavily in debt, and the law lets a creditor chain his debtor. |
| `chapter_r509_cassian.png` | I | 493 BC | **The Treaty with the Latins** (The Senate house, Rome). The Latin cities beaten at Lake Regillus have been quiet. |
| `chapter_r509_coriolanus.png` | I | 491 BC | **Corn from Sicily** (The Senate house, Rome). A famine has followed the secession, for the fields were left unsown. |
| `chapter_r509_cassius.png` | I | 486 BC | **Land for the People** (The Forum, Rome). A treaty has been struck with the Hernici, and two-thirds of their land taken from them. |
| `chapter_r509_cremera.png` | I | 477 BC | **The Fabii at the Cremera** (The Senate house, Rome). Two years ago the consul Caeso Fabius stood in the Senate and said that for the war with Veii a standing band was better than a great army. |
| `chapter_r509_publilian.png` | I | 471 BC | **Tribunes by Tribe** (The Forum, Rome). Volero Publilius, a plebeian who had been a centurion and denied the consuls' right to make him a common soldier, was beat off a lictor in the Forum and was later elected tribune of the plebs. |
| `chapter_r509_terentilius.png` | I | 462 BC | **Five Men to Write the Law** (The Forum, Rome). The consuls are away at war, and one of the tribunes, Gaius Terentilius Harsa, has seized the chance. |
| `chapter_r509_cincinnatus.png` | I | 458 BC | **The Dictator from the Plough** (The Senate house, Rome). The Sabines have raided almost to the walls, and the plebs, despite their tribunes' objections, have enlisted. |
| `chapter_r509_decemvirs.png` | I | 451 BC | **Ten Men with the Power of Kings** (The Senate house, Rome). The three envoys have come back from Athens with the laws of Solon, and the tribunes are pressing harder than ever for the codification to begin. |
| `chapter_r509_verginia.png` | I | 449 BC | **Verginia and the Fall of the Ten** (The Forum, Rome). The second decemvirate has not given up power when the year ended, and its members have turned into tyrants. |
| `chapter_r509_canuleian.png` | I | 445 BC | **Marriage and the Consulship** (The Forum, Rome). The year starts with quarrels at home and abroad. |
| `chapter_r509_fidenae.png` | I | 438 BC | **The Murdered Envoys of Fidenae** (The Senate house, Rome). Fidenae, a Roman colony a few miles up the Tiber, has gone over to Lars Tolumnius, the king of Veii. |
| `chapter_r509_pay.png` | I | 406 BC | **Pay for the Soldiers** (The Senate house, Rome). The truce with Veii has run out, and Rome has declared war. |
| `chapter_r509_veii.png` | I | 396 BC | **The Mine under Veii** (The Roman camp before Veii). Veii has a king now, which the other Etruscan states disliked so much that the council at the Fanum Voltumnae refused to help it. |
| `chapter_r509_clusium.png` | I | 391 BC | **The Embassy to Clusium** (The Senate house, Rome). Veii and its land are in Roman hands. |

---

## What to reject (regenerate if you see any of these)

- **The wrong armour or standards.**
  - The silver eagle standard (aquila) appears only from Marius, about 104 BC.
  - The banded "segmented" armour (lorica segmentata) is Imperial, so it never belongs here.
  - There are no stirrups at all, and no medieval mail coifs, visors or kite shields.
- **The wrong clothing.**
  - A coloured toga: a citizen's toga is white wool. Magistrates add a purple border, a
    triumphing general wears purple and gold, and mourners wear dark.
  - Women in togas: Roman women wore the stola and palla.
- **The wrong faces.**
  - Beards on Romans after about 300 BC, except a short mourning beard (Brutus the
    tyrannicide, Sextus Pompey).
  - Clean-shaven men before 300 BC.
- **The wrong look for Egypt and Greece.**
  - Cleopatra in a Pharaoh's striped headdress: she dressed as a Macedonian Greek queen.
  - Gleaming white marble everywhere before about 150 BC: early Rome was tufa, timber, stucco
    and painted terracotta.
- **The wrong style.**
  - Any text, letters, numbers, Latin inscriptions or signatures on the picture.
  - A photographic or 3D-render look, or a cartoon look: keep the painted storybook style.

## Tips for Gemini

- **Gemini drifts on long sessions.** If the style starts to change, start a new chat. Paste
  the style block and attach two pictures you liked from that set.
- **If a face keeps coming out generic,** add one concrete detail from the table first,
  e.g. "a small wart on his upper lip" or "blind, clouded eyes".
- **If it adds a background scene to a portrait,** repeat: "Plain flat pale grey background,
  nothing behind the figure."
- **I can cut out the plain grey and white backgrounds.** You do not need transparent PNGs.
