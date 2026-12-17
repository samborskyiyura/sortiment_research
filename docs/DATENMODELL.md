# Datenmodell Sortiment-Research

Ziel: Wettbewerberartikel so ablegen, dass sie 1:1 gegen FFELD_TECDOC (Repo `DMM_Migration`) abgeglichen werden können.
Schlüssel für den Abgleich ist `NumberNorm` – dieselbe Regel wie `dmm.ArticleReference.NumberNorm`:
`UPPER`, ohne Leerzeichen, `-`, `.`, `/` (z. B. `7P0-698-007-E` → `7P0698007E`).

| CSV (data/<quelle>/<scan>/) | SQL (Entwurf `research.*`) | Entspricht in FFELD_TECDOC | Inhalt |
|---|---|---|---|
| `article.csv` | `research.Article` | `dmm.Article` | Artikel, Titel, Produktart (→ später GenArt), Zustand (`IsRemanufactured`), Hersteller, Preis, Verfügbarkeit, Kategoriepfad, URL |
| `article_reference.csv` | `research.ArticleReference` | `dmm.ArticleReference` | OE-/Cross-Nummern, `Number` + `NumberNorm`; `RefClass` leer (Miessler unterscheidet OE/Cross nicht) |
| `article_linkage.csv` | `research.ArticleLinkage` | `dmm.Linkage` | Fahrzeugzuordnung als Text (keine KType-Nummern), Marke und Baujahr grob ausgelesen |
| `article_criterion.csv` | `research.ArticleCriterion` | `dmm.ArticleCriterion` | Einbauposition, Varianten, weitere Merkmale als Klartext |
| `scan.csv`, `data/scans.csv` | `research.Scan` | – | Datum, Filter, Mengen je Scan |

## Hinweise
- `ArticleNo` ist die Miessler-Artikelnummer (bis 40 Zeichen; DMM erlaubt 22 – Abgleich läuft über Referenzen, nicht über ArticleNo).
- 83 Referenznummern sind länger als 22 Zeichen und finden in DMM keinen Treffer (Spalte dort `nvarchar(22)`).
- Fahrzeugtexte kommen aus Miesslers „Fahrzeugmodelle“, der Produktbeschreibung oder dem Kategoriepfad (`LinkSource`).
- Mehrere Scans liegen nebeneinander (`ScanId` = Datum + Filter), dadurch sind Zeitvergleiche möglich.
