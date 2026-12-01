"""The game's purpose (G1, D-307): save the Republic. Glory, Liberty, acts and missions.

**Glory** is the score. It moves only for things that already happen in the game and can be
named: battles won and lost, provinces and allies gained or lost, colonies founded, triumphs,
temples dedicated, games given, chapters answered, missions done; famine and pillage cost it.

**Liberty** (0-100) is the Republic's health. It reads the dangers the Republic's own modules
already keep: dictators (again, or beyond the old law), the same man consul again and again,
the triumvirs, legions that would follow their general against Rome (``legions``), the plebs'
secessions and slave revolts (``roman_economy``), strife (unrest), years without magistrates,
the allies' war; and the safeguards: laws (``republic.laws``), citizenship for the allies, and
years of concord. Chapters answered one way or another move it too, as the campaign's data
says (``chapter_effects``): the tribunes, the Twelve Tables, the Gracchi, Sulla, the Rubicon.

Liberty 0, or Rome itself taken and held, loses the game. Reaching the last act's end with
Liberty above 0 wins it, graded against the *par* (default history's Glory).

Everything is read from the recorded state after each action and each turn, with cursors
(``events_seen``, ``chapters_seen`` ...) so that each deed counts once and a replay counts
the same (D-021). Every number is an int and comes from the campaign's data (``campaigns``).
"""

from __future__ import annotations

from collections.abc import Callable

from anachronism.content.schema import (
    Campaign,
    Condition,
    Objective,
    RelationStatus,
    Stage,
)
from anachronism.content.schema.acts import Act, Difficulty
from anachronism.engine.actions import Action, ChooseChapter, GiveGames, RaiseArmy, Visit
from anachronism.engine.armies import apply_orders, under_arms
from anachronism.engine.campaign import PASSED_OVER
from anachronism.engine.fixed import apply_bp, clamp
from anachronism.engine.goals_state import (
    ActRecord,
    CampaignState,
    Change,
    Grade,
    ObjectiveState,
    Outcome,
    OutcomeKind,
)
from anachronism.engine.legions import would_march_on_rome
from anachronism.engine.republic_state import Magistrate, Person
from anachronism.engine.rivals import at_war, status
from anachronism.engine.state import GameState, TechState

LIBERTY_MAX = 100
ALLIED = (RelationStatus.ALLIED, RelationStatus.TRIBUTARY)
ROMAN = ("I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X")


# ---------------------------------------------------------------- starting an act


def begin(state: GameState, campaign: Campaign, act: Act, carry: CampaignState | None) -> None:
    """Make ``state`` (a new game of the act's scenario) an act of the campaign.

    ``carry`` is the previous act's campaign state (Glory, Liberty, the record, the ideas);
    without it the campaign's starting Glory and Liberty are used (``game.new_campaign`` then
    sets a later act's to default history's).
    """
    state.world = state.world.model_copy(update={"campaign": campaign})
    me = state.player_civ
    camp = CampaignState(
        campaign=campaign.id,
        act=act.id,
        glory=campaign.start_glory if carry is None else carry.glory,
        liberty=campaign.start_liberty if carry is None else carry.liberty,
        objectives=[ObjectiveState(id=o.id) for o in act.objectives],
    )
    if carry is not None:
        camp.seq = carry.seq
        camp.glory_by_year = dict(carry.glory_by_year)
        camp.civil_wars = list(carry.civil_wars)
        camp.acts = [r.model_copy() for r in carry.acts]
        camp.carried_ideas = list(carry.carried_ideas)
    _carry_ideas(state, camp.carried_ideas)
    camp.start_ideas = adopted(state)
    camp.events_seen = len(state.events)
    camp.chapters_seen = sorted(state.chapters_done)
    rep = state.republic
    if rep is not None:
        camp.laws_seen = sorted(rep.laws)
        camp.record_seen = len(rep.record)
        camp.colonies = sorted(rep.italy.colonies)
        camp.social_war_seen = rep.italy.social_war_year is not None
        camp.citizenship_seen = rep.italy.citizenship_year is not None
    society = state.rome_society
    if society is not None:
        camp.secessions_seen = len(society.land.secessions)
        camp.revolts_seen = len(society.land.revolts)
    camp.held = state.owned_provinces(me)
    camp.allies = allies_of(state)
    state.campaign = camp
    _evaluate(state)


def _carry_ideas(state: GameState, ideas: list[str]) -> None:
    """Ideas the player brought into use in earlier acts are in use in this one too."""
    civ = state.civs[state.player_civ]
    baseline = state.world.rules.spread.baseline_adopted_bp
    for node_id in ideas:
        if node_id not in state.tech_nodes:
            continue
        known = civ.tech.get(node_id)
        if known is None or not known.stage.is_adopted:
            civ.tech[node_id] = TechState(stage=Stage.ADOPTED, spread_bp=baseline)
    civ.tech = dict(sorted(civ.tech.items()))


def adopted(state: GameState) -> list[str]:
    """The player's ideas in use (sorted)."""
    civ = state.civs[state.player_civ]
    return sorted(n for n, t in civ.tech.items() if t.stage.is_adopted)


def carry_over(old: GameState, start_ideas: list[str]) -> CampaignState:
    """What passes from a finished act to the next: the scores, the record, the ideas.

    ``start_ideas`` are the ideas in use when the finished act began; those the player added
    during it join the ideas carried from before.
    """
    camp = old.campaign
    assert camp is not None
    carry = camp.model_copy(deep=True)
    new_ideas = set(adopted(old)) - set(start_ideas)
    carry.carried_ideas = sorted(set(camp.carried_ideas) | new_ideas)
    return carry


# ---------------------------------------------------------------- the visit action


def visit(state: GameState, monument_id: str) -> tuple[bool, str]:
    """The player goes to a place of Rome (G1): no cost, no effect but the record."""
    monument = state.world.monuments.get(monument_id)
    if monument is None:
        return False, f"there is no place {monument_id!r} in Rome"
    return True, f"You go to the {monument.english or monument.latin or monument_id}."


# ---------------------------------------------------------------- hooks


def active(state: GameState) -> bool:
    """True in a campaign game whose act is still being played."""
    camp = state.campaign
    return (
        camp is not None
        and state.world.campaign is not None
        and camp.outcome is None
        and not camp.finished
    )


def after_action(state: GameState, action: Action, ok: bool) -> None:
    """Record a player's action for the missions; count what it changed. Changes ``state``."""
    if not active(state) or action.civ != state.player_civ:
        return
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    camp.fresh = []
    if ok:
        for key in _action_keys(action):
            camp.actions[key] = camp.actions.get(key, 0) + 1
        camp.actions = dict(sorted(camp.actions.items()))
        if isinstance(action, Visit) and action.monument_id not in camp.visited:
            camp.visited = sorted([*camp.visited, action.monument_id])
        if isinstance(action, ChooseChapter) and campaign.glory.chapter_answered:
            chapter = state.world.chapters.get(action.chapter)
            title = chapter.title if chapter else action.chapter
            _change(state, f"You answered: {title}", glory=campaign.glory.chapter_answered)
        if isinstance(action, GiveGames) and campaign.glory.games_given:
            venue = state.world.monuments.get(action.venue)
            where = venue.english if venue is not None and venue.english else action.venue
            _change(state, f"Games given at the {where}", glory=campaign.glory.games_given)
    _sync(state)
    _evaluate(state)
    _check_lost(state)


def _action_keys(action: Action) -> list[str]:
    """``kind`` and ``kind|field=value`` for each of the action's plain fields."""
    data = action.model_dump(mode="json")
    keys: list[str] = [action.kind]
    for name in sorted(data):
        value = data[name]
        if name in ("kind", "civ") or not isinstance(value, str | int) or isinstance(value, bool):
            continue
        keys.append(f"{action.kind}|{name}={value}")
    return keys


def before_turn(state: GameState) -> None:
    """The consuls defend the city, when the player has not (the campaign's ``consuls_levy``).

    Rome at war and short of men: the consuls hold a levy (the *dilectus*, Polybius 6.19-21).
    Rome itself in an enemy's hands or under an enemy army: every idle Roman army marches to
    save it. The player's own orders always stand; only idle armies are sent.
    """
    campaign = state.world.campaign
    if not active(state) or campaign is None:
        return
    levy = difficulty(state).consuls_levy
    if not (campaign.consuls_levy if levy is None else levy):
        return
    me = state.player_civ
    if not at_war(state, me):
        return
    civ = state.civs[me]
    rules = state.world.rules.armies
    want = apply_bp(apply_bp(state.population(me), rules.war_army_bp), civ.martial_bp)
    owned = state.owned_provinces(me)
    seat = civ.capital if civ.capital in owned else (owned[0] if owned else None)
    if seat is not None and under_arms(state, me) < want:
        apply_orders(state, RaiseArmy(civ=me, province=seat, size="medium"))
    rome = state.provinces.get(campaign.rome_province)
    if rome is None:
        return
    enemies = set(at_war(state, me))
    threatened = rome.owner != me or any(
        a.province == campaign.rome_province and a.owner in enemies for a in state.armies.values()
    )
    if not threatened:
        return
    if rome.owner == me:  # the enemy at the gates: the whole city is called to arms
        apply_orders(state, RaiseArmy(civ=me, province=campaign.rome_province, size="large"))
    for army_id in sorted(state.armies):
        army = state.armies[army_id]
        if army.owner == me and army.target is None and army.province != campaign.rome_province:
            if army.stance == "hold" or army.contract:
                continue
            army.target = campaign.rome_province
            army.engage = "fight"


def after_turn(state: GameState, old_year: int) -> None:
    """Count the turn's deeds into Glory and Liberty, judge the missions, end the act."""
    if not active(state):
        return
    camp = state.campaign
    assert camp is not None
    camp.last = []
    camp.fresh = []
    camp.turns_ended += 1
    _sync(state, turn=True)
    _yearly_liberty(state, old_year)
    _rome_held(state)
    _evaluate(state)
    if not _check_lost(state) and state.year > current_act(state).to_year:
        _end_act(state)
    camp.glory_by_year[state.year - 1] = camp.glory
    camp.glory_by_year = dict(sorted(camp.glory_by_year.items()))


# ---------------------------------------------------------------- changes


def _change(state: GameState, text: str, *, glory: int = 0, liberty: int = 0) -> None:
    """Move Glory and Liberty for a reason the player can read."""
    camp = state.campaign
    assert camp is not None
    liberty = _scaled(state, liberty)
    if not glory and not liberty:
        return
    before = camp.liberty
    camp.glory += glory
    camp.liberty = clamp(camp.liberty + liberty, 0, LIBERTY_MAX)
    camp.seq += 1
    change = Change(
        seq=camp.seq,
        turn=state.turn,
        year=state.year,
        text=text,
        glory=glory,
        liberty=camp.liberty - before,
    )
    camp.last.append(change)
    camp.fresh.append(change)


def difficulty(state: GameState) -> Difficulty:
    """What the game's difficulty level changes in the campaign (``normal``: nothing)."""
    campaign = state.world.campaign
    found = campaign.difficulty.get(state.world.difficulty) if campaign is not None else None
    return found if found is not None else Difficulty()


def _scaled(state: GameState, liberty: int) -> int:
    """A change of Liberty as the difficulty has it: blows harder or softer, gains likewise."""
    if not liberty:
        return 0
    level = difficulty(state)
    pct = level.liberty_losses_pct if liberty < 0 else level.liberty_gains_pct
    size = max(1, (abs(liberty) * pct + 50) // 100)
    return size if liberty > 0 else -size


def _sync(state: GameState, *, turn: bool = False) -> None:
    """Count every deed since the last look: events, provinces, allies, chapters, laws.

    ``turn``: a turn has just been resolved, so the city's triumphs and dedications count.
    """
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    me = state.player_civ
    rules = campaign.glory
    fresh = state.events[camp.events_seen :]
    camp.events_seen = len(state.events)
    won = sum(1 for e in fresh if e.civ == me and e.kind == "battle_won")
    lost = sum(1 for e in fresh if e.civ == me and e.kind == "battle_lost")
    sea_won = sum(1 for e in fresh if e.civ == me and e.kind == "sea_battle_won")
    sea_lost = sum(1 for e in fresh if e.civ == me and e.kind == "sea_battle_lost")
    battle = (
        won * rules.battle_won
        + lost * rules.battle_lost
        + sea_won * rules.sea_battle_won
        + sea_lost * rules.sea_battle_lost
    )
    if rules.battle_cap:
        battle = clamp(battle, -rules.battle_cap, rules.battle_cap)
    if battle:
        parts = [
            f"{n} {what}"
            for n, what in (
                (won, "won"),
                (lost, "lost"),
                (sea_won, "won at sea"),
                (sea_lost, "lost at sea"),
            )
            if n
        ]
        _change(state, f"Battles: {', '.join(parts)}", glory=battle)
    if any(e.civ == me and e.kind == "famine" for e in fresh):
        _change(state, "Famine in Rome", glory=rules.famine)
    if any(e.civ == me and e.kind == "pillaged" for e in fresh):
        _change(state, "Roman lands pillaged", glory=rules.pillaged)
    if campaign.liberty.anarchy and any(e.kind == "anarchy" for e in fresh):
        _change(state, "A year without consuls", liberty=campaign.liberty.anarchy)
    _provinces(state)
    _allies_changed(state)
    _colonies(state)
    if turn:
        _city(state)
    _chapters(state)
    _laws(state)
    _wars(state)


def _provinces(state: GameState) -> None:
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    held = state.owned_provinces(state.player_civ)
    gained = sorted(set(held) - set(camp.held))
    lost = sorted(set(camp.held) - set(held))
    camp.held = held
    for pid in gained:
        _change(state, f"Rome takes {_province(state, pid)}", glory=campaign.glory.province_gained)
    for pid in lost:
        if pid == campaign.rome_province:
            _change(state, "Rome itself is taken", glory=campaign.glory.rome_taken)
        else:
            _change(state, f"{_province(state, pid)} is lost", glory=campaign.glory.province_lost)


def _province(state: GameState, pid: str) -> str:
    geography = state.world.geography.get(pid)
    return geography.name if geography is not None else pid


def allies_of(state: GameState) -> list[str]:
    """Rome's allies and tributaries (sorted)."""
    me = state.player_civ
    return sorted(c for c in state.civs if c != me and status(state, me, c) in ALLIED)


def _allies_changed(state: GameState) -> None:
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    now = allies_of(state)
    for civ_id in sorted(set(now) - set(camp.allies)):
        name = state.civs[civ_id].name
        _change(state, f"{name} become Rome's allies", glory=campaign.glory.ally_gained)
    for civ_id in sorted(set(camp.allies) - set(now)):
        name = state.civs[civ_id].name
        _change(state, f"{name} break with Rome", glory=campaign.glory.ally_lost)
    camp.allies = now


def _colonies(state: GameState) -> None:
    camp = state.campaign
    campaign = state.world.campaign
    rep = state.republic
    assert camp is not None
    assert campaign is not None
    if rep is None:
        return
    now = sorted(rep.italy.colonies)
    for cid in sorted(set(now) - set(camp.colonies)):
        name = rep.italy.colonies[cid].name
        _change(state, f"A colony is founded at {name}", glory=campaign.glory.colony_founded)
    camp.colonies = now
    rules = campaign.liberty
    if rep.italy.social_war_year is not None and not camp.social_war_seen:
        camp.social_war_seen = True
        _change(state, "The Italian allies rise against Rome", liberty=rules.social_war)
    if rep.italy.citizenship_year is not None and not camp.citizenship_seen:
        camp.citizenship_seen = True
        _change(state, "The Italian allies become citizens", liberty=rules.citizenship)


def _city(state: GameState) -> None:
    """Triumphs and dedications of the turn just played (the city keeps one turn's events)."""
    camp = state.campaign
    campaign = state.world.campaign
    city = state.city
    assert camp is not None
    assert campaign is not None
    if city is None:
        return
    rules = campaign.glory
    for event in city.events:
        if event.turn != state.turn:
            continue
        if event.kind == "triumph" and rules.triumph:
            man = state.republic.people.get(event.person) if state.republic else None
            who = man.name if man is not None else "a Roman general"
            _change(state, f"Triumph of {who}", glory=rules.triumph)
        elif event.kind == "sacrifice" and event.ref == "dedication" and rules.dedication:
            monument = state.world.monuments.get(event.monument)
            if monument is not None and monument.type in rules.dedication_types:
                _change(state, f"{monument.english} dedicated", glory=rules.dedication)


def _chapters(state: GameState) -> None:
    """Chapters settled since the last look: their Glory, Liberty and civil wars (data)."""
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    effects = {(e.chapter, e.choice): e for e in campaign.chapter_effects}
    for chapter_id in sorted(set(state.chapters_done) - set(camp.chapters_seen)):
        choice = state.chapters_done[chapter_id]
        effect = effects.get((chapter_id, choice))
        if choice == PASSED_OVER or effect is None:
            continue
        _change(state, effect.text, glory=effect.glory, liberty=effect.liberty)
        if effect.civil_war:
            camp.civil_wars.append(effect.text)
    camp.chapters_seen = sorted(state.chapters_done)


def _laws(state: GameState) -> None:
    camp = state.campaign
    campaign = state.world.campaign
    rep = state.republic
    assert camp is not None
    assert campaign is not None
    if rep is None:
        return
    effects = {e.law: e for e in campaign.law_effects}
    for law in sorted(set(rep.laws) - set(camp.laws_seen)):
        effect = effects.get(law)
        if effect is not None:
            _change(state, effect.text, glory=effect.glory, liberty=effect.liberty)
    camp.laws_seen = sorted(rep.laws)


def _wars(state: GameState) -> None:
    """A war with a party's state (Caesar's) is a civil war, once per party."""
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    me = state.player_civ
    for civ_id in campaign.civil_war_civs:
        key = f"War with {state.civs[civ_id].name}" if civ_id in state.civs else civ_id
        at_war_with = civ_id in state.civs and status(state, me, civ_id) is RelationStatus.WAR
        if at_war_with and key not in camp.civil_wars:
            camp.civil_wars.append(key)


def _yearly_liberty(state: GameState, old_year: int) -> None:
    """The Republic's dangers and its concord, for each year the turn covered."""
    camp = state.campaign
    campaign = state.world.campaign
    rep = state.republic
    assert camp is not None
    assert campaign is not None
    rules = campaign.liberty
    lines: dict[str, int] = {}

    def add(text: str, delta: int) -> None:
        if delta:
            lines[text] = lines.get(text, 0) + delta

    for year in range(old_year + 1, state.year + 1):
        if rep is not None:
            for m in _seated(state, year):
                person = rep.people.get(m.person)
                if m.office == "dictator":
                    _dictator(state, m.name, m.term_months, year, person, add)
                elif m.office == "consul" and person is not None:
                    times = sum(
                        1 for h in person.offices if h.office == "consul" and h.year <= year
                    )
                    before = [
                        h.year for h in person.offices if h.office == "consul" and h.year < year
                    ]
                    if times >= rules.consul_many_from:
                        add(f"{m.name} consul for the {_nth(times)} time", rules.consul_many)
                    elif (
                        before
                        and year - max(before) <= rules.consul_again_years
                        and (
                            rules.consul_again_from_year is None
                            or year >= rules.consul_again_from_year
                        )
                    ):
                        add(f"{m.name} consul again", rules.consul_again)
            if any(m.office == "triumvir" for m in _in_office(state, year)):
                add("The triumvirs rule by decree", rules.triumvirs)
        if state.civs[state.player_civ].stats.unrest_bp >= rules.strife_unrest_bp:
            add("Strife between the orders", rules.strife)
    for general in would_march_on_rome(state):
        if general not in camp.loyal_generals:
            add(f"The legions of {general} would follow him against Rome", rules.loyal_army)
            camp.loyal_generals = sorted([*camp.loyal_generals, general])
    society = state.rome_society
    if society is not None:
        for _ in society.land.secessions[camp.secessions_seen :]:
            add("The plebs secede from the city", rules.secession)
        for _ in society.land.revolts[camp.revolts_seen :]:
            add("The slaves rise", rules.slave_revolt)
        camp.secessions_seen = len(society.land.secessions)
        camp.revolts_seen = len(society.land.revolts)
    for text in sorted(lines, key=lambda t: (lines[t], t)):
        _change(state, text, liberty=lines[text])
    unrest = state.civs[state.player_civ].stats.unrest_bp
    calm = not any(c.liberty < 0 for c in camp.last)  # no blow to Liberty all year
    if not rules.concord or not calm or unrest >= rules.concord_unrest_bp:
        camp.calm_years = 0
        return
    camp.calm_years += state.year - old_year
    gains = camp.calm_years // rules.concord_years
    if gains:
        camp.calm_years -= gains * rules.concord_years
        _change(
            state, "Concord: years of calm, power passing in peace", liberty=rules.concord * gains
        )


def _seated(state: GameState, year: int) -> list[Magistrate]:
    """Magistrates who took office in ``year`` (still in office, or already in the record)."""
    rep = state.republic
    assert rep is not None
    found: dict[tuple[str, str, bool], Magistrate] = {}
    for m in [*rep.record, *rep.magistrates]:
        if m.year == year:
            found.setdefault((m.office, m.person, m.suffect), m)
    return [found[k] for k in sorted(found)]


def _in_office(state: GameState, year: int) -> list[Magistrate]:
    rep = state.republic
    assert rep is not None
    return [m for m in [*rep.record, *rep.magistrates] if m.year <= year <= m.ends_year]


def _dictator(
    state: GameState,
    name: str,
    months: int,
    year: int,
    person: Person | None,
    add: Callable[[str, int], None],
) -> None:
    """A dictator named in ``year``: lawful, again, or beyond the old law."""
    campaign = state.world.campaign
    assert campaign is not None
    rules = campaign.liberty
    mag = state.world.magistracies.get("dictator")
    era = mag.era_at(year) if mag is not None else None
    before = [
        h.year
        for h in (person.offices if person is not None else [])
        if h.office == "dictator" and h.year < year
    ]
    if months > rules.lawful_dictator_months or era is None:
        if before and year - max(before) <= rules.dictator_again_years:
            add(f"{name} still dictator", rules.dictator_continues)
        else:
            add(f"{name} dictator without the old limit", rules.dictator_unlimited)
        return
    if before and year - max(before) <= rules.dictator_again_years:
        add(f"{name} named dictator again", rules.dictator + rules.dictator_again)
    else:
        add(f"{name} named dictator", rules.dictator)


def _nth(n: int) -> str:
    if 10 <= n % 100 <= 20:
        return f"{n}th"
    return f"{n}{ {1: 'st', 2: 'nd', 3: 'rd'}.get(n % 10, 'th') }"


def _rome_held(state: GameState) -> None:
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    rome = state.provinces.get(campaign.rome_province)
    if rome is not None and rome.owner not in (None, state.player_civ):
        camp.rome_lost_turns += 1
    else:
        camp.rome_lost_turns = 0


# ---------------------------------------------------------------- objectives


def current_act(state: GameState) -> Act:
    """The act being played."""
    campaign = state.world.campaign
    camp = state.campaign
    assert camp is not None
    assert campaign is not None
    act = campaign.act(camp.act)
    assert act is not None
    return act


def objective_defs(state: GameState) -> dict[str, Objective]:
    """The act's objectives by id."""
    return {o.id: o for o in current_act(state).objectives}


def holds(state: GameState, condition: Condition) -> bool:
    """True if ``condition`` holds now (the fixed vocabulary of ``Condition``)."""
    camp = state.campaign
    assert camp is not None
    me = state.player_civ
    kind = condition.kind
    if kind == "province_owner":
        province = state.provinces.get(condition.province or "")
        return province is not None and province.owner == (condition.owner or me)
    if kind == "monument_standing":
        city = state.city
        standing = city.standing.get(condition.monument or "") if city else None
        return standing is not None and standing.state == "standing"
    if kind == "chapter_choice":
        chosen = state.chapters_done.get(condition.chapter or "")
        if chosen is None or chosen == PASSED_OVER:
            return False
        if condition.choices and chosen not in condition.choices:
            return False
        return (
            not condition.by_player
            or camp.actions.get(f"chapter|chapter={condition.chapter}", 0) > 0
        )
    if kind == "law_passed":
        return state.republic is not None and (condition.law or "") in state.republic.laws
    if kind == "office_held_by_plebeian":
        return (condition.office or "") in camp.plebeian_offices
    if kind == "action_taken":
        return actions_done(camp, condition) >= condition.count
    if kind == "place_visited":
        return (condition.monument or "") in camp.visited
    if kind == "turn_ended":
        return camp.turns_ended >= condition.count
    if kind == "glory_at_least":
        return camp.glory >= (condition.value or 0)
    if kind == "liberty_at_least":
        return camp.liberty >= (condition.value or 0)
    if kind == "no_civil_war":
        return not camp.civil_wars
    if kind == "year_reached":
        return state.year >= (condition.year or 0)
    if kind == "allied_with":
        return status(state, me, condition.civ or "") in ALLIED
    if kind == "allies_at_least":
        return len(allies_of(state)) >= condition.count
    if kind == "any_of":
        return any(holds(state, c) for c in condition.any)
    raise AssertionError(f"unknown condition {kind!r}")


def actions_done(camp: CampaignState, condition: Condition) -> int:
    """How many successful actions match (one field at most; ``*`` ends a prefix)."""
    kind = condition.action or ""
    if not condition.match:
        return camp.actions.get(kind, 0)
    ((name, value),) = condition.match.items()
    if value.endswith("*"):
        prefix = f"{kind}|{name}={value[:-1]}"
        return sum(n for key, n in camp.actions.items() if key.startswith(prefix))
    return camp.actions.get(f"{kind}|{name}={value}", 0)


def _plebeian_offices(state: GameState) -> None:
    """Offices plebeians have held since the act began."""
    camp = state.campaign
    rep = state.republic
    assert camp is not None
    if rep is None:
        return
    since = current_act(state).from_year
    found = set(camp.plebeian_offices)
    for m in [*rep.record, *rep.magistrates]:
        if m.year < since or m.office in found:
            continue
        person = rep.people.get(m.person)
        if person is not None and person.order.value == "plebeian":
            found.add(m.office)
    camp.plebeian_offices = sorted(found)


def _evaluate(state: GameState) -> None:
    """Mark objectives done (and pay their rewards) or failed."""
    camp = state.campaign
    assert camp is not None
    _plebeian_offices(state)
    defs = objective_defs(state)
    act = current_act(state)
    played = state.year - 1  # the last year fully played
    for item in camp.objectives:
        if item.state != "open":
            continue
        objective = defs[item.id]
        if objective.from_year is not None and state.year < objective.from_year:
            continue
        deadline = objective.deadline if objective.deadline is not None else act.to_year
        if objective.check == "at_deadline":
            if played < deadline:
                continue
            item.state = "done" if holds(state, objective.condition) else "failed"
        elif holds(state, objective.condition):
            item.state = "done"
        elif played >= deadline:
            item.state = "failed"
        else:
            continue
        item.year = state.year
        if item.state == "done":
            reward = objective.reward
            _change(
                state,
                f"Mission done: {objective.text}",
                glory=reward.glory,
                liberty=reward.liberty,
            )


def current_objective(state: GameState) -> str | None:
    """The objective to show first: tutorials, then main, then bonus, soonest deadline first."""
    camp = state.campaign
    if camp is None:
        return None
    defs = objective_defs(state)
    act = current_act(state)
    order = {"tutorial": 0, "main": 1, "bonus": 2}
    open_ones = [
        (
            order[defs[o.id].kind],
            defs[o.id].deadline if defs[o.id].deadline is not None else act.to_year,
            i,
            o.id,
        )
        for i, o in enumerate(camp.objectives)
        if o.state == "open"
    ]
    if not open_ones:
        return None
    if any(k == 0 for k, *_ in open_ones):
        return min(item for item in open_ones if item[0] == 0)[3]
    return min(open_ones, key=lambda item: (item[1], item[0], item[2]))[3]


# ---------------------------------------------------------------- the end of an act or game


def _check_lost(state: GameState) -> bool:
    """Liberty 0, or Rome taken and held: the game is lost. Returns True if it is."""
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    if camp.outcome is not None:
        return True
    words = campaign.endings
    if camp.liberty <= 0:
        _finish(state, "lost", words.lost_liberty_title, words.lost_liberty_text)
        return True
    if camp.rome_lost_turns >= campaign.rome_held_turns:
        _finish(state, "lost", words.lost_rome_title, words.lost_rome_text)
        return True
    return False


def _end_act(state: GameState) -> None:
    """The act's last year has been played: judge it and say what comes next."""
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    act = current_act(state)
    defs = objective_defs(state)
    for item in camp.objectives:
        if item.state == "open":
            item.state = "failed"
            item.year = state.year
    won = all(o.state == "done" for o in camp.objectives if defs[o.id].kind == "main")
    swing = campaign.act_won if won else (difficulty(state).act_lost or campaign.act_lost)
    _change(
        state,
        f"Act {_numeral(act.n)} {'won' if won else 'lost'}",
        glory=swing.glory,
        liberty=swing.liberty,
    )
    after = campaign.next_act(act.id)
    if after is None and camp.civil_wars:  # the end of the age: who comes out on top
        wars = len(camp.civil_wars)
        _change(
            state,
            f"{campaign.reckoning.text} ({wars} civil war{'s' if wars != 1 else ''})",
            liberty=campaign.reckoning.per_civil_war * wars,
        )
    camp.acts.append(
        ActRecord(
            act=act.id,
            won=won,
            year=act.to_year,
            glory=camp.glory,
            par=campaign.par_at(act.to_year),
            liberty=camp.liberty,
            done=[o.id for o in camp.objectives if o.state == "done"],
            failed=[o.id for o in camp.objectives if o.state == "failed"],
        )
    )
    if _check_lost(state):
        return
    words = campaign.endings
    if after is None:
        _finish(state, "won", words.won_title, words.won_text)
        return
    title = (words.act_won_title if won else words.act_lost_title).format(
        n=_numeral(act.n), act=act.title
    )
    text = (words.act_won_text if won else words.act_lost_text).format(
        n=_numeral(act.n), act=act.title
    )
    camp.outcome = _outcome(state, "act_won" if won else "act_lost", title, text, after.id)


def _finish(state: GameState, kind: OutcomeKind, title: str, text: str) -> None:
    camp = state.campaign
    assert camp is not None
    act = current_act(state)
    camp.outcome = _outcome(state, kind, title.format(n=_numeral(act.n), act=act.title), text, None)
    if kind == "won":
        camp.outcome.grade = grade(state)


def grade(state: GameState) -> Grade | None:
    """Bronze: Glory at par. Silver: and no civil war. Gold: and the Mediterranean's coasts."""
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    if camp.glory < campaign.par_at(current_act(state).to_year):
        return None
    if camp.civil_wars:
        return "bronze"
    held = set(state.owned_provinces(state.player_civ))
    if all(p in held for p in campaign.gold_provinces):
        return "gold"
    return "silver"


def _outcome(
    state: GameState, kind: OutcomeKind, title: str, text: str, next_act: str | None
) -> Outcome:
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    defs = objective_defs(state)
    act = current_act(state)
    mains = [o for o in camp.objectives if defs[o.id].kind == "main"]
    bonus = [o for o in camp.objectives if defs[o.id].kind == "bonus"]
    held = set(state.owned_provinces(state.player_civ))
    return Outcome(
        kind=kind,
        title=title,
        text=text,
        next_act=next_act,
        year=state.year - 1,
        glory=camp.glory,
        par=campaign.par_at(min(state.year - 1, act.to_year)),
        liberty=camp.liberty,
        main_done=sum(o.state == "done" for o in mains),
        main_total=len(mains),
        bonus_done=sum(o.state == "done" for o in bonus),
        bonus_total=len(bonus),
        civil_wars=len(camp.civil_wars),
        gold_held=sum(p in held for p in campaign.gold_provinces),
        gold_total=len(campaign.gold_provinces),
    )


def _numeral(n: int) -> str:
    return ROMAN[n - 1] if 1 <= n <= len(ROMAN) else str(n)


def acknowledge(state: GameState) -> None:
    """The player has seen the result: a finished game is over.

    The next act, if any, is started by ``game.next_act``.
    """
    camp = state.campaign
    if camp is None or camp.outcome is None:
        return
    if camp.outcome.next_act is None:
        camp.finished = True
