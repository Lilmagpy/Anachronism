"""The guided campaign's changing state (G1, D-307): Glory, Liberty, the act and its missions.

Models only; the rules live in ``engine/goals.py``. Integers throughout (D-035). Everything
here is computed from recorded state and actions, so a replay rebuilds it exactly (D-021).
"""

from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class _Mutable(BaseModel):
    model_config = ConfigDict(extra="forbid")


ObjectiveStatus = Literal["open", "done", "failed"]
OutcomeKind = Literal["act_won", "act_lost", "won", "lost"]
Grade = Literal["gold", "silver", "bronze"]


class Change(_Mutable):
    """One visible reason Glory or Liberty moved ("+12 Glory: triumph of Camillus")."""

    seq: int
    """Counts up through the whole campaign, so the client can show each change once."""
    turn: int
    year: int
    text: str
    glory: int = 0
    liberty: int = 0


class ObjectiveState(_Mutable):
    """Where one objective of the act stands."""

    id: str
    state: ObjectiveStatus = "open"
    year: int | None = None
    """The year it was done or failed."""


class ActRecord(_Mutable):
    """How a finished act went, kept for the end of the game."""

    act: str
    won: bool
    year: int
    glory: int
    par: int
    liberty: int
    done: list[str] = Field(default_factory=list)
    """Objectives done."""
    failed: list[str] = Field(default_factory=list)


class Outcome(_Mutable):
    """An act or the game has ended; shown until the player acknowledges it."""

    kind: OutcomeKind
    title: str
    text: str
    grade: Grade | None = None
    next_act: str | None = None
    year: int
    glory: int
    par: int
    liberty: int
    main_done: int
    main_total: int
    bonus_done: int
    bonus_total: int
    civil_wars: int
    gold_held: int = 0
    gold_total: int = 0


class CampaignState(_Mutable):
    """The campaign in one game (``None`` in Free Play)."""

    campaign: str
    """The ``campaigns`` id in the content (``rome``)."""
    act: str
    glory: int
    liberty: int
    objectives: list[ObjectiveState] = Field(default_factory=list)
    """In the act's order."""
    visited: list[str] = Field(default_factory=list)
    """Places of Rome the player has gone to this act (sorted, each once)."""
    actions: dict[str, int] = Field(default_factory=dict)
    """Successful player actions this act, counted by key (``kind`` and ``kind|field=value``)."""
    turns_ended: int = 0
    """Years the player has ended this act."""
    plebeian_offices: list[str] = Field(default_factory=list)
    """Offices a plebeian has held this act (sorted)."""
    seq: int = 0
    last: list[Change] = Field(default_factory=list)
    """The changes since the last year began: the tracker's "why"."""
    fresh: list[Change] = Field(default_factory=list)
    """The changes made by the last action or the last turn: the popups."""
    glory_by_year: dict[int, int] = Field(default_factory=dict)
    """Year -> Glory at the end of that year (for the results against the par)."""
    civil_wars: list[str] = Field(default_factory=list)
    """What made each civil war (a chapter answered so, or a war with a party's state)."""
    acts: list[ActRecord] = Field(default_factory=list)
    """Acts already finished, in order."""
    carried_ideas: list[str] = Field(default_factory=list)
    """Ideas the player had brought into use in earlier acts, carried into this one."""
    start_ideas: list[str] = Field(default_factory=list)
    """Ideas in use when this act began (those added since are the player's to carry on)."""
    outcome: Outcome | None = None
    finished: bool = False
    """The game is over (won or lost) and the result has been acknowledged."""
    # what has already been counted, so each deed moves the scores once
    events_seen: int = 0
    chapters_seen: list[str] = Field(default_factory=list)
    laws_seen: list[str] = Field(default_factory=list)
    record_seen: int = 0
    held: list[str] = Field(default_factory=list)
    """Provinces Rome held when last looked at (sorted)."""
    allies: list[str] = Field(default_factory=list)
    """Rome's allies and tributaries when last looked at (sorted)."""
    colonies: list[str] = Field(default_factory=list)
    secessions_seen: int = 0
    revolts_seen: int = 0
    social_war_seen: bool = False
    citizenship_seen: bool = False
    loyal_generals: list[str] = Field(default_factory=list)
    """Generals whose legions would follow them against Rome, already counted (sorted)."""
    calm_years: int = 0
    """Calm years in a row toward the next gain of concord."""
    rome_lost_turns: int = 0
    """Turns in a row that Rome itself has been in an enemy's hands."""
