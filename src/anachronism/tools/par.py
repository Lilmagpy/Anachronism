"""The par (G1, D-307): ``uv run anachronism-par``.

Plays the guided campaign from its first act with the player doing nothing (the Fasti and the
chapters settle as history went; the consuls hold the levy), and writes into the campaign's
YAML file the Glory default history has at the end of every year (``par``) and its Glory and
Liberty as each act begins (``act_starts``, where an act started directly begins). A test
checks that the data matches what this computes, so the par is never stale.

``--check`` compares without writing (exit 1 if they differ).
"""

from __future__ import annotations

import argparse
from collections.abc import Callable, Sequence
from dataclasses import dataclass, field
from pathlib import Path

from anachronism.content.loader import PACKS_DIR, Content, load_content
from anachronism.content.schema import Campaign
from anachronism.engine.game import end_turn, new_campaign, next_act
from anachronism.engine.state import GameState

PAR_SEED = 1
"""Default history is played with this seed (the par is one fixed history)."""
CAMPAIGN_FILE = PACKS_DIR / "europe" / "acts_rome.yaml"
MARKER = "    # --- par: written by `uv run anachronism-par`; do not edit by hand"
PER_LINE = 10

Writer = Callable[[str], None]


@dataclass
class DefaultHistory:
    """What default history did: Glory by year, each act's start, and how it ended."""

    par: dict[int, int] = field(default_factory=dict)
    act_starts: dict[str, tuple[int, int]] = field(default_factory=dict)
    acts: list[tuple[str, str, int, int, int]] = field(default_factory=list)
    """(act, result, year, glory, liberty) for each act that ended."""
    liberty: dict[int, int] = field(default_factory=dict)
    """Year -> Liberty at the end of each turn (the last year it covered)."""
    final: GameState | None = None
    ends: list[GameState] = field(default_factory=list)
    """The game as each act ended (its outcome shown), in order."""
    rome_taken: list[int] = field(default_factory=list)
    """Years at whose end Rome itself was in an enemy's hands (default history: none)."""


def play_default(
    content: Content, seed: int = PAR_SEED, act: str | None = None, *, chain: bool = True
) -> DefaultHistory:
    """Play the campaign with the player doing nothing.

    From the first act (or ``act``) to the end, or with ``chain=False`` that one act only.
    """
    campaign = _campaign(content)
    first = campaign.acts[0]
    state = new_campaign(content, act or first.id, seed, campaign.id)
    result = DefaultHistory()
    while True:
        camp = state.campaign
        assert camp is not None
        if camp.outcome is None:
            state, _ = end_turn(state)
            assert state.campaign is not None
            result.liberty[state.year - 1] = state.campaign.liberty
            if state.campaign.rome_lost_turns:
                result.rome_taken.append(state.year - 1)
            continue
        result.ends.append(state)
        outcome = camp.outcome
        result.acts.append((camp.act, outcome.kind, outcome.year, outcome.glory, outcome.liberty))
        if outcome.next_act is None or not chain:
            break
        state = next_act(content, state)
        assert state.campaign is not None
        result.act_starts[state.campaign.act] = (state.campaign.glory, state.campaign.liberty)
    camp = state.campaign
    assert camp is not None
    result.final = state
    known = dict(camp.glory_by_year)
    value = campaign.start_glory
    for year in range(first.from_year, campaign.acts[-1].to_year + 1):
        value = known.get(year, value)
        result.par[year] = value
    return result


def _campaign(content: Content) -> Campaign:
    if not content.campaigns:
        raise SystemExit("no campaign in the content")
    return content.campaigns[sorted(content.campaigns)[0]]


def block(history: DefaultHistory) -> str:
    """The generated YAML block (par and act starts) that ends the campaign file."""
    items = [f"{year}: {glory}" for year, glory in sorted(history.par.items())]
    lines = [MARKER + " " + "-" * 10]
    rows = [", ".join(items[i : i + PER_LINE]) for i in range(0, len(items), PER_LINE)]
    lines.append("    par: {" + (",\n      ".join(rows)) + "}")
    lines.append("    act_starts:")
    for act, (glory, liberty) in sorted(history.act_starts.items()):
        lines.append(f"      {act}: {{glory: {glory}, liberty: {max(1, liberty)}}}")
    if not history.act_starts:
        lines[-1] += " {}"
    return "\n".join(lines) + "\n"


def written(path: Path = CAMPAIGN_FILE) -> str:
    """The generated block as it stands in the file."""
    text = path.read_text(encoding="utf-8")
    at = text.find(MARKER)
    return text[at:] if at >= 0 else ""


def write(history: DefaultHistory, path: Path = CAMPAIGN_FILE) -> None:
    """Replace the generated block at the end of the campaign file."""
    text = path.read_text(encoding="utf-8")
    at = text.find(MARKER)
    if at < 0:
        raise SystemExit(f"{path}: the par marker line is missing")
    path.write_text(text[:at] + block(history), encoding="utf-8")


def main(argv: Sequence[str] | None = None, write_line: Writer = print) -> int:
    """Compute the par and write it (or, with ``--check``, compare it)."""
    parser = argparse.ArgumentParser(prog="anachronism-par", description=__doc__)
    parser.add_argument("--check", action="store_true", help="compare only; exit 1 if stale")
    parser.add_argument("--seed", type=int, default=PAR_SEED)
    args = parser.parse_args(argv)
    history = play_default(load_content(), args.seed)
    for act, kind, year, glory, liberty in history.acts:
        write_line(f"{act}: {kind} in {_year(year)}, Glory {glory}, Liberty {liberty}")
    if args.check:
        same = written() == block(history)
        write_line("par is up to date" if same else "par is stale: run uv run anachronism-par")
        return 0 if same else 1
    write(history)
    write_line(f"par written to {CAMPAIGN_FILE}")
    return 0


def _year(year: int) -> str:
    return f"{-year} BC" if year < 0 else f"AD {year}"
