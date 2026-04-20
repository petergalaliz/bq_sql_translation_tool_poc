#!/usr/bin/env python3
"""
Dummy data generator for the D-07 SQL Translator PoC.

Generates INSERT statements for all source tables, scaled by a configurable
factor. Output is valid BigQuery SQL written to stdout (or --out file).

Usage:
    python3 generate.py --scale minimal > seed_all.sql
    python3 generate.py --scale medium --seed 42 > seed_all.sql
    python3 generate.py --scale realistic --out seed_all.sql

Scales:
    minimal    — 5–10 rows per table, DE/FR locales only, no nulls (default)
    medium     — 50–100 rows per table, adds NULL values, multi-MDT, edge cases
    realistic  — 500–1000 rows per table, full locale coverage, missing translations

Add new scales by editing SCALES dict below.
"""
import argparse
import random
import sys
from datetime import datetime, timedelta

# Scale configuration — edit freely
SCALES = {
    'minimal': {
        'locales':     2,   # how many locales (DE, FR, ...)
        'countries':   5,   # how many countries in CODCTR
        'addresses':   10,  # address/person/location rows
        'businesstypes': 8, # VBI_D_BUSINESS_TYPE rows
        'vats':        4,   # VAT rows
        'salesreps':   5,   # VBI_D_USER_SALESREP_ASS rows
        'stockmoves':  10,  # MATPRDACC rows
        'captions':    20,  # CODCAPTION rows (small cross-product)
        'null_rate':   0.0, # probability of NULL in nullable fields
    },
    'medium': {
        'locales':     3,
        'countries':   30,
        'addresses':   100,
        'businesstypes': 20,
        'vats':        15,
        'salesreps':   50,
        'stockmoves':  100,
        'captions':    150,
        'null_rate':   0.1,
    },
    'realistic': {
        'locales':     5,
        'countries':   200,
        'addresses':   1000,
        'businesstypes': 50,
        'vats':        40,
        'salesreps':   200,
        'stockmoves':  1000,
        'captions':    800,
        'null_rate':   0.15,
    },
}

LOCALES = [('LCL_DE', 'DE'), ('LCL_FR', 'FR'), ('LCL_EN', 'EN'), ('LCL_IT', 'IT'), ('LCL_RM', 'RM')]
COUNTRIES_SAMPLE = [
    ('CTR_CH', 'CH', 'CHE'), ('CTR_DE', 'DE', 'DEU'), ('CTR_FR', 'FR', 'FRA'),
    ('CTR_IT', 'IT', 'ITA'), ('CTR_AT', 'AT', 'AUT'), ('CTR_LI', 'LI', 'LIE'),
]
CITIES = ['Bern', 'Zürich', 'Basel', 'Lausanne', 'Sursee', 'Luzern', 'Winterthur',
          'Genève', 'Fribourg', 'St. Gallen', 'Biel', 'Thun']
FIRSTNAMES = ['Hans', 'Peter', 'Urs', 'Markus', 'Thomas', 'Anna', 'Maria', 'Ursula',
              'Marcel', 'Jean', 'Pierre', 'Sophie', 'Serena', 'André']
LASTNAMES = ['Müller', 'Meier', 'Schmid', 'Weber', 'Keller', 'Huber', 'Frei',
             'Rochat', 'Walder', 'Marfurt', 'Geisseler']
QSP_TYPES = ['SALES', 'PURCHASE', 'STOCK', 'QUOTE', 'SERVICE']


def maybe_null(value, null_rate, rng):
    """Randomly return NULL for a value."""
    if null_rate > 0 and rng.random() < null_rate:
        return None
    return value


def sql_str(v):
    """Format a Python value as a BQ SQL literal."""
    if v is None:
        return 'NULL'
    if isinstance(v, str):
        escaped = v.replace("'", "''")
        return f"'{escaped}'"
    if isinstance(v, (int, float)):
        return str(v)
    if isinstance(v, datetime):
        return f"DATETIME '{v.strftime('%Y-%m-%d %H:%M:%S')}'"
    return f"'{str(v)}'"


def row(*values):
    """Format a row tuple for VALUES clause."""
    return '(' + ', '.join(sql_str(v) for v in values) + ')'


def insert_stmt(table, columns, rows, project='peter-gal-sandbox', dataset='d07_poc'):
    """Build a multi-row INSERT statement."""
    if not rows:
        return ''
    col_list = ', '.join(f'`{c}`' for c in columns)
    out = [f"INSERT INTO `{project}.{dataset}.{table}` ({col_list}) VALUES"]
    out.append(',\n'.join('  ' + r for r in rows))
    out.append(';')
    return '\n'.join(out) + '\n'


def generate_baslcl(cfg, rng):
    n = min(cfg['locales'], len(LOCALES))
    rows = [row(lcl_id, code, f'Locale {code}') for lcl_id, code in LOCALES[:n]]
    return insert_stmt('BPA_BASLCL', ['LCL#', 'LLCLOCALE_PLACEHOLDER', 'LCLDESCRIPTION'], rows)\
        .replace('LLCLOCALE_PLACEHOLDER', 'LCLLOCALE')


def generate_codctr(cfg, rng):
    n = min(cfg['countries'], len(COUNTRIES_SAMPLE))
    src = COUNTRIES_SAMPLE[:n]
    # If scale asks for more, extend with generated
    while len(src) < cfg['countries']:
        i = len(src)
        src.append((f'CTR_X{i:03d}', f'X{i%26}', f'X{i%26:03d}'))
    rows = [row(cid, code, iso) for cid, code, iso in src]
    return insert_stmt('BPA_CODCTR', ['CTR#', 'CTRCODE', 'CTRISOCODE'], rows)


def generate_objobjtrl(cfg, rng, obj_refs):
    """Translations for any OBJ# referenced. obj_refs is list of (obj_id, base_text)."""
    n_locales = min(cfg['locales'], len(LOCALES))
    loc_ids = [lcl for lcl, _ in LOCALES[:n_locales]]
    rows = []
    for obj_id, base_text in obj_refs:
        for lcl_id, lcl_code in LOCALES[:n_locales]:
            text = maybe_null(f'{base_text} ({lcl_code})', cfg['null_rate'], rng)
            rows.append(row(obj_id, lcl_id, text))
    return insert_stmt('BPA_OBJOBJTRL', ['OBJTRLOBJ#', 'OBJTRLLCL#', 'OBJTRLIDENT'], rows)


def generate_codcaption(cfg, rng):
    """Populate captions for QSP flags (used by Dim_BusinessType)."""
    # Dim_BusinessType queries CapCod_Table='QSTQSPCODE' and CapCod_Field=each flag
    flags = ['QSPISOFFER', 'QSPISORDER', 'QSPISSETUPORDER', 'QSPISDELIVERY',
             'QSPISINVOICE', 'QSPISCREDITNOTE', 'QSPISINTERNALORDER',
             'QSPISPREPAYMENT', 'QSPISCONTRACT', 'QSPISPROJECT',
             'QSPISREQUEST', 'QSPISIMPORT', 'QSPISSIMULATION']
    # Also QSPTYPE caption for each type
    rows = []
    n_locales = min(cfg['locales'], len(LOCALES))
    for lcl_id, lcl_code in LOCALES[:n_locales]:
        # flag captions
        for flag in flags:
            desc = maybe_null(f'Caption {flag} ({lcl_code})', cfg['null_rate'], rng)
            rows.append(row('QSTQSPCODE', flag, 'Y', lcl_code, desc))
        # QSPTYPE captions
        for qsp_type in QSP_TYPES:
            desc = maybe_null(f'Type {qsp_type} ({lcl_code})', cfg['null_rate'], rng)
            rows.append(row('ITS$QSP', 'QSPTYPE', qsp_type, lcl_code, desc))
    # Trim to scale if over
    if len(rows) > cfg['captions'] * 3:  # allow some breathing room
        rows = rows[:cfg['captions'] * 3]
    cols = ['CapCod_Table', 'CapCod_Field', 'CapCod_Value', 'CapCod_Lng', 'CapCod_Desc']
    return insert_stmt('BPA_CODCAPTION', cols, rows)


def generate_matprdacc(cfg, rng):
    base = datetime(2024, 1, 1, 8, 0, 0)
    rows = []
    for i in range(cfg['stockmoves']):
        ts = base + timedelta(hours=i * 3, minutes=rng.randint(0, 59))
        rows.append(row(f'PACC{i:06d}', ts))
    return insert_stmt('BPA_MATPRDACC', ['PRDACC#', 'PRDACCMOVDATETIME'], rows)


def generate_businesstypes(cfg, rng):
    rows = []
    obj_trl_refs = []
    for i in range(cfg['businesstypes']):
        grp_id = f'QGRP{i:04d}'
        # One flag set to 'Y', others 'N'
        flags = ['N'] * 13
        flags[i % 13] = 'Y'
        qsp_type = rng.choice(QSP_TYPES)
        qsp_code = f'QSP{i:03d}'
        qsp_trl = f'Business Type {i}'
        grp_code = f'GRP{i:03d}'
        grp_trl = f'Group {i}'
        qtyval = rng.choice([1, 2])
        factor = 1 if qtyval == 1 else -1
        rows.append(row(
            grp_id, f'MBA01', f'QSP{i:03d}',
            qsp_type,
            *flags,
            qsp_code, qsp_trl, grp_code, grp_trl,
            qtyval, factor, '9999'
        ))
        obj_trl_refs.append((grp_id, grp_trl))
    cols = [
        'QSTQSPGRP#', 'QSTQSPGRPMDT#', 'QSP#', 'QSTQSPGRP_QSPTYPE',
        'QSTQSPGRP_QSPISOFFER', 'QSTQSPGRP_QSPISORDER', 'QSTQSPGRP_QSPISSETUPORDER',
        'QSTQSPGRP_QSPISDELIVERY', 'QSTQSPGRP_QSPISINVOICE', 'QSTQSPGRP_QSPISCREDITNOTE',
        'QSTQSPGRP_QSPISINTERNALORDER', 'QSTQSPGRP_QSPISPREPAYMENT',
        'QSTQSPGRP_QSPISCONTRACT', 'QSTQSPGRP_QSPISPROJECT', 'QSTQSPGRP_QSPISREQUEST',
        'QSTQSPGRP_QSPISIMPORT', 'QSTQSPGRP_QSPISSIMULATION',
        'QSTQSPGRP_QSPCODE', 'QSTQSPGRP_QSPOBJTRANSLATION_DE',
        'QSTQSPGRPCODE', 'QSTQSPGRPOBJTRANSLATION_DE',
        'QSTQSPGRP_QSPQTYVAL', 'QSTQSPGRP_QSPFACTOR', 'MBAIDENTIFICATION'
    ]
    return insert_stmt('BPA_VBI_D_BUSINESS_TYPE', cols, rows), obj_trl_refs


def generate_vats(cfg, rng):
    rows = []
    vat_refs = []
    for i in range(cfg['vats']):
        vid = f'VAT{i:03d}'
        code = f'V{i:02d}'
        de = f'Mehrwertsteuer {i}'
        fr = f'TVA {i}'
        rows.append(row(vid, code, de, fr))
        vat_refs.append((vid, de))
    return insert_stmt('BPA_VBI_D_VAT_PFB',
                       ['VAT#', 'VATCODE', 'VATOBJTRANSLATION_DE', 'VATOBJTRANSLATION_FR'],
                       rows), vat_refs


def generate_salesreps(cfg, rng):
    rows = []
    for i in range(cfg['salesreps']):
        rows.append(row(f'USR{i:04d}', f'CUS{i:05d}', f'PLT{i%5:02d}'))
    return insert_stmt('BPA_VBI_D_USER_SALESREP_ASS_PFB',
                       ['USR#', 'ORGFNCASSOBJ#', 'PLT#'], rows)


def generate_addresses(cfg, rng):
    """Generate ADRADR, ADRPER, ADRADRLOC, and VBI_D_ADDRESS consistently linked."""
    out = []
    adr_rows, per_rows, loc_rows, vbi_rows = [], [], [], []
    n_countries = min(cfg['countries'], len(COUNTRIES_SAMPLE))
    countries = COUNTRIES_SAMPLE[:n_countries]

    for i in range(cfg['addresses']):
        adr = f'ADR{i:05d}'
        per = f'PER{i:05d}'
        loc = f'LOC{i:05d}'
        ctr_id, ctr_code, ctr_iso = countries[i % len(countries)]
        fname = rng.choice(FIRSTNAMES)
        lname = rng.choice(LASTNAMES)
        city = rng.choice(CITIES)

        adr_rows.append(row(
            adr, 'MBA01', per, loc,
            maybe_null(f'{lname}, {fname}', cfg['null_rate'], rng),
            f'ADR{i:06d}'
        ))
        per_rows.append(row(
            per, lname, fname,
            maybe_null(f'c/o addn', cfg['null_rate'], rng),
            'Herr' if i % 2 == 0 else 'Frau',
            f'PID{i:06d}', f'{i:08d}',
            None, 'STANDARD', f'M{i:04d}'
        ))
        loc_rows.append(row(
            loc, ctr_id,
            f'{lname} {fname}',
            f'{rng.randint(1000, 9999)}', city,
            f'{rng.choice(["Hauptstraße", "Bahnhofweg", "Allee"])} {rng.randint(1, 99)}',
            maybe_null(f'Bldg {i%10}', cfg['null_rate'], rng),
            maybe_null(f'POB {i}', cfg['null_rate'], rng),
            f'Line1-{i}',
            maybe_null(f'Line2-{i}', cfg['null_rate'], rng),
            None, f'{i:04d}'
        ))
        vbi_rows.append(row(
            adr, per, loc, ctr_id,
            f'{lname}, {fname}', f'ADR{i:06d}',
            lname, fname,
            f'{rng.randint(1000, 9999)}', city,
            f'Hauptstraße {rng.randint(1, 99)}',
            ctr_code, ctr_iso
        ))

    out.append(insert_stmt('BPA_ADRADR',
        ['ADR#', 'ADRMDT#', 'ADRPER#', 'ADRADRLOC#', 'ADRIDENTIFICATION', 'ADRNUMBER'],
        adr_rows))
    out.append(insert_stmt('BPA_ADRPER',
        ['PER#', 'PERNAME', 'PERFIRSTNAME', 'PERADDNAME', 'PERTITLE',
         'PERIDENTIFICATION', 'PERNUMBER', 'PERCOMMENT', 'PERMEMBERTYPE', 'PERMEMBERNUMBER'],
        per_rows))
    out.append(insert_stmt('BPA_ADRADRLOC',
        ['ADRLOC#', 'ADRLOCCTR#', 'ADRLOCIDENTIFICATION', 'ADRLOCZIPCODE',
         'ADRLOCCITY', 'ADRLOCSTREET', 'ADRLOCBUILDING', 'ADRLOCPOSTOFFICEBOX',
         'ADRLOCLINE1', 'ADRLOCLINE2', 'ADRLOCLINE3', 'ADRLOCLOCNUMBER'],
        loc_rows))
    out.append(insert_stmt('BPA_VBI_D_ADDRESS',
        ['ADR#', 'PER#', 'ADRLOC#', 'CTR#', 'ADRIDENTIFICATION', 'ADRNUMBER',
         'PERNAME', 'PERFIRSTNAME', 'ADRLOCZIPCODE', 'ADRLOCCITY', 'ADRLOCSTREET',
         'CTRCODE', 'CTRISOCODE'],
        vbi_rows))
    return '\n'.join(out)


def generate_objobjtxt_stub(cfg, rng):
    """Minimal stub — Dim_Address joins OBJ$OBJTXT but we keep it small."""
    rows = [row(f'OBJ{i:05d}', 'LCL_DE', f'Text for obj {i}') for i in range(5)]
    return insert_stmt('BPA_OBJOBJTXT', ['OBJTXTOBJ#', 'OBJTXTLCL#', 'OBJTXTTEXT'], rows)


def generate_minor_stubs(cfg, rng):
    """Empty stubs for tables referenced only in commented code."""
    out = [
        "-- Stubs for tables referenced only in commented-out legacy code.\n"
        "-- Left empty; the Translator output should compile without row data.\n"
    ]
    return '\n'.join(out)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--scale', choices=list(SCALES.keys()), default='minimal')
    parser.add_argument('--seed', type=int, default=42, help='RNG seed')
    parser.add_argument('--out', default=None, help='Output file (default: stdout)')
    args = parser.parse_args()

    cfg = SCALES[args.scale]
    rng = random.Random(args.seed)

    parts = []
    parts.append(f"-- Dummy seed data — scale: {args.scale} — seed: {args.seed}\n"
                 f"-- Generated {datetime.now().isoformat(timespec='seconds')}\n"
                 f"-- Target: peter-gal-sandbox.d07_poc\n")

    # Order matters: base tables before tables that reference them
    parts.append('-- BASLCL — locales')
    parts.append(generate_baslcl(cfg, rng))

    parts.append('-- CODCTR — countries')
    parts.append(generate_codctr(cfg, rng))

    parts.append('-- MATPRDACC — stock moves')
    parts.append(generate_matprdacc(cfg, rng))

    parts.append('-- VBI_D_BUSINESS_TYPE + collect OBJ# refs for OBJOBJTRL')
    bt_stmt, bt_refs = generate_businesstypes(cfg, rng)
    parts.append(bt_stmt)

    parts.append('-- VBI_D_VAT_PFB + collect VAT# refs')
    vat_stmt, vat_refs = generate_vats(cfg, rng)
    parts.append(vat_stmt)

    parts.append('-- VBI_D_USER_SALESREP_ASS_PFB')
    parts.append(generate_salesreps(cfg, rng))

    parts.append('-- Addresses (ADRADR, ADRPER, ADRADRLOC, VBI_D_ADDRESS)')
    parts.append(generate_addresses(cfg, rng))

    parts.append('-- OBJOBJTXT stub')
    parts.append(generate_objobjtxt_stub(cfg, rng))

    parts.append('-- OBJOBJTRL — translations (for VBI_D_BUSINESS_TYPE OBJ#s)')
    parts.append(generate_objobjtrl(cfg, rng, bt_refs))

    parts.append('-- CODCAPTION — caption lookup for Dim_BusinessType')
    parts.append(generate_codcaption(cfg, rng))

    parts.append(generate_minor_stubs(cfg, rng))

    output = '\n'.join(parts)
    if args.out:
        with open(args.out, 'w') as f:
            f.write(output)
        print(f"Wrote seed data to {args.out}", file=sys.stderr)
    else:
        print(output)


if __name__ == '__main__':
    main()
