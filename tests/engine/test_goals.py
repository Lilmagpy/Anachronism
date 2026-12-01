"""The game's purpose (G1, D-307): Glory, Liberty, the six acts and their missions."""

from __future__ import annotations

import pytest

from anachronism.content.loader import Content
from anachronism.content.schema import Stage
from anachronism.engine import goals, senate
from anachronism.engine.actions import (
    ChooseChapter,
    ProposeAlliance,
    ProposeIdea,
    ProposeToSenate,
    RaiseArmy,
    Visit,
    VowTemple,
)
from anachronism.engine.campaign import available, historical_index
from anachronism.engine.game import (
    apply_action,
    end_turn,
    new_campaign,
    new_game,
    next_act,
    replay,
)
from anachronism.engine.goals import objective_defs
from anachronism.engine.save import dumps, loads
from anachronism.engine.state import GameState, TechState
from anachronism.tools.campaign_view import campaign_view
from anachronism.tools.par import DefaultHistory, block, play_default, written
from anachronism.tools.view import build_view

# ---------------------------------------------------------------- a scripted player


def _wanted(state: GameState, chapter_id: str) -> list[int]:
    """Choices of this chapter that open objectives ask for, the most asked first."""
    assert state.campaign is not None
    defs = objective_defs(state)
    votes: dict[int, int] = {}
    for item in state.campaign.objectives:
        if item.state != "open":
            continue
        condition = defs[item.id].condition
        for c in [condition, *condition.any]:
            if c.kind == "chapter_choice" and c.chapter == chapter_id:
                for i in c.choices:
                    votes[i] = votes.get(i, 0) + 1
    return sorted(votes, key=lambda i: (-votes[i], i))


def play_year(state: GameState) -> GameState:
    """Do what each open objective asks this year, answer the chapters, end the year."""
    assert state.campaign is not None
    me = state.player_civ
    defs = objective_defs(state)
    for item in state.campaign.objectives:
        if item.state != "open":
            continue
        condition = defs[item.id].condition
        for c in [condition, *condition.any]:
            if c.kind == "place_visited" and c.monument:
                state, _ = apply_action(state, Visit(civ=me, monument_id=c.monument))
            elif c.kind == "action_taken" and c.action == "senate":
                proposal = senate.available(state)[-1]
                state, _ = apply_action(
                    state,
                    ProposeToSenate(civ=me, issue=proposal.issue.value, proposal=proposal.proposal),
                )
            elif c.kind == "action_taken" and c.action == "propose":
                idea = next(
                    n for n, t in sorted(state.civs[me].tech.items()) if t.stage is Stage.CONCEPT
                )
                state, _ = apply_action(state, ProposeIdea(civ=me, node_id=idea))
            elif c.kind == "action_taken" and c.action == "vow":
                temple = c.match.get("temple", "")
                state, _ = apply_action(state, VowTemple(civ=me, temple=temple, cause="pestilence"))
            elif c.kind == "allied_with" and c.civ:
                state, _ = apply_action(state, ProposeAlliance(civ=me, target=c.civ))
    for _ in range(10):
        if state.chapter is None:
            break
        chapter = state.world.chapters[state.chapter]
        picks = [i for i in _wanted(state, chapter.id) if available(state, chapter.choices[i])]
        choice = picks[0] if picks else historical_index(chapter)
        state, logged = apply_action(
            state, ChooseChapter(civ=me, chapter=chapter.id, choice=choice)
        )
        if not logged.ok:
            break
    state, _ = end_turn(state)
    return state


def _check(state: GameState) -> None:
    """Invariants: ints, Liberty in 0..100, objective states valid, a save loads identically."""
    camp = state.campaign
    assert camp is not None
    assert isinstance(camp.glory, int)
    assert isinstance(camp.liberty, int)
    assert 0 <= camp.liberty <= 100
    assert all(o.state in ("open", "done", "failed") for o in camp.objectives)
    assert all(isinstance(c.glory, int) and isinstance(c.liberty, int) for c in camp.last)
    text = dumps(state)
    assert dumps(loads(text)) == text


@pytest.fixture(scope="module")
def act1_won(content: Content) -> GameState:
    """Act I played to its end by the scripted player (seed 1)."""
    state = new_campaign(content, "act1", 1)
    assert state.campaign is not None
    while state.campaign.outcome is None:
        state = play_year(state)
        assert state.campaign is not None
    return state


@pytest.fixture(scope="module")
def default_history(content: Content) -> DefaultHistory:
    """The whole campaign with the player doing nothing (the par's own run)."""
    return play_default(content)


# ---------------------------------------------------------------- tests


def test_free_play_has_no_campaign(content: Content) -> None:
    state = new_game(content, "rome_509", 1, chronicle=True)
    assert state.campaign is None
    assert build_view(state)["campaign"] is None
    state, _ = end_turn(state)
    assert state.campaign is None


def test_a_campaign_starts_at_act_one(content: Content) -> None:
    state = new_campaign(content, "act1", 1)
    view = campaign_view(state)
    assert view is not None
    assert view["mode"] == "campaign"
    assert view["act"]["id"] == "act1"
    assert (view["act"]["n"], view["act"]["of"]) == (1, 6)
    assert view["act"]["years_left"] == 118
    assert view["glory"]["value"] == content.campaigns["rome"].start_glory
    assert view["liberty"]["value"] == content.campaigns["rome"].start_liberty
    assert view["current"] == "a1_tutorial_curia"
    assert view["outcome"] is None
    kinds = [o["kind"] for o in view["objectives"]]
    assert kinds[:4] == ["tutorial"] * 4
    assert 3 <= kinds.count("main") <= 5
    assert 1 <= kinds.count("bonus") <= 3


def test_the_tutorial_objectives_complete_from_their_actions(content: Content) -> None:
    state = new_campaign(content, "act1", 1)
    me = state.player_civ

    def status(state: GameState, objective: str) -> str:
        assert state.campaign is not None
        return next(o.state for o in state.campaign.objectives if o.id == objective)

    state, logged = apply_action(state, Visit(civ=me, monument_id="curia_hostilia"))
    assert logged.ok
    assert status(state, "a1_tutorial_curia") == "done"
    view = campaign_view(state)
    assert view is not None
    assert view["popups"] == [
        {
            "text": "+5 Glory: Mission done: Go to the Senate house",
            "glory": 5,
            "liberty": 0,
            "seq": 1,
        }
    ]
    assert view["current"] == "a1_tutorial_senate"
    proposal = senate.available(state)[-1]
    state, logged = apply_action(
        state, ProposeToSenate(civ=me, issue=proposal.issue.value, proposal=proposal.proposal)
    )
    assert logged.ok
    assert status(state, "a1_tutorial_senate") == "done"
    idea = next(n for n, t in sorted(state.civs[me].tech.items()) if t.stage is Stage.CONCEPT)
    state, logged = apply_action(state, ProposeIdea(civ=me, node_id=idea))
    assert logged.ok
    assert status(state, "a1_tutorial_idea") == "done"
    assert status(state, "a1_tutorial_end_year") == "open"
    state, _ = end_turn(state)
    assert status(state, "a1_tutorial_end_year") == "done"
    assert state.campaign is not None
    assert state.campaign.glory >= 20


def test_a_visit_to_no_place_is_refused(content: Content) -> None:
    state = new_campaign(content, "act1", 1)
    state, logged = apply_action(state, Visit(civ=state.player_civ, monument_id="atlantis"))
    assert not logged.ok
    assert state.campaign is not None
    assert state.campaign.visited == []


@pytest.mark.parametrize("seed", [1, 2, 3])
def test_invariants_and_exact_replays(content: Content, seed: int) -> None:
    initial = new_campaign(content, "act1", seed)
    state = initial
    me = state.player_civ
    for year in range(20):
        if year % 3 == 0:
            state, _ = apply_action(state, RaiseArmy(civ=me, province="it_roma", size="small"))
        state = play_year(state)
        _check(state)
    again = replay(initial, state.action_log, state.turn)
    assert dumps(again) == dumps(state)


def test_a_scripted_player_wins_act_one(act1_won: GameState) -> None:
    camp = act1_won.campaign
    assert camp is not None
    assert camp.outcome is not None
    assert camp.outcome.kind == "act_won", camp.objectives
    defs = objective_defs(act1_won)
    for item in camp.objectives:
        if defs[item.id].kind in ("tutorial", "main"):
            assert item.state == "done", item.id
    _check(act1_won)
    view = campaign_view(act1_won)
    assert view is not None
    assert view["outcome"]["next_act"] == "act2"
    assert view["outcome"]["summary"]["main_done"] == view["outcome"]["summary"]["main_total"]


def test_the_next_act_carries_glory_liberty_and_ideas(
    content: Content, act1_won: GameState
) -> None:
    fresh = new_campaign(content, "act2", 1)
    me = act1_won.player_civ

    def in_use(state: GameState, node: str) -> bool:
        known = state.civs[me].tech.get(node)
        return known is not None and known.stage.is_adopted

    idea = next(
        n for n in sorted(act1_won.tech_nodes) if not in_use(act1_won, n) and not in_use(fresh, n)
    )
    ended = act1_won.model_copy(deep=True)
    ended.civs[me].tech[idea] = TechState(stage=Stage.ADOPTED, spread_bp=5000)
    state = next_act(content, ended)
    camp, before = state.campaign, ended.campaign
    assert camp is not None
    assert before is not None
    assert state.world.scenario_id == "rome_390"
    assert camp.act == "act2"
    assert (camp.glory, camp.liberty) == (before.glory, before.liberty)
    assert [r.act for r in camp.acts] == ["act1"]
    assert camp.acts[0].won
    assert idea in camp.carried_ideas
    assert state.civs[me].tech[idea].stage.is_adopted
    assert camp.outcome is None
    assert all(o.state == "open" for o in camp.objectives)
    _check(state)


def test_a_later_act_started_directly_begins_from_default_history(content: Content) -> None:
    campaign = content.campaigns["rome"]
    state = new_campaign(content, "act4", 1)
    assert state.campaign is not None
    start = campaign.act_starts["act4"]
    assert (state.campaign.glory, state.campaign.liberty) == (start.glory, start.liberty)
    assert state.world.scenario_id == "rome_264"


def test_liberty_zero_loses_the_game(content: Content) -> None:
    state = new_campaign(content, "act1", 1)
    assert state.campaign is not None
    state.campaign.liberty = 1
    goals._change(state, "a test", liberty=-5)  # the engine's own path for a change
    assert goals._check_lost(state)
    view = campaign_view(state)
    assert view is not None
    assert view["outcome"]["kind"] == "lost"
    assert view["liberty"]["danger"]


def test_default_history_loses_liberty_near_27_bc(default_history: DefaultHistory) -> None:
    final = default_history.final
    assert final is not None
    assert final.campaign is not None
    outcome = final.campaign.outcome
    assert outcome is not None
    assert outcome.kind == "lost"
    assert outcome.liberty == 0
    assert outcome.year >= -30, outcome
    assert [a for a, *_ in default_history.acts] == [f"act{n}" for n in range(1, 7)]
    assert all(lib > 0 for year, lib in default_history.liberty.items() if year < -60)


def test_rome_is_never_taken_in_default_history(default_history: DefaultHistory) -> None:
    assert default_history.rome_taken == []


@pytest.mark.parametrize(("seed", "act"), [(2, None), (3, "act3"), (3, "act4"), (3, "act5")])
def test_rome_stands_when_the_player_does_nothing(
    content: Content, seed: int, act: str | None
) -> None:
    """The armies relieve their own capital and the city arms itself (G1 round 2)."""
    history = play_default(content, seed, act, chain=act is None)
    assert history.rome_taken == [], (seed, act, history.rome_taken)
    assert all(kind != "lost" or liberty == 0 for _, kind, _, _, liberty in history.acts)


@pytest.mark.slow
@pytest.mark.parametrize("seed", [1, 2, 3, 4, 5, 6])
def test_rome_stands_on_every_seed(content: Content, seed: int) -> None:
    """The whole campaign, and each act started directly, on six seeds (ANACHRONISM_SLOW=1)."""
    history = play_default(content, seed)
    assert history.rome_taken == [], (seed, history.rome_taken)
    for act in [f"act{n}" for n in range(1, 7)]:
        alone = play_default(content, seed, act, chain=False)
        assert alone.rome_taken == [], (seed, act, alone.rome_taken)


def test_the_par_in_the_data_is_what_default_history_earns(
    default_history: DefaultHistory,
) -> None:
    assert written() == block(default_history), "run: uv run anachronism-par"
