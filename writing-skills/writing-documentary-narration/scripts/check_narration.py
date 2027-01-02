#!/usr/bin/env python3
"""Check a Lumenarrate narration.txt and say.txt before the voice is recorded.

Usage: check_narration.py [FOLDER | narration.txt] [--part N] [--minutes M] [--wpm W] [--phrases FILE]

ERROR   breaks the format or would be misread. Fix it.
REVIEW  a judgement call. Read the line, then keep it or change it.
Exit status is 1 when there is any ERROR. Standard library only; changes no files.
"""
import argparse, os, re, sys

YEAR = r'(?<![\d,.])\b(1[5-9]\d\d|20\d\d)\b(?!,\d|\.\d)'          # the figures Lumenarrate reads as years
YEAR_WORDS = r'(?i)\b(in|by|since|from|until|to|of|and|or|before|after|early|late|around|during|between|year|january|february|march|april|may|june|july|august|september|october|november|december)\W+$'
SHORT = r'\b(Dr|Mr|Mrs|Ms|St|Prof|Gen|Col|Lt|Capt|Sgt|Rev|Gov|Jr|Sr|vs|No|Mt|c|ca|e\.g|i\.e|approx)\.'
SYMBOLS = '%&/°*_#[]{}()<>|\\=+^$£€@•→…'
STRENGTH = r'(?i)\b(proved|proves|undoubtedly|certainly|definitely|obviously|clearly|the first(?! of )|the only|never before|the most|because|caused)\b'

def split(p):
    """Same sentence rule as Lumenarrate, so the p/k numbers match `lumen.py list`."""
    return re.split(r'(?:(?<=[.?!])|(?<=[.?!]"))\s+(?=["A-Z0-9])', p)

def words(s): return re.findall(r"[^\W_][\w'’\-]*", s)

def load_say(path):
    out = []
    if os.path.exists(path):
        for n, l in enumerate(open(path, encoding='utf-8').read().split('\n'), 1):
            if '=' in l and not l.startswith('#'):
                a, b = l.split('=', 1); out.append((n, a.strip(), b.strip()))
    return out

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('path', nargs='?', default='.'); ap.add_argument('--part', type=int)
    ap.add_argument('--minutes', type=float, help='target length'); ap.add_argument('--wpm', type=int, default=160)
    ap.add_argument('--names', action='store_true', help='also list names with no entry in say.txt')
    ap.add_argument('--phrases', default=os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'references', 'phrases-to-cut.md'))
    a = ap.parse_args()
    nar = os.path.join(a.path, 'narration.txt') if os.path.isdir(a.path) else a.path
    if not os.path.exists(nar): sys.exit(f'No such file: {nar}')
    say = load_say(os.path.join(os.path.dirname(os.path.abspath(nar)), 'say.txt'))
    raw = open(nar, encoding='utf-8').read()
    errors, review, unused, claims, names = [], [], [], {}, {}
    phrases = []
    if os.path.exists(a.phrases):
        phrases = [m.group(1).lower().replace('’', "'") for m in re.finditer(r'^- "(.+?)"', open(a.phrases, encoding='utf-8').read(), re.M)]

    # --- structure ---
    parts, cur, expect = [], None, 1
    for n, line in enumerate(raw.split('\n'), 1):
        if not line.strip(): continue
        if line.startswith('#'):
            m = re.fullmatch(r'# Part (\d+)\. (\S.*)', line.rstrip())
            if not m: errors.append((n, 'heading', 'must be exactly "# Part N. Title"', line)); continue
            if int(m[1]) != expect: errors.append((n, 'heading', f'expected Part {expect}', line))
            expect = int(m[1]) + 1; cur = [int(m[1]), m[2], [], n]; parts.append(cur); continue
        if cur is None: errors.append((n, 'structure', 'text before the first heading is never read', line)); continue
        cur[2].append((n, line.strip()))
        if '\t' in line: errors.append((n, 'format', 'tab character', line))
        if re.match(r'\s*([-*•]|\d+[.)])\s', line): errors.append((n, 'format', 'bullet or list marker', line))
    if not parts: errors.append((0, 'structure', 'no "# Part N. Title" heading found', ''))
    for p in parts:
        if not p[2]: errors.append((p[3], 'structure', f'Part {p[0]} has no narration', p[1]))
    chosen = [p for p in parts if a.part in (None, p[0])]
    if a.part is not None and not chosen: sys.exit(f'There is no Part {a.part}.')

    # --- pronunciation list ---
    body = '\n'.join(t for p in parts for _, t in p[2])
    seen = {}
    for i, (n, src, dst) in enumerate(say):
        if not src or not dst: errors.append((n, 'say.txt', 'empty side', f'{src} = {dst}')); continue
        if src in seen: errors.append((n, 'say.txt', f'repeats line {seen[src]}', src))
        seen.setdefault(src, n)
        for n2, s2, _ in say[i+1:]:
            result = s2
            for _, x, y in say:
                if x: result = result.replace(x, y)
            want = s2
            for _, x, y in sorted(say, key=lambda e: -len(e[1])):
                if x and x in want: want = want.replace(x, y); break
            if src != s2 and src in s2 and s2 in body and result != want: errors.append((n, 'say.txt', f'"{src}" must come after the longer "{s2}" (line {n2})', src))
        t = body
        for _, x, y in say[:i]:
            if x: t = t.replace(x, y)
        if src not in t:
            if src.lower() in t.lower(): review.append((n, 'say.txt', 'never applies: capital letters differ from narration.txt', src))
            else: unused.append(src)
        else:
            inner = {m.group() for m in re.finditer(r'\w*' + re.escape(src) + r'\w*', t)} - {src, src + 's'}
            if inner: review.append((n, 'say.txt inside a word', 'also changes: ' + ', '.join(sorted(inner)[:4]), src))

    def spoken(s):
        for _, x, y in say:
            if x: s = s.replace(x, y)
        return s

    # --- sentences ---
    rows, total, n_sent, long25 = [], 0, 0, 0
    for num, title, paras, _ in chosen:
        w = 0; lens = []; starts = []
        for pi, (n, text) in enumerate(paras):
            say_text = spoken(text)
            for ch in sorted(set(text) & set(SYMBOLS)): errors.append((n, 'symbol', f'"{ch}" has no reliable spoken form', text))
            for m in re.finditer('~', text):
                if not re.search(r'\b[A-Z]\.$', text[:m.start()]): errors.append((n, 'symbol', '"~" is only for initials such as J.~Robert', text))
            if re.search('[“”]', text): errors.append((n, 'format', 'curly quotation marks: use straight ones, which Lumenarrate removes before speech', text))
            for m in re.finditer(r"(?<![.?!\"] )(?<!^)(?<!\")\b[A-Z][a-zà-ÿ]{2,}\b", text):
                if not any(m.group() in x for _, x, _ in say): names.setdefault(m.group(), n)
            if re.search(r'https?:|www\.', text): errors.append((n, 'format', 'link', text))
            if re.search('[\U0001F000-\U0001FAFF\u2600-\u27BF]', text): errors.append((n, 'format', 'emoji', text))
            for m in re.finditer(SHORT, say_text):
                if m.group() != 'No.' or re.match(r'\s*\d', say_text[m.end():]):
                    errors.append((n, 'short form', f'write "{m.group()}" in full: the full stop can end the sentence', text))
            if re.search(r'\b[A-Z]\. (?=[A-Z])', text): errors.append((n, 'initials', 'join initials with ~, as in J.~Robert', text))
            left = say_text
            for m in re.finditer(YEAR, say_text):
                before = say_text[:m.start()]
                after = say_text[m.end():]; opens = not before.strip() or re.search(r'[.?!]"?\s+$', before)
                as_year = re.match(r'(?i)\s+(was|is|had|has|saw|began|brought|ended|started|would|came|turned|marked|changed|and|to|or)\b', after) if opens else re.search(YEAR_WORDS, before)
                if not as_year and not re.match(r'[,.?!;:]|\s*$', after):
                    review.append((n, 'year or number', f'{m.group()} will be read as a year', text))
            left = re.sub(YEAR, '', left)
            for m in re.finditer(r'\d[\d,.:]*\d|\d', left):
                (review if m.group().isdigit() and int(m.group()) < 100 else errors).append((n, 'figure', f'write "{m.group()}" in words, or add an entry to say.txt', text))
            numbers = 0
            for k, s in enumerate(split(text)):
                L = len(words(s)); lens.append(L); w += L; n_sent += 1
                at = f'{num}: {pi}/{k}'
                if L > 25: long25 += 1; review.append((n, 'long sentence', f'{L} words, sentence {at}', s))
                nums = len(re.findall(r'(?i)\b(?:hundred|thousand|million|billion|trillion|percent|per cent)\b|\b\d[\d,:]*', s))
                numbers += nums
                if nums > 2: review.append((n, 'dense numbers', f'{nums} number words in sentence {at}', s))
                first = ' '.join(x.lower() for x in words(s)[:2]); starts.append((first, n, s))
                low = s.lower().replace('’', "'")
                for ph in phrases:
                    if re.search(r'\b' + re.escape(ph) + r'\b', low): review.append((n, 'stock phrase', f'"{ph}"', s))
                for m in re.finditer(STRENGTH, s): claims.setdefault(m.group().lower(), []).append(n)
            if numbers > 3: review.append((n, 'dense paragraph', f'{numbers} number words in paragraph {num}: {pi}', text))
        for i in range(len(starts) - 2):
            if starts[i][0] and starts[i][0].split()[0] not in ('the', 'a', 'an') and starts[i][0].split()[0] == starts[i+1][0].split(' ')[0] == starts[i+2][0].split(' ')[0]:
                if i == 0 or starts[i-1][0].split(' ')[0] != starts[i][0].split(' ')[0]:
                    review.append((starts[i][1], 'same openings', f'three sentences in a row start with "{starts[i][0].split()[0]}"', starts[i][2]))
        for i in range(len(lens) - 3):
            if max(lens[i:i+4]) - min(lens[i:i+4]) <= 1 and lens[i] > 5 and (i == 0 or abs(lens[i-1] - lens[i]) > 1):
                review.append((starts[i][1], 'flat rhythm', 'four sentences in a row have the same length', starts[i][2]))
        rows.append((num, title, w, len(lens), w / max(1, len(lens)), max(lens or [0]))); total += w

    # --- the first 30 seconds of the film ---
    if chosen and chosen[0][0] == 1 and chosen[0][2]:
        n0 = chosen[0][2][0][0]; S = [s for _, x in chosen[0][2] for s in split(x)]; w = 0; head = []
        for s in S:
            if w >= 80: break
            head.append(s); w += len(words(s))
        h = ' '.join(head)
        month = '(january|february|march|april|may|june|july|august|september|october|november|december)'
        if re.match(rf'(?i)(it (is|was) )?(in|on|by)?\s*(the\s+)?((early|late|spring|summer|autumn|winter|morning|evening|night)\s+(of|in)\s+)?([a-z\-]+\s+(of\s+)?)?({month}\b|(1[0-9]|20)\d\d\b)', S[0]): review.append((n0, 'opening', 'opens on a date. Open on one person or object in one moment', S[0]))
        if re.search(r'(?i)press conference|(today|in this (video|film|episode)),? (we|i)\b|^(welcome|hello|hi)\b|since the dawn|for (centuries|thousands of years)', h): review.append((n0, 'opening', 'announcement or background in the first 30 seconds', h))
        if '?' not in h: review.append((n0, 'opening', 'no question in about the first 80 words. Ask it, or make sure the puzzle is unmistakable', h))
    # --- report ---
    def show(name, items):
        print(f'\n{name}: {len(items)}')
        for n, kind, msg, text in sorted(items, key=lambda x: (x[1], x[0])):
            text = text if len(text) <= 110 else text[:107] + '...'
            print(f'  line {n:<4} {kind}: {msg}\n            {text}')
    print(f'{nar}\n\n{"Part":<6}{"Words":>6}{"Sent.":>7}{"Avg":>6}{"Max":>5}  Title')
    for num, title, w, k, av, mx in rows: print(f'{num:<6}{w:>6}{k:>7}{av:>6.1f}{mx:>5}  {title}')
    print(f'{"Total":<6}{total:>6}{n_sent:>7}{total/max(1,n_sent):>6.1f}{max([r[5] for r in rows] or [0]):>5}  {long25} sentences over 25 words')
    print('Minutes, pauses included: ' + ', '.join(f'{total/x:.1f} at {x} wpm' for x in (140, 150, 160, 170)))
    if a.minutes:
        want = a.minutes * a.wpm; diff = 100 * (total - want) / want
        print(f'Target {a.minutes:g} min at {a.wpm} wpm = {want:.0f} words. This is {diff:+.0f}%.')
        if abs(diff) > 5: review.append((0, 'length', f'{diff:+.0f}% from the target', ''))
    show('ERRORS', errors); show('REVIEW', review)
    if claims:
        print('\nCompare with the claim log (line numbers):')
        for k, v in sorted(claims.items()): print(f'  {k}: ' + ', '.join(map(str, v)))
    if unused: print(f'\nsay.txt entries not used here: {len(unused)} (normal when episodes share one list): ' + ', '.join(unused[:8]) + (' ...' if len(unused) > 8 else ''))
    if a.names: print('\nNames without a say.txt entry. Listen to each one:\n  ' + ', '.join(sorted(names)))
    print('\nThis checks format and style only. It cannot tell whether a fact is true.')
    sys.exit(1 if errors else 0)

if __name__ == '__main__': main()
