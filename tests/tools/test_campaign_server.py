"""The guided campaign through the engine bridge (G1, D-307)."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from anachronism.content.loader import Content, load_content
from anachronism.engine import goals
from anachronism.tools.server import UNLOCKED_FILE, RequestError, Session


@pytest.fixture(scope="module")
def content() -> Content:
    return load_content()


def session(content: Content, tmp_path: Path) -> Session:
    return Session(content, tmp_path / "saves", settings_dir=tmp_path / "settings")


def test_only_the_first_act_is_unlocked_at_first(content: Content, tmp_path: Path) -> None:
    s = session(content, tmp_path)
    got = s.campaign_unlocked({})
    assert got["unlocked"] == ["act1"]
    assert [a["id"] for a in got["acts"]] == [f"act{n}" for n in range(1, 7)]
    assert got["acts"][0]["scenario"] == "rome_509"
    with pytest.raises(RequestError):
        s.new_game({"campaign": True, "act": "act3"})


def test_unlocking_is_kept_in_the_settings_folder(content: Content, tmp_path: Path) -> None:
    s = session(content, tmp_path)
    s.campaign_unlocked({"unlock": "act3"})
    saved = json.loads((tmp_path / "settings" / UNLOCKED_FILE).read_text(encoding="utf-8"))
    assert saved == {"unlocked": ["act1", "act3"]}
    again = session(content, tmp_path)
    assert again.campaign_unlocked({})["unlocked"] == ["act1", "act3"]
    view = again.new_game({"campaign": True, "act": "act3", "chronicle": True})
    assert view["campaign"]["act"]["id"] == "act3"
    assert again.campaign_unlocked({"reset": True})["unlocked"] == ["act1"]
    with pytest.raises(RequestError):
        again.campaign_unlocked({"unlock": "act9"})


def test_free_play_view_has_no_campaign(content: Content, tmp_path: Path) -> None:
    s = session(content, tmp_path)
    view = s.new_game({"scenario": "rome_509", "chronicle": True})
    assert view["campaign"] is None


def test_an_act_ends_and_the_next_begins(content: Content, tmp_path: Path) -> None:
    s = session(content, tmp_path)
    view = s.new_game({"campaign": True, "act": "act1", "chronicle": True, "seed": 2})
    assert view["campaign"]["act"]["id"] == "act1"
    reply = s.act({"action": {"kind": "visit", "monument_id": "curia_hostilia"}})
    assert reply["accepted"]
    assert reply["view"]["campaign"]["popups"][0]["glory"] == 5
    with pytest.raises(RequestError):
        s.ack_outcome({})
    state = s.game()
    goals._end_act(state)  # the act's last year has been played (the engine's own judgement)
    with pytest.raises(RequestError):
        s.end_turn({})
    s._unlock_next()
    assert "act2" in s.campaign_unlocked({})["unlocked"]
    nxt = s.ack_outcome({})
    assert nxt["campaign"]["act"]["id"] == "act2"
    assert nxt["campaign"]["outcome"] is None
    assert nxt["campaign"]["acts_done"][0]["act"] == "act1"
    assert (tmp_path / "saves" / "autosave.json").exists()
