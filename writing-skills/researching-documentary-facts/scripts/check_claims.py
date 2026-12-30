#!/usr/bin/env python3
"""Check a documentary's claims.csv, and optionally open every link in it.

Usage: check_claims.py [FOLDER | claims.csv] [--links]
       check_claims.py --new FOLDER        start empty claims.csv and rights.csv

--links opens each web address and looks for the logged passage on the page (web pages, and PDFs on a Mac).
ERROR   must be fixed, or the row marked unverified.
REVIEW  needs a decision by reading the source.
Exit status is 1 when there is any ERROR. Standard library only. It never edits claims.csv.
"""
import argparse, csv, html, os, re, subprocess, sys, tempfile, unicodedata, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import quote, urlsplit

COLS = ['id','part','claim','type','source_1','link_1','place_1','kind_1','passage_1','source_2','link_2','place_2','passage_2',
        'independent','confidence','allowed_wording','opened_on','checked_by_person']
RIGHTS = ['image_id','what_it_shows','holder','licence','proof_link','credit_line','people_shown','ai_made','thumbnail_use_ok','checked_on']
TYPES = {'date','number','quote','cause','description','attribution','first-or-only','death','accusation'}
RISKY = {'quote','cause','first-or-only','death','accusation'}
KINDS = {'primary','official','secondary'}
CONF = {'settled','probable','disputed','single-source','unknown','unverified'}
NOT_SOURCES = r'(^|\.)(wikipedia\.org|wikiwand\.com|britannica\.com|fandom\.com|quora\.com|reddit\.com|youtube\.com|youtu\.be|chatgpt\.com|openai\.com|perplexity\.ai|gemini\.google\.com|claude\.ai|grokipedia\.com|brainyquote\.com|goodreads\.com)$'
JXA = 'ObjC.import("Quartz");function run(a){var d=$.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(a[0]));if(d.isNil())return"";var s=d.string;return s.isNil()?"":ObjC.unwrap(s)}'

def norm(s):
    s = unicodedata.normalize('NFKD', html.unescape(s)); s = ''.join(c for c in s if not unicodedata.combining(c))
    s = re.sub(r'(\w)-\s*\n\s*(\w)', r'\1\2', s)
    return ' '.join(re.findall(r'[a-z0-9]+', s.lower().replace('’', '').replace("'", '')))

def fetch(url):
    """-> (state, note, normalised text or None). state: ok, dead, blocked"""
    u = quote(url.split('#')[0], safe="%/:=&?~+!$,;'@()*[]")
    req = urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0 (compatible; link-check)', 'Accept': '*/*'})
    for attempt in (0, 1):
        try:
            with urllib.request.urlopen(req, timeout=20) as r:
                data = r.read(25_000_000); kind = r.headers.get('Content-Type', '')
            break
        except urllib.error.HTTPError as e:
            if e.code in (404, 410): return 'dead', f'page not found ({e.code})', None
            if e.code < 500 or attempt: return 'blocked', f'the site refused an automated visit ({e.code})', None
        except Exception as e:
            if attempt:
                why = str(getattr(e, 'reason', e))
                return ('dead', 'no such site', None) if 'nodename' in why or 'Name or service' in why else ('blocked', f'did not open: {why[:70]}', None)
    if data[:5] == b'%PDF-':
        if sys.platform != 'darwin': return 'ok', 'PDF: search it by hand', None
        with tempfile.NamedTemporaryFile(suffix='.pdf') as f:
            f.write(data); f.flush()
            try: t = subprocess.run(['osascript', '-l', 'JavaScript', '-e', JXA, f.name], capture_output=True, text=True, timeout=90).stdout
            except subprocess.TimeoutExpired: t = ''
        return ('ok', 'PDF', norm(t)) if len(t) > 200 else ('ok', 'PDF without searchable text: read it by hand', None)
    if 'text' not in kind and 'html' not in kind and 'xml' not in kind and 'json' not in kind: return 'ok', f'cannot search this file type ({kind[:30]})', None
    m = re.search(r'charset=([\w-]+)', kind); t = data.decode(m[1] if m else 'utf-8', 'replace')
    t = re.sub(r'(?is)<(script|style|noscript)\b.*?</\1>', ' ', t); t = norm(re.sub(r'<[^>]+>', ' ', t))
    return 'ok', 'page' if len(t) > 300 else 'page has almost no text: open it by hand', t if len(t) > 300 else None

def found(passage, text):
    """1.0 = every piece is on the page word for word. Pieces are separated by ... in the passage."""
    pieces = [norm(p) for p in re.split(r'\.\.\.|…|\[.*?\]', passage)]; pieces = [p for p in pieces if p]
    if not pieces: return 0
    if all(f' {p} ' in f' {text} ' for p in pieces): return 1.0
    w = ' '.join(pieces).split(); n = min(4, len(w)); g = [' '.join(w[i:i+n]) for i in range(len(w)-n+1)]
    return min(.99, sum(x in text for x in g)/len(g))

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('path', nargs='?', default='.'); ap.add_argument('--links', action='store_true'); ap.add_argument('--new', action='store_true')
    a = ap.parse_args()
    if a.new:
        os.makedirs(a.path, exist_ok=True)
        for f, c in (('claims.csv', COLS), ('rights.csv', RIGHTS)):
            p = os.path.join(a.path, f)
            if os.path.exists(p): print('kept existing', p); continue
            with open(p, 'w', newline='', encoding='utf-8') as h: csv.writer(h).writerow(c)
            print('made', p)
        return
    p = a.path
    if os.path.isdir(p): p = next((x for x in (os.path.join(p, 'claims.csv'), os.path.join(p, 'research', 'claims.csv')) if os.path.exists(x)), os.path.join(p, 'claims.csv'))
    if not os.path.exists(p): sys.exit(f'No such file: {p}')
    with open(p, newline='', encoding='utf-8-sig') as h:
        r = csv.DictReader(h); head = r.fieldnames or []; rows = [{k: (v or '').strip() if not isinstance(v, list) else v for k, v in x.items()} for x in r]
    miss = [c for c in COLS if c not in head]
    if miss: sys.exit(f'claims.csv is missing these columns: {", ".join(miss)}')
    err, rev, person, seen = [], [], [], set()
    if not rows: err.append(('-', 'no claims logged'))
    for n, x in enumerate(rows, 2):
        i = x['id'] or f'line {n}'; c = x['confidence']; t = x['type']; live = c not in ('unverified', 'unknown')
        if None in x: err.append((i, 'too many cells: put quotation marks round text that contains commas'))
        if not x['id']: err.append((i, 'no id'))
        elif x['id'] in seen: err.append((i, 'id used twice'))
        seen.add(x['id'])
        if not x['claim']: err.append((i, 'no claim'))
        if c not in CONF: err.append((i, f'confidence "{c}" is not one of: {", ".join(sorted(CONF))}')); continue
        if t not in TYPES: err.append((i, f'type "{t}" is not one of: {", ".join(sorted(TYPES))}'))
        for s in ('1', '2'):
            host = (urlsplit(x[f'link_{s}']).hostname or '')
            if re.search(NOT_SOURCES, host): err.append((i, f'{host} is a lead, not a source: follow it to the original'))
            if x[f'link_{s}'] and not re.match(r'https?://', x[f'link_{s}']) and not os.path.exists(os.path.join(os.path.dirname(os.path.abspath(p)), x[f'link_{s}'])): err.append((i, f'link_{s} is neither a web address nor a file here'))
        if live:
            for f in ('source_1', 'link_1', 'place_1', 'passage_1', 'opened_on', 'allowed_wording'):
                if not x[f]: err.append((i, f'{f} is empty: fill it from the opened source, or mark the row unverified'))
            if x['kind_1'] not in KINDS: err.append((i, f'kind_1 must be one of: {", ".join(sorted(KINDS))}'))
            two = bool(x['source_2'] and x['passage_2'] and x['independent'].lower() == 'yes')
            for s in ('1', '2'):
                if x[f'passage_{s}'] and len(norm(x[f'passage_{s}']).split()) < 4: rev.append((i, f'passage_{s} is too short to prove anything: copy a few more words'))
            if x['source_2'] and not x['passage_2']: rev.append((i, 'source_2 has no passage, so it does not count yet'))
            if x['link_1'] and x['link_1'] == x['link_2']: err.append((i, 'both sources are the same page'))
            if c == 'settled' and not (two or x['kind_1'] == 'official' or (t == 'attribution' and x['kind_1'] == 'primary')): err.append((i, 'settled needs a second independent source with a passage, an official inquiry, or, for an attribution, the document itself'))
            if t in RISKY and not two and c not in ('single-source', 'disputed'): (err if c == 'settled' and x['kind_1'] != 'official' else rev).append((i, f'a {t} claim with one source: find another, or mark it single-source and attribute it aloud'))
            if c == 'single-source' and not re.search(r'(?i)accord|says|said|account|writes|wrote|claim|report|tells|record|chronicle|legend', x['allowed_wording']): rev.append((i, 'single-source wording should name who says so'))
            if c == 'probable' and not re.search(r'(?i)likely|probab|conclud|suggest|may|might|appear|seem|think|believe|about|around|perhaps', x['allowed_wording']): rev.append((i, 'probable wording sounds certain'))
            if t in RISKY and x['checked_by_person'].lower() != 'yes': person.append(i)
    print(f'{p}\n{len(rows)} claims: ' + ', '.join(f'{sum(x["confidence"] == c for x in rows)} {c}' for c in ('settled','probable','disputed','single-source','unknown','unverified') if any(x['confidence'] == c for x in rows)))

    if a.links:
        jobs = {}
        for x in rows:
            for s in ('1', '2'):
                if re.match(r'https?://', x[f'link_{s}']): jobs.setdefault(x[f'link_{s}'].split('#')[0], []).append((x, s))
        with ThreadPoolExecutor(8) as ex: got = dict(zip(jobs, ex.map(fetch, jobs)))
        exact = near = 0
        for u, uses in jobs.items():
            state, note, text = got[u]
            for x, s in uses:
                i = x['id']; q = x[f'passage_{s}']
                if state == 'dead': err.append((i, f'link_{s} {note}: {u}'))
                elif state == 'blocked': rev.append((i, f'link_{s} {note}. Open it by hand: {u}'))
                elif text is None: rev.append((i, f'link_{s} opened, but {note}'))
                elif q:
                    f = found(q, text)
                    if f == 1: exact += 1
                    elif f >= .6: near += 1; rev.append((i, f'passage_{s} is close but not word for word on the page'))
                    else: err.append((i, f'passage_{s} was not found at {u}'))
        print(f'{len(jobs)} links: {sum(g[0]=="ok" for g in got.values())} opened, {sum(g[0]=="dead" for g in got.values())} dead, {sum(g[0]=="blocked" for g in got.values())} need opening by hand. Passages: {exact} exact, {near} close.')
    rp = os.path.join(os.path.dirname(p), 'rights.csv')
    if os.path.exists(rp):
        with open(rp, newline='', encoding='utf-8-sig') as h:
            for n, x in enumerate(csv.DictReader(h), 2):
                e = [k for k in ('what_it_shows','holder','licence','proof_link','credit_line','thumbnail_use_ok','checked_on') if not (x.get(k) or '').strip()]
                if e: rev.append((x.get('image_id') or f'rights line {n}', 'rights sheet: empty ' + ', '.join(e)))
    for name, L in (('ERRORS', err), ('REVIEW', rev)):
        print(f'\n{name}: {len(L)}'); [print(f'  {i}: {m}') for i, m in L]
    if person: print('\nA person still has to open the sources for: ' + ', '.join(person))
    print('\nA passage on the page does not prove the claim. Read whether it really supports it.' if a.links else '\nLinks were not opened. Add --links before handing over.')
    sys.exit(1 if err else 0)

if __name__ == '__main__': main()
