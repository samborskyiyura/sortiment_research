# sortiment_research

Wettbewerber-Sortimente sammeln und gegen die eigene TecDoc-Datenbank **FFELD_TECDOC** ([DMM_Migration](https://github.com/samborskyiyura/DMM_Migration)) abgleichen.
Ergebnis soll ein Audit für das Produktmanagement sein: Welche Artikel/Produktgruppen hat der Wettbewerb, die wir nicht haben – und welche lohnen sich.

## Inhalt

| Pfad | Zweck |
|---|---|
| `raw/miessler/` | Original-Exporte (Excel) aus dem Miessler Katalog-Scanner (Chrome-Erweiterung) |
| `data/miessler/<scan>/` | Aufbereitete CSV je Scan im Aufbau von FFELD_TECDOC (siehe `docs/DATENMODELL.md`) |
| `data/scans.csv` | Übersicht aller importierten Scans |
| `tools/import_miessler_xlsx.py` | Excel → CSV |
| `tools/build_gesamt.py` | Alle Scans → `data/miessler/_gesamt/` |
| `sql/40_research_schema.sql` | Schema `research` (Entwurf, nicht ausgeführt) |
| `sql/41_research_laden.sql` | CSV eines Scans in `research.*` laden (Entwurf) |
| `sql/42_abgleich_miessler.sql` | Abgleich über `NumberNorm`: abgedeckt / Lücke (nur lesend, Entwurf) |

## Stand

| Scan | Filter | Artikel | Referenzen | Fahrzeuge |
|---|---|---|---|---|
| 2026-12-17 | Kompressor | 1 038 | 17 198 | 5 156 |
| 2026-12-17 | Ventilblock | 78 | 845 | 551 |
| 2026-12-17 | Federbein | 1 732 | 50 452 | 5 821 |
| **_gesamt** | alle Scans, je Artikel jüngster Stand | **2 846** | **68 471** | **11 526** |

`data/miessler/_gesamt/` ist die Grundlage für den Abgleich (`tools/build_gesamt.py` nach jedem Import ausführen).
Audit-Ablauf: `docs/AUDIT_PLAN.md`.

## Neuen Scan aufnehmen

1. Im Scanner exportieren, Excel nach `raw/miessler/` legen (Dateiname mit Datum und Filter).
2. `pip install openpyxl` und `python3 tools/import_miessler_xlsx.py raw/miessler/<datei>.xlsx`
3. `python3 tools/build_gesamt.py`
4. `data/` und `raw/` committen.

## Regeln
- Nur lesender Zugriff auf FFELD_TECDOC (`ref`, `dmm`, `compat`). Das Schema `research` wird erst nach Freigabe angelegt.
- Keine Zugangsdaten im Repo.
