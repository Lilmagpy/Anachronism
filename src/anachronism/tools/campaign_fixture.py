"""Write the client's campaign fixture from real engine runs (G1, D-307).

``uv run python -m anachronism.tools.campaign_fixture`` writes
``client/data/fixtures/campaign_509.json``: ``view["campaign"]`` as the engine computes it,
so the client can be built and photographed without a running engine.

- ``campaign``: Act I at its first year (509 BC), before anything is done.
- ``later``: the same act a dozen years on, after the four tutorial actions (go to the Curia,
  put a matter to the Senate, whisper an idea, end the year), the chapters answered as history.
- ``demo``: the results cards. ``act_lost`` and ``lost`` are default history's own (Act I
  lost in 391 BC; Liberty 0 in 27 BC); ``act_won`` and ``won`` are the same games with every
  mission marked done (and, for ``won``, no civil war and Liberty kept), then judged by the
  engine. ``popups`` are the changes of one real turn.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from anachronism.content.loader import Content, load_content
from anachronism.engine import goals
from anachronism.engine.actions import ChooseChapter, ProposeIdea, ProposeToSenate, Visit
from anachronism.engine.campaign import historical_index
from anachronism.engine.game import apply_action, end_turn, new_campaign
from anachronism.engine.senate import available
from anachronism.engine.state import GameState
from anachronism.tools.campaign_view import campaign_view
from anachronism.tools.par import play_default

FIXTURE = Path(__file__).resolve().parents[3] / "client" / "data" / "fixtures" / "campaign_509.json"
LATER_YEARS = 12


def _answer(state: GameState) -> GameState:
    while state.chapter is not None:
        chapter = state.world.chapters[state.chapter]
        state, logged = apply_action(
            state,
            ChooseChapter(
                civ=state.player_civ, chapter=chapter.id, choice=historical_index(chapter)
            ),
        )
        if not logged.ok:
            break
    return state


def later(content: Content) -> GameState:
    """Act I some years on, after the tutorial's four actions."""
    state = new_campaign(content, "act1", 1)
    me = state.player_civ
    state, _ = apply_action(state, Visit(civ=me, monument_id="curia_hostilia"))
    proposal = available(state)[-1]
    state, _ = apply_action(
        state, ProposeToSenate(civ=me, issue=proposal.issue.value, proposal=proposal.proposal)
    )
    idea = next(n for n, t in sorted(state.civs[me].tech.items()) if not t.stage.is_adopted)
    state, _ = apply_action(state, ProposeIdea(civ=me, node_id=idea))
    for _ in range(LATER_YEARS):
        state = _answer(state)
        state, _ = end_turn(state)
    return state


def _judged(state: GameState, *, clean: bool) -> dict[str, Any]:
    """The act's end judged with every mission done (and, if ``clean``, no civil war)."""
    copy = state.model_copy(deep=True)
    camp = copy.campaign
    assert camp is not None
    camp.outcome = None
    camp.acts = camp.acts[:-1]
    for item in camp.objectives:
        item.state = "done"
    if clean:
        camp.civil_wars = []
        camp.liberty = max(camp.liberty, 40)
        camp.glory = max(
            camp.glory, (copy.world.campaign.par_at(-27) if copy.world.campaign else 0)
        )
    goals._end_act(copy)  # the engine's own judgement, on a copy
    view = campaign_view(copy)
    assert view is not None
    return dict(view["outcome"])


def build(content: Content) -> dict[str, Any]:
    """The fixture's content."""
    start = campaign_view(new_campaign(content, "act1", 1))
    state = later(content)
    on = campaign_view(state)
    history = play_default(content)
    first, last = history.ends[0], history.ends[-1]
    first_view, last_view = campaign_view(first), campaign_view(last)
    assert start is not None
    assert on is not None
    assert first_view is not None
    assert last_view is not None
    turn = next(s for s in history.ends if s.campaign and s.campaign.last)
    turn_view = campaign_view(turn)
    assert turn_view is not None
    return {
        "_about": (__doc__ or "").strip(),
        "campaign": start,
        "later": on,
        "demo": {
            "popups": turn_view["popups"],
            "act_won": _judged(first, clean=False),
            "act_lost": first_view["outcome"],
            "won": _judged(last, clean=True),
            "lost": last_view["outcome"],
        },
    }


def main() -> int:
    """Write the fixture."""
    data = build(load_content())
    FIXTURE.parent.mkdir(parents=True, exist_ok=True)
    FIXTURE.write_text(json.dumps(data, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {FIXTURE}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
