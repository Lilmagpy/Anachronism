"""The guided campaign as the client draws it (G1, D-307): ``view["campaign"]``.

The engine (``engine/goals.py``) keeps Glory, Liberty, the act and its missions in the game
state; this turns them into the tracker, the popups, the act intro and the results cards. The
client draws it and never computes it. It is ``None`` in Free Play. The contract is in
``docs/plans/briefs/g1_purpose.md``.
"""

from __future__ import annotations

from typing import Any

from anachronism.content.schema import Condition, Objective
from anachronism.content.schema.acts import Act
from anachronism.engine.goals import actions_done, allies_of, current_act, current_objective
from anachronism.engine.goals_state import Change, Outcome
from anachronism.engine.state import GameState


def campaign_view(state: GameState) -> dict[str, Any] | None:
    """The campaign block of the view, or ``None`` in Free Play."""
    camp = state.campaign
    campaign = state.world.campaign
    if camp is None or campaign is None:
        return None
    act = current_act(state)
    played = state.year - 1
    defs = {o.id: o for o in act.objectives}
    return {
        "mode": "campaign",
        "act": _act(act, len(campaign.acts), state.year),
        "glory": {
            "value": camp.glory,
            "par": campaign.par_at(min(played, act.to_year)),
            "par_at_end": campaign.par_at(act.to_year),
            "change": sum(c.glory for c in camp.last),
            "why": [{"text": c.text, "delta": c.glory} for c in camp.last if c.glory],
        },
        "liberty": {
            "value": camp.liberty,
            "danger": camp.liberty <= campaign.liberty_danger,
            "change": sum(c.liberty for c in camp.last),
            "why": [{"text": c.text, "delta": c.liberty} for c in camp.last if c.liberty],
        },
        "objectives": [
            _objective(state, defs[item.id], item.state, act) for item in camp.objectives
        ],
        "current": current_objective(state),
        "popups": [_popup(c) for c in camp.fresh],
        "outcome": _outcome(state, camp.outcome) if camp.outcome is not None else None,
        "finished": camp.finished,
        "civil_wars": len(camp.civil_wars),
        "acts_done": [
            {"act": r.act, "won": r.won, "glory": r.glory, "par": r.par, "liberty": r.liberty}
            for r in camp.acts
        ],
    }


def _act(act: Act, of: int, year: int) -> dict[str, Any]:
    return {
        "id": act.id,
        "n": act.n,
        "of": of,
        "title": act.title,
        "question": act.question,
        "from": act.from_year,
        "to": act.to_year,
        "years_left": max(0, act.to_year - year),
        "intro": {
            "speaker": act.intro.speaker,
            "text": act.intro.text,
            "goal": act.intro.goal,
            "how_to_win": act.intro.how_to_win,
        },
    }


def _objective(state: GameState, objective: Objective, status: str, act: Act) -> dict[str, Any]:
    reward = {
        key: value
        for key, value in (("glory", objective.reward.glory), ("liberty", objective.reward.liberty))
        if value
    }
    where: dict[str, Any] = {"kind": objective.where.kind}
    if objective.where.kind == "place":
        where["monument_id"] = objective.where.monument_id
    elif objective.where.kind == "province":
        where["province_id"] = objective.where.province_id
    elif objective.where.kind == "panel":
        where["panel"] = objective.where.panel
    return {
        "id": objective.id,
        "kind": objective.kind,
        "state": status,
        "text": objective.text,
        "how": objective.how,
        "deadline": objective.deadline,
        "progress": _progress(state, objective.condition) if status == "open" else None,
        "reward": reward,
        "where": where,
        "note": objective.note,
        "sources": list(objective.sources),
    }


def _progress(state: GameState, condition: Condition) -> dict[str, int] | None:
    """How far along a counted objective is (``{"value": 2, "target": 4}``), else ``None``."""
    camp = state.campaign
    assert camp is not None
    if condition.kind == "allies_at_least":
        return {"value": len(allies_of(state)), "target": condition.count}
    if condition.kind == "turn_ended" and condition.count > 1:
        return {"value": min(camp.turns_ended, condition.count), "target": condition.count}
    if condition.kind in ("glory_at_least", "liberty_at_least"):
        value = camp.glory if condition.kind == "glory_at_least" else camp.liberty
        return {"value": value, "target": condition.value or 0}
    if condition.kind == "action_taken" and condition.count > 1:
        done = actions_done(camp, condition)
        return {"value": min(done, condition.count), "target": condition.count}
    return None


def _popup(change: Change) -> dict[str, Any]:
    parts = []
    if change.glory:
        parts.append(f"{change.glory:+d} Glory")
    if change.liberty:
        parts.append(f"{change.liberty:+d} Liberty")
    text = f"{', '.join(parts)}: {change.text}" if parts else change.text
    return {"text": text, "glory": change.glory, "liberty": change.liberty, "seq": change.seq}


def _outcome(state: GameState, outcome: Outcome) -> dict[str, Any]:
    camp = state.campaign
    campaign = state.world.campaign
    assert camp is not None
    assert campaign is not None
    titles = {a.id: a.title for a in campaign.acts}
    final = campaign.acts[-1]
    after = campaign.act(outcome.next_act) if outcome.next_act else None
    return {
        "kind": outcome.kind,
        "title": outcome.title,
        "text": outcome.text,
        "grade": outcome.grade,
        "next_act": outcome.next_act,
        "summary": {
            "year": outcome.year,
            "glory": outcome.glory,
            "par": outcome.par,
            "liberty": outcome.liberty,
            "main_done": outcome.main_done,
            "main_total": outcome.main_total,
            "bonus_done": outcome.bonus_done,
            "bonus_total": outcome.bonus_total,
            "objectives_done": outcome.main_done + outcome.bonus_done,
            "objectives": outcome.main_total + outcome.bonus_total,
            "civil_wars": outcome.civil_wars,
            "coasts_held": outcome.gold_held,
            "coasts_needed": outcome.gold_total,
            "next": f"Act {after.n}: {after.title}" if after is not None else None,
            "acts": [
                {
                    "act": r.act,
                    "title": titles.get(r.act, r.act),
                    "won": r.won,
                    "glory": r.glory,
                    "par": r.par,
                    "liberty": r.liberty,
                }
                for r in camp.acts
            ],
            "history": campaign.endings.history_text,
            "history_glory": campaign.par_at(final.to_year),
        },
    }
