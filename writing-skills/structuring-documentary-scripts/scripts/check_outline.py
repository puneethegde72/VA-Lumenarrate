#!/usr/bin/env python3
"""Check a documentary outline.md and packaging.md against claims.csv.

Usage: check_outline.py FILM_FOLDER

ERROR   breaks the hand-over to narration. Fix it.
REVIEW  a judgement call.
Exit status is 1 when there is any ERROR. Standard library only; changes no files.
"""
import csv, os, re, sys
SMALL = set('the a an of to in on and or is it was were for at by with that this how why what who when did do does part his her their its he she they be been as from not no'.split())
def words(s): return [w for w in re.findall(r"[a-z0-9]+", s.lower().replace("'", '').replace('’', '')) if w not in SMALL]
def find(base, *names): return next((os.path.join(base, n) for n in names if os.path.exists(os.path.join(base, n))), None)
def field(t, name):
    m = re.search(rf'^[ \t]*{re.escape(name)}[^:\n]*:[ \t]*(.*)$', t, re.M | re.I); return m[1].strip() if m else ''
def blank(s): return not s or re.fullmatch(r'[\[_\s.\]]*|\[[^\]]*\]|_+', s) is not None
def ids(s): return re.findall(r'\bC\d+[a-z]?\b', s)

def main():
    if len(sys.argv) != 2 or sys.argv[1] in ('-h', '--help'): sys.exit(__doc__)
    base = sys.argv[1]; err, rev = [], []
    o = find(base, 'structure/outline.md', 'outline.md'); k = find(base, 'structure/packaging.md', 'packaging.md'); c = find(base, 'research/claims.csv', 'claims.csv')
    if not o: sys.exit(f'No outline.md in {base}')
    conf = {}
    if c:
        with open(c, newline='', encoding='utf-8-sig') as h: conf = {r['id'].strip(): (r['confidence'] or '').strip() for r in csv.DictReader(h) if r.get('id')}
        if not conf: err.append('claims.csv is empty, so no fact is supported yet')
    else: rev.append('no claims.csv found, so no fact could be checked')
    def claims(where, text, spoken=True):
        for i in ids(text):
            if c and i not in conf: err.append(f'{where}: {i} is not in claims.csv')
            elif spoken and conf.get(i) == 'unverified': err.append(f'{where}: {i} is unverified, so it cannot be used')
            elif conf.get(i) == 'unknown': rev.append(f'{where}: {i} is unknown. Use it only as something not known')
    t = re.sub(r'<!--.*?-->', '', open(o, encoding='utf-8').read(), flags=re.S)
    pieces = re.split(r'^## (Part \d+\. .*)$', t, flags=re.M); head = pieces[0]
    if blank(field(head, 'Idea')): rev.append('outline: "Idea" is empty. Which of the five ideas is this, and why would a stranger choose it?')
    for f in ('Story sentence', 'Driving question', 'Final answer', 'Last image', 'Story type', 'How this differs', 'Our argument', 'Original elements', 'Total words'):
        if blank(field(head, f)): err.append(f'outline: "{f}" is empty')
    if field(head, 'Argument approved').lower().rstrip('.') != 'yes': rev.append('outline: the user has not approved the argument yet')
    total = int((re.findall(r'\d+', field(head, 'Total words').replace(',', '')) or [0])[0]); got = 0; used = set(); titles = []
    if len(pieces) < 7: err.append('outline: fewer than three parts found. Headings must be "## Part N. Title"')
    tones = []
    for n, (h, body) in enumerate(zip(pieces[1::2], pieces[2::2]), 1):
        num = int(re.match(r'Part (\d+)', h)[1]); body = re.split(r'^## ', body, flags=re.M)[0]; titles.append(h.split('. ', 1)[1])
        if num != n: err.append(f'outline: expected Part {n}, found "{h}"')
        for f in ("Viewer's question", 'Situation', 'Partial answer', 'On screen'):
            if blank(field(body, f)): err.append(f'Part {num}: "{f}" is empty')
        if n > 1 and n < len(pieces)//2 and blank(field(body, 'Complication')): rev.append(f'Part {num}: no complication, so nothing pushes back')
        cl = field(body, 'Claims'); used |= set(ids(cl)); claims(f'Part {num}', body)
        if not ids(cl): rev.append(f'Part {num}: no claim ids')
        w = re.search(r'\d+', field(body, 'Target words').replace(',', '')); got += int(w[0]) if w else 0
        if not w: err.append(f'Part {num}: no target words')
        tones.append(field(body, 'Tone').lower())
    for i in range(len(tones)-3):
        if tones[i] and len(set(tones[i:i+4])) == 1: rev.append(f'Parts {i+1} to {i+4} all have the tone "{tones[i]}"')
    if total and got and abs(got-total) > total*.05: rev.append(f'parts add up to {got} words, but the total is {total}')
    if re.search(r'\band then\b', t, re.I): rev.append('"and then" appears: check whether a real "but" or "therefore" joins those beats')
    q = field(head, 'Driving question'); claims('outline head', head)
    print(f'{o}\n{len(titles)} parts, {got} words: about {got/160:.0f} min at 160 words per minute, {got/140:.0f} at 140')
    if len(pieces) > 2 and re.match(r'(?i)(in|on)\s+(the\s+)?([a-z\-]+\s+(of\s+)?)?(january|february|march|april|may|june|july|august|september|october|november|december|\d{3,4})\b', field(pieces[2], 'Situation')): rev.append('Part 1 opens on a date. Open on one person or object in one moment')
    if conf:
        spare = [i for i, v in conf.items() if v not in ('unverified', 'unknown') and i not in used]
        if spare: print('Claims not used: ' + ', '.join(spare[:20]) + (' ...' if len(spare) > 20 else ''))
    if k:
        p = re.sub(r'<!--.*?-->', '', open(k, encoding='utf-8').read(), flags=re.S); chosen = field(p, 'Chosen title'); chosen = re.split(r'\s{2,}Claims:', chosen)[0].strip()
        if blank(chosen): err.append('packaging: no chosen title')
        else:
            if len(chosen) > 100: err.append(f'packaging: title has {len(chosen)} characters; YouTube allows 100')
            elif len(chosen) > 60: rev.append(f'packaging: title has {len(chosen)} characters, so the end may be cut off on small screens')
            if q and not set(words(chosen)) & set(words(q)): rev.append('packaging: the title and the driving question share no main word')
            if re.match(r'(?i)\s*(part|episode|ep\.?)\s*\d', chosen): rev.append('packaging: put the series and part number last')
            elif re.search(r'(?i)\b(part|episode|ep\.?)\s*(\d+|one|two|three|four|five)\b', chosen): rev.append('packaging: the title carries a part number. A stranger may skip it: put it in the description')
            if re.search(r'(?i)\b(the (full |complete |whole )?(story|history) of|all about|an introduction to|explained)\b', chosen) and '?' not in chosen: rev.append('packaging: the title names a subject. Can it ask one question or make one claim?')
            if re.search(r'(?i)\b(burn(ed|t)? alive|gruesome|horrific|brutal)\b', chosen): rev.append('packaging: shocking words in the title. If real people died, say it plainly')
        tc = field(p, 'Title claims')
        if not ids(tc) and not blank(chosen): rev.append('packaging: list the claim ids behind the title')
        claims('title', tc); con = re.split(r'^## (Concept \d.*)$', p, flags=re.M); types, subj = [], []
        for h, b in zip(con[1::2], con[2::2]):
            for f in ('Type', 'Picture shows', 'Where in the film', 'What the words add'):
                if blank(field(b, f)): err.append(f'{h}: "{f}" is empty')
            on = field(b, 'Words on image'); w = re.findall(r"[\w'’,]+", on); types.append((re.search(r'\d+', field(b, 'Type')) or [''])[0]); subj.append(field(b, 'Picture shows').lower())
            if not re.fullmatch(r'(?i)none\.?|0', on):
                if len(w) > 4: rev.append(f'{h}: {len(w)} words on the image')
                if words(on) and set(words(on)) <= set(words(chosen)): rev.append(f'{h}: the image repeats the title and adds nothing')
            claims(h, b)
        if len(types) != 3: err.append(f'packaging: {len(types)} thumbnail concepts, not 3')
        if len(types) > 1 and len(set(types)) == 1 and len(set(subj)) < len(subj): rev.append('packaging: the concepts are the same idea. Change the concept, not the colour')
        if re.search(r'(?i)\b\d+(\.\d+)?\s*%\s*(ctr|click)|\b(will|should) (get|go viral|boost|rank)|expected (ctr|click|views)', p): err.append('packaging: remove the performance prediction. Nothing supports one')
    else: rev.append('no packaging.md yet')
    for name, L in (('ERRORS', err), ('REVIEW', rev)):
        print(f'\n{name}: {len(L)}'); [print('  ' + m) for m in L]
    print('\nThis checks completeness and facts used. It cannot tell whether the story is good.'); sys.exit(1 if err else 0)
if __name__ == '__main__': main()
