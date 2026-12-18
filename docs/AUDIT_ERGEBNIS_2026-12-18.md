# Audit-Lauf 18.12.2026 (live auf FFELD_TECDOC, PC15)

Ergebnis: `results/2026-12-18/Sortiment_Audit_Miessler_2026-12-18.xlsx` (Blätter: Übersicht, Diagramme (Abdeckung je GenArt/Marke), Top-Gruppen (Lücken), Lücken, Prüfen (ähnlich), Reaktivieren, Abgedeckt, Alle Artikel).

## Ablauf
1. Schema `research` in FFELD_TECDOC (keine neue DB; Entfernen: `sql/99_research_entfernen.sql`).
2. Miessler `_gesamt` per `tools/pc15/Load-Miessler.ps1` (SqlBulkCopy, Login claude_tecdoc) → `research.Mi*`.
3. Leserechte SAP (`sql/02_…_SA.sql`, als sa): Rechnungen/Gutschriften, SAP-OE/XREF, Artikelstamm, Kundengruppe.
4. Abgleich je Miessler-Artikel:
   - OE/Cross: `NumberNorm` (≥ 6 Zeichen, mit Ziffer) in `dmm.ArticleReference` (5362) **mit Produktgruppen-Prüfung** (`research.GroupMap`: Miessler-Produktart ↔ GenArt).
   - 2. Kanal: SAP OE1–20/XREF (`research.SapRef`), nur aktive SAP-Artikel gleicher Gruppe.
   - Name/Fahrzeug: Marke + Baureihenkennung (W221, 4H2, L405 …) aus Miessler-Titel/Fahrzeugliste gegen unsere TecDoc-Modellreihen (`dmm.vw_LinkagePC`), Kennung nur „stark“, wenn in ≤ 4 Modellreihen der Marke.
5. Nachfrage 24 Monate (18.12.2024–18.12.2026): Rechnungen − Gutschriften, ohne Stornos; je Modellreihe und Produktgruppe Kunden/Umsatz (nur Luftfederungs-Gruppen).
6. Score 0–100 (Nachfrage 50, Fahrzeug 20, Markt 30) – Details im Blatt „Übersicht“.

## Ergebnis
| Status | Artikel |
|---|---:|
| 1 vorhanden (OE) | 2 046 |
| 1b vorhanden (SAP-OE/XREF, nicht in TecDoc) | 36 |
| 2 vorhanden, bei uns ausgelaufen (13/14) | 13 |
| 3 ähnlich vorhanden – prüfen | 256 |
| 4 Lücke – Zubehör zum gleichen OE vorhanden | 133 |
| 5 Lücke – Fahrzeug bei uns im Sortiment | 207 |
| 6 Lücke – Fahrzeug neu für uns | 155 |

SAP-Basis: 4 043 verkaufte Artikel, 132 Kunden, ≈ 4,12 Mio. € in 24 Monaten.

## Grenzen
- Miessler-Preis = Endkunde brutto, unser VK01 = Händler netto → nur Relation.
- Fahrzeugzuordnung bei Modellen ohne Kennung (z. B. nur „Sprinter“) unsicher; Status 3 manuell prüfen.
- Nur 3 Miessler-Filter (Kompressor, Ventilblock, Federbein) – Luftfedern/Stoßdämpfer/Sensoren nur soweit dort enthalten.
- SQL-Definitionen der Audit-Objekte liegen im Schema `research` (Views `vw_MiStatus`, `vw_OeMatch`, `vw_SapOeMatch`, `vw_Export_*`, Tabellen `MiAudit`, `ModelSales`, `SapSales24` …).

## Ergänzung 18.12.2026
- Je Artikel die ersten 5 OE-/Referenznummern in Miessler-Reihenfolge (`OE 1`–`OE 5`) für die Übernahme in die DB.
- `Preis Händler geschätzt` = Miessler-Preis / 2 (Formel, Annahme laut Vorgabe).
- Blatt „Diagramme“: Abdeckung je Produktgruppe/GenArt und je Fahrzeugmarke (Top 15).
