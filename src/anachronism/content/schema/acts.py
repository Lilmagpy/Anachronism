"""The guided campaign (G1, D-307): save the Republic, in six acts.

A ``campaigns`` file holds one campaign: the rules by which **Glory** (the score) and
**Liberty** (the Republic's health, 0-100) move, the acts with their intros and mission
objectives, and the *par* (the Glory default history earns, year by year; written by
``uv run anachronism-par``). The engine (``engine/goals.py``) reads all of it; nothing about
an act, an objective or a number is written in code.

Objectives are judged by a small fixed vocabulary of conditions (``Condition.kind``), each
read from the recorded game state, so a replay judges them the same way (D-021).
"""

from __future__ import annotations

from typing import Annotated, Literal

from pydantic import Field, model_validator

from anachronism.content.schema.base import Frozen, Identifier

Sources = Annotated[tuple[str, ...], Field(min_length=1)]
Line = Annotated[str, Field(min_length=1, max_length=240)]
Text = Annotated[str, Field(min_length=1, max_length=900)]
Delta = Annotated[int, Field(ge=-100, le=100)]
GloryDelta = Annotated[int, Field(ge=-1000, le=1000)]

ConditionKind = Literal[
    "province_owner",
    "monument_standing",
    "chapter_choice",
    "law_passed",
    "office_held_by_plebeian",
    "action_taken",
    "place_visited",
    "turn_ended",
    "glory_at_least",
    "liberty_at_least",
    "no_civil_war",
    "year_reached",
    "allied_with",
    "allies_at_least",
    "any_of",
]

_NEEDS: dict[str, tuple[str, ...]] = {
    "province_owner": ("province",),
    "monument_standing": ("monument",),
    "chapter_choice": ("chapter",),
    "law_passed": ("law",),
    "office_held_by_plebeian": ("office",),
    "action_taken": ("action",),
    "place_visited": ("monument",),
    "turn_ended": (),
    "glory_at_least": ("value",),
    "liberty_at_least": ("value",),
    "no_civil_war": (),
    "year_reached": ("year",),
    "allied_with": ("civ",),
    "allies_at_least": ("count",),
    "any_of": ("any",),
}


class Condition(Frozen):
    """What makes an objective done. ``kind`` picks the test; the other fields are its terms.

    - ``province_owner``: ``province`` is held by ``owner`` (empty: the player).
    - ``monument_standing``: ``monument`` stands in Rome (built and not burnt).
    - ``chapter_choice``: ``chapter`` was answered with one of ``choices`` (empty: any);
      ``by_player`` (default) means the player answered it, not the court at the year's end.
    - ``law_passed``: the Senate has passed ``law`` (a ``republic_rules`` law id).
    - ``office_held_by_plebeian``: a plebeian has held ``office`` during the act.
    - ``action_taken``: the player's action of kind ``action`` succeeded ``count`` times
      this act, with every field in ``match`` equal (``proposal`` may end in ``*``).
    - ``place_visited``: the player went to ``monument`` (the ``visit`` action).
    - ``turn_ended``: the player has ended ``count`` years this act.
    - ``glory_at_least`` / ``liberty_at_least``: the score is at least ``value``.
    - ``no_civil_war``: no civil war has been fought in the campaign.
    - ``year_reached``: the year is ``year`` or later.
    - ``allied_with``: ``civ`` is Rome's ally (or tributary).
    - ``allies_at_least``: Rome has ``count`` allies and tributaries.
    - ``any_of``: one of the conditions in ``any`` holds.
    """

    kind: ConditionKind
    province: Identifier | None = None
    owner: Identifier | None = None
    monument: Identifier | None = None
    chapter: Identifier | None = None
    choices: tuple[int, ...] = ()
    by_player: bool = True
    law: Identifier | None = None
    office: Identifier | None = None
    action: Identifier | None = None
    match: dict[Identifier, str] = Field(default_factory=dict)
    count: Annotated[int, Field(ge=1, le=1000)] = 1
    value: int | None = None
    year: int | None = None
    civ: Identifier | None = None
    any: tuple[Condition, ...] = ()

    @model_validator(mode="after")
    def _terms(self) -> Condition:
        missing = [name for name in _NEEDS[self.kind] if getattr(self, name) in (None, "", ())]
        if missing:
            raise ValueError(f"a {self.kind} condition needs {', '.join(missing)}")
        if len(self.match) > 1:
            raise ValueError("match names one field at most")
        return self


class Reward(Frozen):
    """What finishing an objective earns."""

    glory: GloryDelta = 0
    liberty: Delta = 0


class Where(Frozen):
    """Where an objective is done, for the tracker's Go there.

    A building in Rome (``place``), a province on the map, the End year button
    (``end_year``) or a panel of the client (``panel``: ``ideas``).
    """

    kind: Literal["place", "province", "end_year", "panel"]
    monument_id: Identifier | None = None
    province_id: Identifier | None = None
    panel: Identifier | None = None

    @model_validator(mode="after")
    def _one(self) -> Where:
        if self.kind == "place" and not self.monument_id:
            raise ValueError("a place needs monument_id")
        if self.kind == "province" and not self.province_id:
            raise ValueError("a province needs province_id")
        if self.kind == "panel" and not self.panel:
            raise ValueError("a panel needs its name")
        return self


class Objective(Frozen):
    """One mission of an act."""

    id: Identifier
    kind: Literal["tutorial", "main", "bonus"]
    text: Line
    """What to achieve, in a few words ("Hold Rome against Lars Porsenna")."""
    how: Line
    """One line telling the player exactly what to do, in the game's own words."""
    deadline: int | None = None
    """The last year it can be done (negative = BC); ``None``: by the act's end."""
    from_year: int | None = None
    """It cannot be done before this year (it is shown, but not judged, until then)."""
    check: Literal["any_time", "at_deadline"] = "any_time"
    """``at_deadline``: the condition is judged only once, when the deadline year is over
    (a city to be *held* until a year, not just once)."""
    reward: Reward = Reward()
    where: Where
    condition: Condition
    note: Text
    """The history behind it, as the game tells it."""
    sources: Sources


class Intro(Frozen):
    """The card that opens an act: one advisor speaks."""

    speaker: Annotated[str, Field(min_length=1, max_length=40)]
    text: Text
    goal: Line
    how_to_win: Line


class ActStart(Frozen):
    """Glory and Liberty when an act is started directly (default history's, from the par tool)."""

    glory: int = 0
    liberty: Annotated[int, Field(ge=1, le=100)] = 70


class Act(Frozen):
    """One act of the campaign: a scenario, its years, its intro and its missions."""

    id: Identifier
    n: Annotated[int, Field(ge=1, le=20)]
    title: Line
    question: Line
    from_year: int
    to_year: int
    """The act's last year: when it has been played, the act ends."""
    scenario: Identifier
    intro: Intro
    objectives: tuple[Objective, ...] = Field(min_length=1)
    sources: Sources

    @model_validator(mode="after")
    def _order(self) -> Act:
        if self.to_year < self.from_year:
            raise ValueError("an act ends after it begins")
        ids = [o.id for o in self.objectives]
        if len(ids) != len(set(ids)):
            raise ValueError("objective ids repeat within an act")
        return self


class GloryRules(Frozen):
    """How much Glory each kind of deed is worth (game balance)."""

    battle_won: GloryDelta = 0
    battle_lost: GloryDelta = 0
    sea_battle_won: GloryDelta = 0
    sea_battle_lost: GloryDelta = 0
    province_gained: GloryDelta = 0
    province_lost: GloryDelta = 0
    ally_gained: GloryDelta = 0
    ally_lost: GloryDelta = 0
    colony_founded: GloryDelta = 0
    triumph: GloryDelta = 0
    dedication: GloryDelta = 0
    dedication_types: tuple[str, ...] = ()
    """Monument types whose dedication counts (``temple``, ``basilica`` ...)."""
    games_given: GloryDelta = 0
    chapter_answered: GloryDelta = 0
    famine: GloryDelta = 0
    pillaged: GloryDelta = 0
    rome_taken: GloryDelta = 0
    battle_cap: Annotated[int, Field(ge=0, le=1000)] = 0
    """Most Glory battles can move it in one year, up or down (0: no cap)."""


class LibertyRules(Frozen):
    """How the Republic's dangers, and its safeguards, move Liberty (game balance).

    Every driver reads what the engine already keeps: the magistrates' record (dictators,
    consuls again and again, the triumvirs), the generals' hold on their legions, secessions
    and slave revolts, unrest, years without magistrates, the Italian allies' war and their
    citizenship.
    """

    dictator: Delta = 0
    """A dictator named."""
    dictator_again: Delta = 0
    dictator_again_years: Annotated[int, Field(ge=0, le=100)] = 10
    dictator_unlimited: Delta = 0
    """A dictator beyond the old law: longer than six months, or after the office lapsed."""
    lawful_dictator_months: Annotated[int, Field(ge=1, le=120)] = 6
    dictator_continues: Delta = 0
    """Each further year the same man is dictator beyond the old law (Sulla, Caesar)."""
    consul_again: Delta = 0
    """A man consul again within ``consul_again_years`` of his last consulship."""
    consul_again_years: Annotated[int, Field(ge=0, le=100)] = 10
    consul_again_from_year: int | None = None
    """The law against holding the consulship again within ``consul_again_years`` (the Lex
    Genucia, 342); before it, a man consul again costs nothing."""
    consul_many: Delta = 0
    """A man consul for the ``consul_many_from``-th time or more."""
    consul_many_from: Annotated[int, Field(ge=2, le=20)] = 3
    triumvirs: Delta = 0
    """Per year in which triumvirs hold the state."""
    loyal_army: Delta = 0
    """Each general whose legions come to follow him rather than Rome (once per general)."""
    secession: Delta = 0
    slave_revolt: Delta = 0
    strife: Delta = 0
    """Per year of unrest at or above ``strife_unrest_bp`` (strife between the orders)."""
    strife_unrest_bp: Annotated[int, Field(ge=0, le=10_000)] = 6000
    anarchy: Delta = 0
    """A year without curule magistrates."""
    concord: Delta = 0
    """Gained for every ``concord_years`` calm years in a row: years with no loss of Liberty
    and unrest below ``concord_unrest_bp`` (power passing in peace)."""
    concord_years: Annotated[int, Field(ge=1, le=50)] = 1
    concord_unrest_bp: Annotated[int, Field(ge=0, le=10_000)] = 3000
    social_war: Delta = 0
    citizenship: Delta = 0


class Swing(Frozen):
    """A fixed Glory and Liberty change (an act won or lost)."""

    glory: GloryDelta = 0
    liberty: Delta = 0


class Difficulty(Frozen):
    """How a difficulty level changes the campaign (``normal`` is the data as written).

    Rival courts' aggression and the size of their armies are the core rules' difficulty
    (``rules.rivals.difficulty``); here are the Republic's own: how hard each blow to Liberty
    lands, how much each safeguard gives back, and the cost of a lost act.
    """

    liberty_losses_pct: Annotated[int, Field(ge=10, le=300)] = 100
    liberty_gains_pct: Annotated[int, Field(ge=10, le=300)] = 100
    act_lost: Swing | None = None
    consuls_levy: bool | None = None
    """``False``: the consuls do not raise men on their own (the player must)."""


class Endings(Frozen):
    """The words of the results cards. ``{act}`` is the act's title, ``{n}`` its number."""

    act_won_title: Line = "Act {n} won: {act}"
    act_won_text: Text = "Every main mission of the act is done."
    act_lost_title: Line = "Act {n} lost: {act}"
    act_lost_text: Text = "Not every main mission was done in time. The story goes on."
    won_title: Line = "The Republic stands"
    won_text: Text = "Rome reaches the end of the age still a free Republic."
    lost_liberty_title: Line = "One man holds Rome"
    lost_liberty_text: Text = "Liberty is gone: the Republic is a Republic in name only."
    lost_rome_title: Line = "Rome has fallen"
    lost_rome_text: Text = "The city itself is in an enemy's hands."
    history_text: Text = "In history the Republic ended in 27 BC, when Octavian became Augustus."


class Reckoning(Frozen):
    """At the very end, the civil wars' victor takes the state: Liberty falls for each one."""

    per_civil_war: Delta = 0
    text: Line = "The victor of the civil wars takes the state"


class ChapterEffect(Frozen):
    """What answering a chapter one way does to Glory and Liberty, and whether it is civil war."""

    chapter: Identifier
    choice: Annotated[int, Field(ge=0, le=3)]
    text: Line
    glory: GloryDelta = 0
    liberty: Delta = 0
    civil_war: bool = False


class LawEffect(Frozen):
    """What a law the Senate passes does to Liberty and Glory."""

    law: Identifier
    text: Line
    glory: GloryDelta = 0
    liberty: Delta = 0


class Campaign(Frozen):
    """The guided campaign: Glory, Liberty, the acts and the par."""

    id: Identifier
    name: Line
    player_civ: Identifier
    rome_province: Identifier
    """Rome itself: taken and held for ``rome_held_turns`` turns, the game is lost."""
    rome_held_turns: Annotated[int, Field(ge=1, le=20)] = 2
    start_glory: int = 0
    start_liberty: Annotated[int, Field(ge=1, le=100)] = 70
    liberty_danger: Annotated[int, Field(ge=0, le=100)] = 25
    """At or below this Liberty, the tracker shows the Republic in danger."""
    consuls_levy: bool = True
    """The consuls hold the levy themselves when Rome is at war and short of men (the
    *dilectus*: Polybius 6.19-21): the player directs, but Rome does not stand undefended."""
    act_won: Swing = Swing()
    act_lost: Swing = Swing()
    endings: Endings = Endings()
    difficulty: dict[Identifier, Difficulty] = Field(default_factory=dict)
    """Difficulty level (``easy``, ``hard``) -> what it changes; ``normal`` changes nothing."""
    reckoning: Reckoning = Reckoning()
    gold_provinces: tuple[Identifier, ...] = ()
    """Gold: Rome holds every one of these at the end (the Mediterranean's coasts)."""
    civil_war_civs: tuple[Identifier, ...] = ()
    """A war with one of these states is a civil war (Caesar's party)."""
    glory: GloryRules = GloryRules()
    liberty: LibertyRules = LibertyRules()
    chapter_effects: tuple[ChapterEffect, ...] = ()
    law_effects: tuple[LawEffect, ...] = ()
    acts: tuple[Act, ...] = Field(min_length=1)
    sources: Sources
    par: dict[int, int] = Field(default_factory=dict)
    """Year -> the Glory default history has at the end of that year (``anachronism-par``)."""
    act_starts: dict[Identifier, ActStart] = Field(default_factory=dict)
    """Act id -> default history's Glory and Liberty as it begins (``anachronism-par``): where
    an act started directly (unlocked) begins."""

    @model_validator(mode="after")
    def _acts(self) -> Campaign:
        ids = [a.id for a in self.acts]
        if len(ids) != len(set(ids)):
            raise ValueError("act ids repeat")
        objectives = [o.id for a in self.acts for o in a.objectives]
        if len(objectives) != len(set(objectives)):
            raise ValueError("objective ids repeat between acts")
        for before, after in zip(self.acts, self.acts[1:], strict=False):
            if after.from_year != before.to_year + 1:
                raise ValueError(f"{after.id} must begin the year after {before.id} ends")
        keys = [(e.chapter, e.choice) for e in self.chapter_effects]
        if len(keys) != len(set(keys)):
            raise ValueError("a chapter choice has two effects")
        return self

    def act(self, act_id: str) -> Act | None:
        """The act with this id."""
        return next((a for a in self.acts if a.id == act_id), None)

    def next_act(self, act_id: str) -> Act | None:
        """The act after this one, if any."""
        ids = [a.id for a in self.acts]
        if act_id not in ids or ids.index(act_id) + 1 >= len(ids):
            return None
        return self.acts[ids.index(act_id) + 1]

    def par_at(self, year: int) -> int:
        """Default history's Glory at the end of ``year`` (the nearest year before, if missing)."""
        known = [y for y in self.par if y <= year]
        return self.par[max(known)] if known else self.start_glory
