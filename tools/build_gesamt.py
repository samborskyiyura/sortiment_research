#!/usr/bin/env python3
"""Alle Miessler-Scans zu einem Gesamtbestand data/miessler/_gesamt/ zusammenführen.
Pro Artikel gilt der jüngste Scan (nach ScanAt); Referenzen/Fahrzeuge/Merkmale kommen aus demselben Scan.
Aufruf: python3 tools/build_gesamt.py"""
import csv
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
base = ROOT / 'data' / 'miessler'
scans = {r['ScanId']: r for r in csv.DictReader(open(ROOT / 'data' / 'scans.csv', encoding='utf-8')) if r['Source'] == 'MIESSLER'}
order = sorted(scans, key=lambda s: (scans[s]['ScanAt'], s))
best = {}
for sid in order:
    for r in csv.DictReader(open(base / sid / 'article.csv', encoding='utf-8')):
        best[r['ArticleNo']] = sid            # spätere Scans überschreiben
out = base / '_gesamt'; out.mkdir(exist_ok=True)
counts = {}
for name in ('article.csv', 'article_reference.csv', 'article_linkage.csv', 'article_criterion.csv'):
    rows, fields = [], None
    for sid in order:
        p = base / sid / name
        if not p.exists():
            continue
        rd = csv.DictReader(open(p, encoding='utf-8'))
        fields = fields or rd.fieldnames
        rows += [r for r in rd if best.get(r['ArticleNo']) == sid]
    with open(out / name, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator='\n'); w.writeheader(); w.writerows(rows)
    counts[name] = len(rows)
with open(out / 'scan.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f, lineterminator='\n')
    w.writerow(['ScanId', 'Source', 'Scans', 'Articles', 'References', 'Linkages'])
    w.writerow(['_gesamt', 'MIESSLER', ' + '.join(order), counts['article.csv'], counts['article_reference.csv'], counts['article_linkage.csv']])
print('Gesamt:', counts, 'aus', order)
