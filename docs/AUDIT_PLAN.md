# Audit-Plan: Sortimentserweiterung aus Wettbewerbsdaten (Entwurf)

Ziel: Für das Produktmanagement eine priorisierte Liste, welche Miessler-Artikel/Produktgruppen uns fehlen
und welche davon sich lohnen – bewertet nach **Fahrzeugdaten** und **Kundendaten**.

## Datengrundlage

| Baustein | Quelle | Stand |
|---|---|---|
| Wettbewerbssortiment | `data/miessler/_gesamt/` (Kompressor, Ventilblock, Federbein) | vorhanden, 2 846 Artikel |
| Eigenes Sortiment + OE/Cross | FFELD_TECDOC `dmm.Article`, `dmm.ArticleReference` (`NumberNorm`) | vorhanden (DMM_Migration) |
| Fahrzeugbestand / Relevanz | FFELD_TECDOC `ref.Vehicle`, `ref.VehicleKBA`, `ref.LinkingTarget`, `dmm.Linkage` | vorhanden; KBA-Zulassungszahlen klären |
| Kundennachfrage | SAP B1: Verkäufe, Angebote, Anfragen je OE-Nummer / Fahrzeug | **noch zu liefern** (Export, nur lesend) |

## Ablauf

1. **Laden** – `sql/40_research_schema.sql` (einmalig, nach Freigabe), dann `sql/41_research_laden.sql` mit `@scan = '_gesamt'`.
2. **Abdeckung** – `sql/42_abgleich_miessler.sql`: je Miessler-Artikel `abgedeckt` oder `LÜCKE – Kandidat`
   (Treffer über `NumberNorm` in `dmm.ArticleReference`, eigene `SupplierNo` eintragen).
3. **Fahrzeugbewertung** – Lücken über OE-Nummer → `dmm.Linkage` anderer Hersteller → Fahrzeuge (KType)
   → Fahrzeugalter, Anzahl Typen, ggf. KBA-Bestand. Wo kein OE-Treffer: Miessler-Fahrzeugtext (`article_linkage.csv`) grob nach Marke/Baureihe/Baujahr.
4. **Kundenbewertung** – Lücken-OE-Nummern gegen SAP-Verkäufe/Anfragen/Angebote der letzten 24 Monate:
   Anzahl Kunden, Menge, Umsatz, Anfragen ohne Lieferung („verlorene Nachfrage“).
5. **Score & Bericht** – je Produktgruppe (Produktart × Marke × Baureihe):
   Anzahl Lücken, Fahrzeugrelevanz, Kundennachfrage, Wettbewerbspreis, „Neu im Sortiment“ bei Miessler (Trend).
   Ergebnis: Excel/Bericht für das Produktmanagement mit Top-Kandidaten und Begründung.

## Offene Punkte für den Lauf
- Eigene TecDoc-`SupplierNo`: **5362** (PROD, 276 = TEST) – in `42` eingetragen. Achtung: `dmm.*` enthält nur eigene Artikel, OE → Fahrzeug für Lücken kommt aus den Miessler-Fahrzeugtexten.
- Isolation: Schema `research` in FFELD_TECDOC (Rechte vorhanden, ein Löschskript) – empfohlen; separate DB nur bei dauerhaftem Research.
- Laden: SqlBulkCopy von PC15 statt BULK INSERT (Serverrecht fehlt voraussichtlich).
- Ausführlicher Plan (Russisch) im claude.ai-Projekt PIM: `claude/Sortiment_Audit_Plan.md`.
- SAP-B1-Export (Kunden × OE-Nummer/Artikel × Menge/Umsatz, Anfragen/Angebote) – Format abstimmen.
- Quelle für Fahrzeugbestand (KBA-Zahlen in `ref.VehicleKBA` vorhanden? sonst nur Typanzahl/Baujahr).
