#!/usr/bin/env python3
"""Miessler-Export (Excel aus dem Miessler Katalog-Scanner) -> CSV im Format von FFELD_TECDOC (dmm.*).

Aufruf:
    python3 tools/import_miessler_xlsx.py raw/miessler/<datei>.xlsx

Erzeugt data/miessler/<scan>/ mit:
    article.csv            ~ dmm.Article (+ Shop-Felder)
    article_reference.csv  ~ dmm.ArticleReference (Number, NumberNorm wie in FFELD_TECDOC)
    article_linkage.csv    ~ dmm.Linkage, aber als Fahrzeugtext (Miessler liefert keine KType-Nummern)
    article_criterion.csv  ~ dmm.ArticleCriterion als Klartext (Einbauposition, Varianten, Merkmale)
    scan.csv               Metadaten des Scans (Filter, Datum, Anzahl)
und trägt den Scan in data/scans.csv ein.
"""
import csv, re, sys, hashlib
from pathlib import Path
import openpyxl

SOURCE = 'MIESSLER'
ROOT = Path(__file__).resolve().parent.parent


def norm(number: str) -> str:
    """Wie FFELD_TECDOC dmm.ArticleReference.NumberNorm: UPPER, ohne Leerzeichen - . /"""
    s = (number or '').upper()
    for ch in (' ', '-', '.', '/'):
        s = s.replace(ch, '')
    return s


def slug(s: str) -> str:
    s = (s or 'alle').lower().replace('ä', 'ae').replace('ö', 'oe').replace('ü', 'ue').replace('ß', 'ss')
    return re.sub(r'[^a-z0-9]+', '-', s).strip('-') or 'alle'


def rows_of(ws):
    it = ws.iter_rows(values_only=True)
    head = [h for h in next(it)]
    for r in it:
        if r and any(v is not None for v in r):
            yield dict(zip(head, r))


def s(v):
    return '' if v is None else str(v).strip()


def main(xlsx: str):
    wb = openpyxl.load_workbook(xlsx, read_only=True, data_only=True)
    info = {s(r['Kennzahl']): s(r['Wert']) for r in rows_of(wb['Übersicht'])}
    scan_at = info.get('Letzter vollständiger Scan') or info.get('Erstellt', '')
    filt = info.get('Filter beim Export', 'alle')
    scan_id = f"{scan_at[:10]}_{slug(filt)}"
    out = ROOT / 'data' / 'miessler' / scan_id
    out.mkdir(parents=True, exist_ok=True)

    products = list(rows_of(wb['Produkte']))
    art_rows, ref_rows, veh_rows, crit_rows = [], [], [], []
    seen_ref = set()

    for p in products:
        art = s(p['Artikelnummer'])
        if not art:
            continue
        zustand = s(p['Artikelzustand'])
        reman = 1 if re.search(r'generalüberholt|wiederaufbereitet|aufbereitet|refurb', zustand + ' ' + s(p['Produktname']), re.I) else 0
        art_rows.append({
            'Source': SOURCE, 'ArticleNo': art, 'ShopId': s(p['Shop-ID']),
            'Title': s(p['Produktname']), 'ProductTypeText': s(p['Produktart']), 'CategoryText': s(p['Kategorie']),
            'CategoryPath': s(p['Kategoriepfad']), 'VehicleMake': s(p['Marke']), 'VehicleModel': s(p['Modell']), 'VehicleSeries': s(p['Baureihe']),
            'ConditionText': zustand, 'IsRemanufactured': reman,
            'Manufacturer': s(p['Hersteller']), 'Origin': s(p['Herkunft']),
            'Price': s(p['Preis']), 'PriceFromTo': s(p['Preis ab/bis']), 'Currency': s(p['Währung']),
            'Availability': s(p['Verfügbarkeit']), 'DeliveryTime': s(p['Lieferzeit']),
            'IsNewInShop': 1 if s(p['Neu im Sortiment (Shop)']) == 'ja' else 0, 'ScanStatus': s(p['Status']),
            'FirstSeen': s(p['Erstmals gesehen']), 'SitemapLastmod': s(p['Sitemap-Änderung']), 'DetailsLoaded': s(p['Details geladen']),
            'RefCount': s(p['Anzahl Referenzen']), 'VehicleCount': s(p['Anzahl Fahrzeuge']),
            'Url': s(p['URL']), 'ScanId': scan_id,
        })
        crit = [('Einbauposition', p['Einbauposition']), ('Varianten', p['Varianten']), ('Hinweise', p['Hinweise'])]
        for part in s(p['Weitere Merkmale']).split(' ; '):
            if ':' in part:
                k, v = part.split(':', 1)
                crit.append((k.strip(), v.strip()))
        for i, (k, v) in enumerate(crit, 1):
            if s(v):
                crit_rows.append({'Source': SOURCE, 'ArticleNo': art, 'SortNo': i, 'CriterionText': k, 'ValueText': s(v), 'ScanId': scan_id})

    # Referenzen und Fahrzeuge aus den Detailblättern (vollständiger als die Sammelspalten)
    sort = {}
    for r in rows_of(wb['Referenzen']):
        art, num = s(r['Artikelnummer']), s(r['Referenznummer'])
        key = (art, norm(num))
        if not art or not num or key in seen_ref:
            continue
        seen_ref.add(key)
        sort[art] = sort.get(art, 0) + 1
        ref_rows.append({
            'ReferenceId': hashlib.md5(f'{SOURCE}|{art}|{norm(num)}'.encode()).hexdigest(),
            'Source': SOURCE, 'ArticleNo': art, 'RefClass': '',  # Miessler trennt OE/Cross nicht
            'Number': num, 'NumberNorm': norm(num), 'SortNo': sort[art], 'RefSource': s(r['Quelle']), 'ScanId': scan_id,
        })
    vsort = {}
    for r in rows_of(wb['Fahrzeuge']):
        art, veh = s(r['Artikelnummer']), s(r['Fahrzeug'])
        if not art or not veh:
            continue
        vsort[art] = vsort.get(art, 0) + 1
        m = re.search(r'((?:19|20)\d{2}|\d{2}\.(?:19|20)\d{2})\s*[-–]\s*((?:19|20)\d{2}|\d{2}\.(?:19|20)\d{2})?|((?:19|20)\d{2})\+', veh)
        veh_rows.append({
            'Source': SOURCE, 'ArticleNo': art, 'SequenceNo': vsort[art], 'VehicleText': veh,
            'MakeGuess': veh.split(' ')[0], 'YearFromText': (m.group(1) or m.group(3) or '') if m else '',
            'YearToText': (m.group(2) or '') if m else '', 'LinkSource': s(r['Quelle']), 'ScanId': scan_id,
        })

    def write(name, rows):
        if not rows:
            return
        with open(out / name, 'w', newline='', encoding='utf-8') as f:
            w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
            w.writeheader(); w.writerows(rows)

    write('article.csv', art_rows)
    write('article_reference.csv', ref_rows)
    write('article_linkage.csv', veh_rows)
    write('article_criterion.csv', crit_rows)
    meta = [{'ScanId': scan_id, 'Source': SOURCE, 'ScanAt': scan_at, 'ExportAt': info.get('Erstellt', ''), 'Filter': filt,
             'Articles': len(art_rows), 'References': len(ref_rows), 'Linkages': len(veh_rows),
             'NewInShop': sum(r['IsNewInShop'] for r in art_rows), 'RawFile': Path(xlsx).name}]
    write('scan.csv', meta)

    idx = ROOT / 'data' / 'scans.csv'
    old = [r for r in csv.DictReader(open(idx, encoding='utf-8'))] if idx.exists() else []
    old = [r for r in old if r['ScanId'] != scan_id] + [{k: str(v) for k, v in meta[0].items()}]
    with open(idx, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=list(meta[0].keys())); w.writeheader(); w.writerows(old)
    print(f'{scan_id}: {len(art_rows)} Artikel, {len(ref_rows)} Referenzen, {len(veh_rows)} Fahrzeuge, {len(crit_rows)} Merkmale -> {out}')


if __name__ == '__main__':
    main(sys.argv[1])
