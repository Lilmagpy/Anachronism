"""Applying player and AI actions to the state (validation first, then changes)."""

from __future__ import annotations

from anachronism.content.schema import Stage
from anachronism.engine import city_acts  # F2 places
from anachronism.engine.actions import (
    Action,
    AnswerEnvoy,
    ArmyAssault,
    ArmyDeploy,
    ArmyEngage,
    ArmyFormation,
    ArmyPlan,
    ArmyStance,
    BackCandidate,
    Build,
    BuildFleet,
    CancelProject,
    ChooseChapter,
    ChooseDilemma,
    ChooseSite,
    ComeToAid,
    ConsultBooks,
    Contio,
    DeclareWar,
    DemandTribute,
    DisbandArmy,
    Expiate,
    Explain,
    Fortify,
    GiveGames,
    HastenProject,
    HireMercenaries,
    HoldFestival,
    LoggedAction,
    MakePeace,
    MarchArmy,
    PauseProject,
    Persuade,
    ProposeAlliance,
    ProposeIdea,
    ProposeToSenate,
    RaiseArmy,
    ResumeProject,
    RuleOnIdea,
    SailFleet,
    ScuttleFleet,
    SealBorders,
    SendEnvoy,
    SendMissionaries,
    SendSpies,
    SetPriority,
    SpreadRumours,
    StartProject,
    Unqueue,
    Visit,
    VowTemple,
)
from anachronism.engine.armies import apply_orders
from anachronism.engine.buildings import queue as queue_building
from anachronism.engine.buildings import unqueue as unqueue_building
from anachronism.engine.campaign import choose as choose_chapter
from anachronism.engine.decrees import apply_decree
from anachronism.engine.dilemmas import answer
from anachronism.engine.diplomacy import apply_diplomacy
from anachronism.engine.events import EventLog
from anachronism.engine.goals import after_action, visit  # G1 (D-307)
from anachronism.engine.judge import apply_ruling
from anachronism.engine.offers import respond
from anachronism.engine.projects import begin_project, hasten
from anachronism.engine.senate import back_man, persuade_family, propose_to_senate
from anachronism.engine.state import GameState
from anachronism.engine.tech import describe_blockers, propose


def apply_action(state: GameState, action: Action) -> tuple[GameState, LoggedAction]:
    """Apply an action and log it.

    ``state`` itself is unchanged. A rejected action changes nothing except the log, where
    its reason is recorded.
    """
    new = state.model_copy(deep=True)
    ok, message = _apply(new, action)
    logged = LoggedAction(turn=new.turn, action=action, ok=ok, message=message)
    new.action_log.append(logged)
    after_action(new, action, ok)  # G1: the campaign's missions, Glory and Liberty
    return new, logged


def _apply(state: GameState, action: Action) -> tuple[bool, str]:
    civ = state.civs.get(action.civ)
    if civ is None:
        return False, f"unknown civilisation {action.civ!r}"
    if isinstance(
        action, HoldFestival | HireMercenaries | Explain | SealBorders | SpreadRumours | SendSpies
    ):
        return apply_decree(state, action)
    if isinstance(
        action,
        RaiseArmy
        | MarchArmy
        | ArmyStance
        | ArmyPlan
        | ArmyFormation
        | ArmyDeploy
        | ArmyAssault
        | ArmyEngage
        | DisbandArmy
        | Fortify
        | BuildFleet
        | SailFleet
        | ScuttleFleet,
    ):
        if isinstance(action, RaiseArmy) and civ.id == state.player_civ:  # F2 places: the dilectus
            return _levy(state, action)
        return apply_orders(state, action)
    if isinstance(action, Visit):  # G1 (D-307)
        return visit(state, action.monument_id)
    if isinstance(action, Contio):  # F2 places
        return city_acts.apply_contio(state, action)
    if isinstance(action, VowTemple):
        return city_acts.apply_vow(state, action)
    if isinstance(action, GiveGames):
        return city_acts.apply_games(state, action)
    if isinstance(action, ChooseSite):
        return city_acts.apply_site(state, action)
    if isinstance(action, Expiate):
        return city_acts.apply_expiate(state, action)
    if isinstance(action, ConsultBooks):
        return city_acts.apply_sibyl(state, action)
    if isinstance(action, Build):
        return queue_building(state, action.civ, action.province, action.building)
    if isinstance(action, Unqueue):
        return unqueue_building(state, action.civ, action.province, action.building)
    if isinstance(action, AnswerEnvoy):
        if state.offer is None or civ.id != state.player_civ:
            return False, "no envoys are waiting"
        events = EventLog(turn=state.turn, year=state.year)
        message = respond(state, accept=action.accept, events=events)
        state.events.extend(events.items)
        return True, message
    if isinstance(action, Persuade):
        return persuade_family(state, action)
    if isinstance(action, BackCandidate):
        return back_man(state, action)
    if isinstance(action, ProposeToSenate):
        return propose_to_senate(state, action)
    if isinstance(action, ChooseChapter):
        if civ.id != state.player_civ:
            return False, "only the player's court plays the chronicle"
        return choose_chapter(state, action.chapter, action.choice)
    if isinstance(action, ChooseDilemma):
        dilemma = state.world.dilemmas.get(action.dilemma)
        if dilemma is None or state.dilemma != action.dilemma or civ.id != state.player_civ:
            return False, "that question is not before the court"
        if not 0 <= action.choice < len(dilemma.choices):
            return False, "no such answer"
        state.dilemma = None
        return True, answer(state, dilemma, action.choice)
    if isinstance(action, RuleOnIdea):
        return apply_ruling(state, civ.id, action.ruling)
    if isinstance(
        action,
        DeclareWar
        | MakePeace
        | SendEnvoy
        | ProposeAlliance
        | ComeToAid
        | SendMissionaries
        | DemandTribute,
    ):
        return apply_diplomacy(state, action)
    node = state.tech_nodes.get(action.node_id)
    if node is None:
        return False, f"unknown idea {action.node_id!r}"
    known = civ.tech.get(node.id)
    project = civ.projects.get(node.id)

    if isinstance(action, ProposeIdea):
        if known is not None and known.stage.is_adopted:
            return False, f"{node.name} is already in use"
        result = propose(state, civ.id, node.id)
        if result.blocked:
            return True, f"{node.name}: {describe_blockers(state, result)}."
        return True, f"{node.name} could be attempted now."

    if isinstance(action, StartProject):
        return begin_project(state, civ.id, node.id, action.priority)

    if project is None:
        return False, f"there is no project for {node.name}"
    if isinstance(action, HastenProject):
        return hasten(state, civ, node.id)
    if isinstance(action, PauseProject):
        if project.paused:
            return False, f"{node.name} is already paused"
        project.paused = True
        return True, f"Work on {node.name} is paused."
    if isinstance(action, ResumeProject):
        if not project.paused:
            return False, f"{node.name} is not paused"
        project.paused = False
        return True, f"Work on {node.name} resumes."
    if isinstance(action, CancelProject):
        del civ.projects[node.id]
        civ.tech[node.id].stage = Stage.CONCEPT
        return True, f"Work on {node.name} is abandoned."
    if isinstance(action, SetPriority):
        project.priority = action.priority
        return True, f"{node.name} now has {action.priority} priority."
    raise AssertionError(f"unhandled action {action!r}")


def _levy(state: GameState, action: RaiseArmy) -> tuple[bool, str]:
    """The player's levy (F2 places): the order as ever, then the dilectus played on the Campus."""
    before = {a.id: a.men for a in state.armies.values() if a.owner == action.civ}
    ok, message = apply_orders(state, action)
    if ok:
        for army_id in sorted(state.armies):
            army = state.armies[army_id]
            if army.owner == action.civ and army.men > before.get(army_id, 0):
                city_acts.levy_event(state, army_id, army.men - before.get(army_id, 0))
    return ok, message
