# G1 — The game's purpose: a goal, a guided campaign, a Rome that makes sense (D-307)

## Why (the owner, 2026-11-30)

> Everything is incredibly disconnected. Rome is awkward to navigate and weird, it is unclear
> which buildings serve a purpose and there is barely any direction to the game. ... you got
> these cities, and then you zoom in, and all of a sudden it's Rome, and the borders of the
> Rome are cut off and weird. ... What are you trying to do? How do you win the game? There's
> no gamification. It's just a game with no purpose.

What a new player sees today (screenshots taken 2026-11-30 on 53f727f):

- **The map** opens with the old multi-civ interface: ten unlabelled numbers along the top,
  Ideas / Projects / World tabs, a Notebook of 48 ideas, Cities, End Turn. Nothing says what
  to do or why.
- **Zooming in on Rome on the map** shows a generic low-poly toy town drawn almost black.
  Zooming further fades into a completely different, detailed Rome.
- **The city** is a square of ground with jagged field edges floating in a grey void. A list
  of nine place names sits on the left, and every one of the thousands of buildings looks
  equally (un)important.
- **No goal, no win, no loss.** The design's victory (D-015: shares of population, trade and
  culture) belongs to the retired multi-civ game.

## The decisions (the owner chose both on 2026-11-30)

1. **The goal: save the Republic.** You are Rome's unseen guide from 509 BC. You grow Rome's
   **Glory**, and you must keep it a free **Republic**. History says the Republic dies, and
   the player tries to beat history.
   - **Glory** (*gloria*) is the score, and it only goes up or down for visible reasons.
   - **Liberty** (*libertas*), 0-100, is the Republic's health. If it reaches **0**, one man
     takes Rome and the game is **lost**.
   - The game is also **lost** if Rome itself is taken and held: a sack that Rome survives
     (390 BC) costs Glory but does not end the game.
   - The game is **won** by reaching **27 BC with Liberty above 0**, then graded:
     - **Bronze**: Glory at or above history's Glory (the *par*: what Rome really achieved).
     - **Silver**: Bronze, and no civil war fought.
     - **Gold**: Silver, and Rome holds the Mediterranean's coasts (the provinces listed in
       the data).
2. **One guided campaign in six acts.** It starts in 509 BC. Each act is a mission list with a
   deadline. Finishing an act unlocks starting directly at the next one. Free Play stays as a
   separate mode with no objectives.

| Act | Years | Title | The question it asks |
|---|---|---|---|
| I | 509-391 | The Republic Is Born | Can the new Republic survive its neighbours and its own poor? |
| II | 390-341 | Rome Rises from the Ashes | After the Gauls' sack: rebuild, wall the city, open the consulship |
| III | 340-265 | Master of Italy | Latins, Samnites and Pyrrhus: allies, not just conquest |
| IV | 264-134 | Rome against Carthage | The sea, Hannibal, Greece: power without losing the Republic |
| V | 133-50 | The Republic in Crisis | Land, citizenship, generals with their own armies |
| VI | 49-27 | The Last Republic | Caesar's war: the real ending is a monarchy, and you must not let it happen |

## What every screen must make obvious ("railroading")

- **What am I doing?** An act intro card at the start of each act. One advisor speaks: the
  situation in two sentences, the act's goal, its deadline, and "how you win the game"
  stated once in plain words.
- **What do I do next?** A **mission tracker**, always on screen, on the map and in the city:
  - the act and its years left;
  - Glory and Liberty bars, with the last change and why;
  - the **current objective** first, with a one-line *how* and a **Go there** button;
  - the other objectives folded below it.
- **Where?** Every objective names a place: a building in Rome or a province on the map.
  - **Go there** flies the camera to it, crossing between the map and the city if needed.
  - In the city, the target has a beacon, and an arrow at the screen's edge points to it when
    it is off screen.
- **Did it work?** Every Glory or Liberty change pops a short line ("+12 Glory: triumph of
  Camillus").
  - A completed objective plays a small fanfare card.
  - An act ends on a results card (objectives, Glory against par, Liberty), then the next act's
    intro.
  - The end of the game is a grading card: the Bronze/Silver/Gold medals, what history did, and
    what you did.
- **The first ten minutes teach.** Act I opens with three tutorial objectives that each need
  one click:
  1. Go to the Curia (Go there).
  2. Put a matter to the Senate (an action at the Curia).
  3. End the year.

  Then the real objectives begin.
- **End year** warns if an objective's deadline is this year and it is not done (with a
  "Do it now" button), but it never blocks.

## Rome that makes sense

- **Buildings that matter look different.** Every place with an action this year (from
  `view["places"]`), or the target of an objective, gets a floating icon marker. The icon shows
  its role (Senate, temple, treasury, assembly, games, harbour, army). Its name shows on hover
  and when close. Everything else is scenery and carries no marker.
- **Navigation.**
  - Click a marker or a list entry, and the camera flies there and frames the building.
  - Sensible zoom limits, with no flying off into the void.
  - A small compass and a mini-map of the city with the markers on it.
  - Keys and buttons to jump between the places in the list.
- **No edge to the world.** The city's ground continues to the horizon: a low-detail ring of
  countryside (fields, the Tiber, the hills and the roads leaving Rome) that fades into haze.
  The camera cannot be placed where the edge shows. The grey void and the jagged diamond
  field edges go.
- **One world, not two.**
  - On the map, Rome is no longer the black toy town. It is a clean city marker, coloured and
    lit like the rest of the map.
  - Zooming into it descends continuously, with clouds or haze, into the city model, at the
    same place and the same heading.
  - Leaving the city climbs back out to the map over Rome.
  - The map's other towns keep their markers. The point is that Rome on the map and Rome in
    the city read as the same place.

## The engine contract: `view["campaign"]`

The engine computes it every time the view is built. The client draws it and never computes
it. It is `None` in Free Play.

```json
{
  "mode": "campaign",
  "act": {"id": "act1", "n": 1, "of": 6, "title": "The Republic Is Born",
          "from": -509, "to": -391, "years_left": 118,
          "intro": {"speaker": "Augur", "text": "...", "goal": "...", "how_to_win": "..."}},
  "glory": {"value": 140, "par": 120, "par_at_end": 2400,
            "change": 12, "why": [{"text": "Triumph of Camillus", "delta": 12}]},
  "liberty": {"value": 72, "danger": false, "change": -3,
              "why": [{"text": "A dictator named for a second year", "delta": -3}]},
  "objectives": [
    {"id": "a1_tutorial_curia", "kind": "tutorial", "state": "open",
     "text": "Go to the Senate house", "how": "Press Go there, or click the Curia in Rome.",
     "deadline": null, "progress": null, "reward": {"glory": 5},
     "where": {"kind": "place", "monument_id": "curia_hostilia"}},
    {"id": "a1_porsenna", "kind": "main", "state": "open",
     "text": "Hold Rome against Lars Porsenna", "how": "...", "deadline": -504,
     "progress": null, "reward": {"glory": 40, "liberty": 5},
     "where": {"kind": "province", "province_id": "latium_vetus"}}
  ],
  "current": "a1_tutorial_curia",
  "popups": [{"text": "+12 Glory: triumph of Camillus", "glory": 12, "liberty": 0}],
  "outcome": null
}
```

- **`outcome`**, when an act or the game ends:
  `{"kind": "act_won" | "act_lost" | "won" | "lost", "title", "text", "grade": "gold" |
  "silver" | "bronze" | null, "next_act": "act2" | null, "summary": {...}}`.
- **Objective `state`**: `open`, `done` or `failed`. **`kind`**: `tutorial`, `main` (all must
  be done by the act's end, or the act is lost) or `bonus` (Glory only).
- **Act lost.** It costs Liberty and Glory but does **not** end the game, unless that drops
  Liberty to 0. The next act starts anyway. The owner wants direction, not a punishing
  restart loop.
- **Server.**
  - `new_game` takes `{"campaign": true, "act": "act1"}`; any act listed as unlocked can be
    started directly.
  - `ack_outcome` clears a shown outcome and moves on to the next act.
  - `campaign_unlocked` reads and writes the unlocked acts in the user's settings folder,
    which is not the save.
- **Determinism.** Glory, Liberty and objective states live in the game state, are computed
  only from recorded state and actions, and replay exactly. Every number is an int.
- **Data, not code** (CLAUDE.md). The acts, objectives, their conditions, rewards and pars live
  in YAML (`content/packs/europe/acts_rome.yaml`).
  - Each objective's history is sourced like every other fact.
  - Conditions use a small fixed vocabulary that the engine evaluates, for example:
    - `province_owner`, `monument_standing`, `chapter_choice`, `law_passed`, `office_held_by_plebeian`;
    - `action_taken`, `place_visited`, `turn_ended`;
    - `glory_at_least`, `liberty_at_least`, `no_civil_war`, `year_reached`.
- **The par.** Glory's par is what default history earns. A tool runs the campaign with the
  player doing nothing (the Fasti decide) and writes the par per year into the data. A test
  checks that the data matches what the tool computes. Default history should **lose** to
  Liberty 0 at or near 27 BC; that is the hook, and the tuning target.

### As built (G1-engine, 2026-11-30)

The engine follows the contract above, with these additions and precisions (all additive
unless marked):

- **`act`** also carries `question` (the act's one-line question).
- **`glory.why` / `liberty.why`** list the changes since the current year began (the last
  turn's, plus any made by actions since). **`popups`** are the changes made by the last
  action or the last turn only; each popup also has a `seq` (counts up through the whole
  campaign), so the client can show each one once.
- **Objectives** also carry `note` (the history, short) and `sources`. `deadline` is `null`
  when the objective runs to the act's end. `progress` is `null` or
  `{"value": 2, "target": 4}` (allies, Glory or Liberty targets, counted actions).
- **`where.kind`** is `place` (`monument_id`), `province` (`province_id`), `end_year` (the
  Go there button ends the year) or `panel` (`panel`: `ideas`, Go there opens the ideas
  panel).
- **Extra keys**: `finished` (the game is over and its result acknowledged), `civil_wars` (how
  many so far) and `acts_done` (`[{act, won, glory, par, liberty}]`).
- **`outcome.summary`**: `year, glory, par, liberty, main_done, main_total, bonus_done,
  bonus_total, objectives_done, objectives, civil_wars, coasts_held, coasts_needed, next`
  (`"Act 2: ..."` or `null`), `acts` (each finished act with its title) and `history` (what
  history did, a sentence) with `history_glory` (the par at 27 BC).
- **The `visit` action**: `{"kind": "visit", "monument_id": "curia_hostilia"}` through `act`.
  It costs nothing and changes nothing but the record, so "go to the Curia" replays exactly;
  an unknown place is refused. The client sends it when the player arrives at a place an
  open objective names.
- **Conditions** (the fixed vocabulary in `content/schema/acts.py`): `province_owner`,
  `monument_standing`, `chapter_choice` (by the player, by default), `law_passed`,
  `office_held_by_plebeian`, `action_taken` (an action kind, optionally one field matched),
  `place_visited`, `turn_ended`, `glory_at_least`, `liberty_at_least`, `no_civil_war`,
  `year_reached`, `allied_with`, `allies_at_least`, `any_of`. An objective can be judged
  `any_time` or only `at_deadline` (a city to be *held* to a year).
- **Act I** has four tutorial objectives: go to the Curia, put a matter to the Senate, end
  the year (`a1_tutorial_end_year`, `where: end_year`), whisper your first idea
  (`a1_tutorial_idea`, `where: panel ideas`; done by the recorded idea action, `ruling` or
  `propose`).
- **Server.**
  - `new_game {"campaign": true, "act": "act1"}` (`chronicle` is implied; `seed` and
    `difficulty` as usual). An act that is not unlocked is refused.
  - `ack_outcome {}` returns the next act's view (after an act), or the same game's view
    with `campaign.finished` true (after the last act or a lost game). `end_turn` is refused
    while an outcome waits, and after the campaign is over.
  - `campaign_unlocked {}` returns `{"unlocked": ["act1", ...], "acts": [{id, n, title,
    question, from, to, scenario, unlocked}]}`; `{"unlock": "act3"}` and `{"reset": true}`
    write. The file is `campaign.json` in the settings folder (`$ANACHRONISM_DATA`, by
    default the folder that holds the saves folder: the app's user folder, under `%APPDATA%`
    on Windows). Finishing an act (won or lost) unlocks the next.
- **One campaign, in checkpoints.** Each act is played in its own scenario (rome_509, rome_390,
  rome_340, rome_264, rome_133, rome_49). When an act ends, the next act's scenario starts and
  Glory, Liberty, the record of missions, the civil wars and the ideas the player brought into
  use carry over. An act started directly begins from default history's Glory and Liberty
  (`act_starts` in the data, written by the par tool).
- **The real fixture**: `client/data/fixtures/campaign_509.json` (same layout as the hand
  fixture: `campaign`, `later`, `demo`), written by
  `uv run python -m anachronism.tools.campaign_fixture`.

## Client contract (what the client agent can rely on)

- `view.campaign` as above, on every view the client gets (map and Urbs alike).
- The place ids in `where.monument_id` are the monument ids Urbs already knows.
  `where.province_id` is a map province id.
- **Fixture** for building before the engine is done:
  `client/data/fixtures/campaign_509.json`, which the client agent writes from this brief.

## Who does what (three agents, separate files)

- **G1-engine.**
  - `engine/goals.py` (Glory, Liberty, acts, objectives, outcomes).
  - `content/packs/europe/acts_rome.yaml` and its schema.
  - `tools/campaign_view.py`, plus the server's `new_game`, `ack_outcome` and
    `campaign_unlocked`.
  - The par tool, the tests and the tuning.
  - One campaign from 509 BC: see the brief sent to the agent for the continuity question.
- **G1-play** (client: purpose and flow).
  - A new `mission_hud.gd`: the tracker, the popups, the act intro, the act result and
    end-game cards, on the map and in the city.
  - The title and picker become: Continue / New campaign / Acts (locked or unlocked) / Free
    play.
  - The map's top bar labelled and simplified: Glory, Liberty, year and act first; the rest
    behind a tooltip or panel.
  - End-year warnings, and the tutorial objectives' hooks.
  - Files: `main.gd` (except the marked map-city transition functions), `menus.gd`, `hud.gd`,
    the new `mission_hud.gd`.
- **G1-city** (client: Rome that makes sense).
  - Place markers with role icons, fly-to, the compass and mini-map, and camera limits.
  - The horizon ring and no void.
  - The map's Rome marker and the continuous map-city descent (`main.gd`: `_enter_urbs`,
    `_leave_urbs`, `_on_zoomed_past_nearest` and the Rome settlement on the map).
  - `urbs.focus(where)`, which flies to a place, for the mission tracker's Go there.
  - Files: `client/scripts/urbs/*`, `settlements.gd`, `landmarks.gd`, and those `main.gd`
    functions only.

Each agent keeps its edits inside marked blocks in a shared file (`# --- G1 play (begin)` /
`# --- G1 play (end)`), commits small and often, and does not edit DECISIONS.md or PLAN.md.
The integrator (the main session) merges, runs the checks and the screenshots, and reports
to the owner.
