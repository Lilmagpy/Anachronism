"""The engine's public entry points: start, act, end turns, replay."""

from __future__ import annotations

from collections import defaultdict
from collections.abc import Sequence

from anachronism.content.loader import Content
from anachronism.content.schema import Campaign
from anachronism.engine.actions import LoggedAction
from anachronism.engine.armies import standing_armies
from anachronism.engine.campaign import advance, almanac
from anachronism.engine.commands import apply_action
from anachronism.engine.events import EventLog
from anachronism.engine.goals import begin, carry_over
from anachronism.engine.navies import standing_fleets
from anachronism.engine.reports import snapshot
from anachronism.engine.setup import build_state
from anachronism.engine.state import GameState
from anachronism.engine.turn import end_turn
from anachronism.engine.victory import record_start

__all__ = ["apply_action", "end_turn", "new_campaign", "new_game", "next_act", "replay"]


def new_game(
    content: Content,
    scenario_id: str,
    seed: int,
    player_civ: str | None = None,
    difficulty: str = "normal",
    chronicle: bool = False,
) -> GameState:
    """Start a scenario with a seed; the same inputs always give the same game.

    ``player_civ`` picks which civilisation the player guides (default: the scenario's);
    ``difficulty`` a level from the rules (``easy``, ``normal``, ``hard``); ``chronicle``
    plays along history in chapters (D-120), where the scenario has a campaign.
    """
    state = build_state(content, scenario_id, seed, player_civ, difficulty, chronicle)
    standing_armies(state)
    standing_fleets(state)
    for civ_id in sorted(state.civs):
        state.civs[civ_id].history.append(snapshot(state, civ_id))
    record_start(state)
    if chronicle:  # the first chapter, and the world as it stands, open the game (D-120)
        opening = EventLog(turn=state.turn, year=state.year)
        almanac(state, state.year - 1, opening)
        advance(state, opening)
        state.events.extend(opening.items)
    return state


def new_campaign(
    content: Content,
    act_id: str,
    seed: int,
    campaign_id: str | None = None,
    difficulty: str = "normal",
) -> GameState:
    """Start the guided campaign (G1, D-307) at an act: its scenario, played in chapters.

    The first act starts from the campaign's own Glory and Liberty; a later act started
    directly starts from default history's (``act_starts``, written by the par tool).

    Raises:
        ValueError: if there is no such campaign or act.
    """
    campaign = _campaign(content, campaign_id)
    act = campaign.act(act_id)
    if act is None:
        known = ", ".join(a.id for a in campaign.acts)
        raise ValueError(f"unknown act {act_id!r} (choose: {known})")
    state = new_game(
        content, act.scenario, seed, campaign.player_civ, difficulty=difficulty, chronicle=True
    )
    begin(state, campaign, act, None)
    if act.n > 1 and act.id in campaign.act_starts:  # default history's scores at this act
        start = campaign.act_starts[act.id]
        assert state.campaign is not None
        state.campaign.glory = start.glory
        state.campaign.liberty = start.liberty
    return state


def next_act(content: Content, state: GameState) -> GameState:
    """The next act of the campaign, carrying over Glory, Liberty, the record and the ideas.

    Each act is played in its own scenario (the map and the peoples of its age); what the
    player made of Rome so far passes on. The new game keeps the old one's seed.

    Raises:
        ValueError: if the game is not a campaign, or its act has not ended with a next act.
    """
    camp = state.campaign
    campaign = state.world.campaign
    if camp is None or campaign is None:
        raise ValueError("this game is not a campaign")
    if camp.outcome is None or camp.outcome.next_act is None:
        raise ValueError("the act has not ended, or the campaign is over")
    act = campaign.act(camp.outcome.next_act)
    assert act is not None
    carry = carry_over(state, camp.start_ideas)
    new = new_game(
        content,
        act.scenario,
        state.seed,
        campaign.player_civ,
        difficulty=state.world.difficulty,
        chronicle=True,
    )
    for node_id in carry.carried_ideas:  # ideas the model made up in earlier acts (D-021)
        if node_id not in new.tech_nodes and node_id in state.tech_nodes:
            new.tech_nodes[node_id] = state.tech_nodes[node_id]
    new.tech_nodes = dict(sorted(new.tech_nodes.items()))
    begin(new, campaign, act, carry)
    return new


def _campaign(content: Content, campaign_id: str | None) -> Campaign:
    if campaign_id is None:
        if not content.campaigns:
            raise ValueError("no campaign in the content")
        return content.campaigns[sorted(content.campaigns)[0]]
    found = content.campaigns.get(campaign_id)
    if found is None:
        raise ValueError(f"unknown campaign {campaign_id!r}")
    return found


def replay(initial: GameState, log: Sequence[LoggedAction], until_turn: int) -> GameState:
    """Rebuild a game from its starting state and action log (D-021).

    Actions are re-applied in their original order at the turn they were taken, then turns
    are resolved until ``until_turn`` turns have been completed.
    """
    by_turn: dict[int, list[LoggedAction]] = defaultdict(list)
    for entry in log:
        by_turn[entry.turn].append(entry)
    state = initial
    while state.turn < until_turn:
        for entry in by_turn.get(state.turn, []):
            state, _ = apply_action(state, entry.action)
        state, _ = end_turn(state)
    for entry in by_turn.get(state.turn, []):
        state, _ = apply_action(state, entry.action)
    return state
