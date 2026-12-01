"""Content gathered from pack files, before cross-checking."""

from __future__ import annotations

from dataclasses import dataclass, field

from anachronism.content.schema import (
    AllyTreaty,
    AlmanacEntry,
    Battle,
    Building,
    Campaign,
    Chapter,
    CityTimeline,
    CivDefinition,
    ColonyFoundation,
    Dialogue,
    Dilemma,
    EffectType,
    Era,
    FastiYear,
    Formation,
    Gens,
    Happening,
    HistoricalPerson,
    ItalyRules,
    Magistracy,
    MapResource,
    Monument,
    PackManifest,
    ProvinceGeography,
    ProvinciaDefinition,
    RepublicRules,
    Rules,
    Scenario,
    SeaZone,
    Ship,
    Speaker,
    Symbol,
    Tactic,
    Tale,
    TechNode,
    Terrain,
    Unit,
)
from anachronism.content.schema.rome_society import (  # F1 rome_society (R4)
    Coinage,
    Cult,
    Grain,
    Land,
    Priesthood,
    Prodigy,
    Recruitment,
    Rites,
)


@dataclass
class Registry:
    """Everything read so far. ``origins`` maps (kind, id) to the file that defined it."""

    packs: list[PackManifest] = field(default_factory=list)
    rules: Rules | None = None
    eras: tuple[Era, ...] | None = None
    effect_caps: dict[EffectType, dict[str, int]] | None = None
    terrain: dict[str, Terrain] = field(default_factory=dict)
    resources: dict[str, MapResource] = field(default_factory=dict)
    techs: dict[str, TechNode] = field(default_factory=dict)
    provinces: dict[str, ProvinceGeography] = field(default_factory=dict)
    seas: dict[str, SeaZone] = field(default_factory=dict)
    civs: dict[str, CivDefinition] = field(default_factory=dict)
    scenarios: dict[str, Scenario] = field(default_factory=dict)
    speakers: dict[str, Speaker] = field(default_factory=dict)
    dialogue: dict[str, Dialogue] = field(default_factory=dict)
    happenings: dict[str, Happening] = field(default_factory=dict)
    units: dict[str, Unit] = field(default_factory=dict)
    tales: dict[str, Tale] = field(default_factory=dict)
    dilemmas: dict[str, Dilemma] = field(default_factory=dict)
    ships: dict[str, Ship] = field(default_factory=dict)
    buildings: dict[str, Building] = field(default_factory=dict)
    chapters: dict[str, Chapter] = field(default_factory=dict)
    almanac: dict[str, AlmanacEntry] = field(default_factory=dict)
    tactics: dict[str, Tactic] = field(default_factory=dict)
    formations: dict[str, Formation] = field(default_factory=dict)
    symbols: dict[str, Symbol] = field(default_factory=dict)
    magistracies: dict[str, Magistracy] = field(default_factory=dict)
    gentes: dict[str, Gens] = field(default_factory=dict)
    people: dict[str, HistoricalPerson] = field(default_factory=dict)
    fasti: dict[str, FastiYear] = field(default_factory=dict)
    republic_rules: RepublicRules | None = None
    battles: dict[str, Battle] = field(default_factory=dict)
    monuments: dict[str, Monument] = field(default_factory=dict)
    city_timeline: dict[str, CityTimeline] = field(default_factory=dict)
    # F1 rome_society: religion, land, grain, coinage and the legion's eras (R4)
    priesthoods: dict[str, Priesthood] = field(default_factory=dict)
    prodigies: dict[str, Prodigy] = field(default_factory=dict)
    cults: dict[str, Cult] = field(default_factory=dict)
    rites: Rites | None = None
    land: Land | None = None
    grain: Grain | None = None
    coinage: Coinage | None = None
    recruitment: Recruitment | None = None
    # F1 italy: allies, colonies and provinces (R3)
    italy_rules: ItalyRules | None = None
    treaties: dict[str, AllyTreaty] = field(default_factory=dict)
    colonies: dict[str, ColonyFoundation] = field(default_factory=dict)
    provinciae: dict[str, ProvinciaDefinition] = field(default_factory=dict)
    campaigns: dict[str, Campaign] = field(default_factory=dict)  # G1 (D-307)
    origins: dict[tuple[str, str], str] = field(default_factory=dict)
    invalid: dict[str, set[str]] = field(default_factory=dict)
    """Ids of items that exist but failed validation (already reported), per kind."""

    def is_unknown(self, kind: str, item_id: str | None) -> bool:
        """True if nothing with this id exists, not even an item that failed validation."""
        items: dict[str, object] = getattr(self, kind)
        return item_id not in items and item_id not in self.invalid.get(kind, set())

    def origin(self, kind: str, item_id: str) -> str:
        """Return the file that defined an item, or ``(unknown)``."""
        return self.origins.get((kind, item_id), "(unknown)")
