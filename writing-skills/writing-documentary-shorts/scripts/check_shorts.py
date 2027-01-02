#!/usr/bin/env python3
"""Check documentary Shorts and Reels scripts before they are recorded.

Usage: check_shorts.py SHORTS_FOLDER [--source FILM_narration.txt ...] [--wpm 190]

SHORTS_FOLDER holds narration.txt (each "# Part N. Title" is one Short) and, if made, shorts_plan.md.
--source lists the finished film script(s). Names and numbers that are not in them are reported.
ERROR   breaks a platform limit or the hand-over. Fix it.
REVIEW  a judgement call.
Exit status is 1 when there is any ERROR. Standard library only; changes no files.
"""
import argparse, os, re, sys
SMALL = set('the a an of to in on and or is it its was were for at by with that this how why what who when did do does his her their he she they be been as from not no but so then one'.split())
NUM = set('two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty thirty forty fifty sixty seventy eighty ninety hundred thousand million billion trillion half quarter dozen'.split())
def split(p): return re.split(r'(?:(?<=[.?!])|(?<=[.?!]"))\s+(?=["A-Z0-9])', p)
def words(s): return re.findall(r"[^\W_][\w'’\-]*", s)
def key(s): return [w for w in re.findall(r'[a-z0-9]+', s.lower().replace("'", '').replace('’', '')) if w not in SMALL]
def parts(path):
    out, cur = [], None
    for l in open(path, encoding='utf-8').read().split('\n'):
        m = re.fullmatch(r'# Part (\d+)\. (\S.*)', l.rstrip())
        if m: cur = (int(m[1]), m[2], []); out.append(cur)
        elif l.strip() and cur and not l.startswith('#'): cur[2].append(l.strip())
    return out
def field(t, name):
    m = re.search(rf'^[ \t]*{re.escape(name)}[ \t]*:[ \t]*(.*)$', t, re.M | re.I); return m[1].strip() if m else ''
def blank(s): return not s or re.fullmatch(r'[_\s.]*|\[[^\]]*\]', s) is not None

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('folder'); ap.add_argument('--source', nargs='+', default=[]); ap.add_argument('--wpm', type=int, default=190); a = ap.parse_args()
    f = os.path.join(a.folder, 'narration.txt')
    if not os.path.exists(f): sys.exit(f'No narration.txt in {a.folder}')
    P = parts(f); err, rev = [], []
    if not P: sys.exit('No "# Part N. Title" headings found')
    src = ''
    for s in a.source:
        if not os.path.exists(s): sys.exit(f'No such source: {s}')
        src += ' ' + ' '.join(' '.join(p[2]) for p in parts(s))
    have = set(re.findall(r"[a-z0-9]+", src.lower().replace("'s", '').replace('’s', '')))
    plan = os.path.join(a.folder, 'shorts_plan.md'); T = open(plan, encoding='utf-8').read() if os.path.exists(plan) else ''
    sec = {int(m[1]): m[2] for m in re.finditer(r'^## Short (\d+)\b[^\n]*\n(.*?)(?=^## |\Z)', T, re.M | re.S)}
    print(f'{f}\n\n{"Short":<7}{"Words":>5}{"Seconds":>9}{"Opening":>9}  Title'); firsts, lasts = {}, {}
    for n, title, paras in P:
        at = f'Short {n}'; body = ' '.join(paras); S = [s for p in paras for s in split(p)]; w = len(words(body)); t = w*60/a.wpm + 1
        if not S: err.append(f'{at}: no narration'); continue
        o = len(words(S[0])); print(f'{n:<7}{w:>5}{t:>9.0f}{o:>9}  {title}')
        if t > 180: err.append(f'{at}: about {t:.0f} seconds. Over 3 minutes it is not a Short')
        elif t > 60: rev.append(f'{at}: about {t:.0f} seconds. Most popular ones stay under 60. Over 1 minute, any active music or footage claim blocks it on YouTube')
        elif w < 25: rev.append(f'{at}: only {w} words. Check that it has a real payoff')
        if o > 14: rev.append(f'{at}: the first sentence has {o} words. Aim for 5 to 12, so it is over in about 3 seconds')
        if re.match(r"(?i)(it|they|he|she|there|these|those|that)\b(?!\s+(is|are|was|were)\s+(a|an|the|one|no)\b)", S[0]): rev.append(f'{at}: the first sentence does not name its subject: "{S[0][:50]}"')
        for x in S[-2:]:
            if re.search(r'(?i)\b(watch|see|find out|check out)\b.{0,40}\b(film|video|documentary|channel)\b|\bfull (film|video|documentary)\b|\bsubscribe\b|\blink (below|in)\b', x): rev.append(f'{at}: ends on a pointer, not on the answer: "{x[:60]}". Use the related video link, and stop on the payoff')
        if re.match(r"(?i)(hi|hey|hello|welcome|today|in this (video|short|reel)|did you know|imagine)\b", S[0]): rev.append(f'{at}: weak opening: "{S[0][:50]}"')
        if re.match(r'(?i)(in|on)\s+(the\s+)?([a-z\-]+\s+of\s+)?(january|february|march|april|may|june|july|august|september|october|november|december|\d{3,4})\b', S[0]): rev.append(f'{at}: opens on a date. Try the strange thing first')
        for x in S:
            if len(words(x)) > 25: rev.append(f'{at}: {len(words(x))}-word sentence: "{x[:60]}..."')
        if not re.search(r"(?i)\b(but|yet|except|instead|until|only|then|still|nobody|no one)\b", ' '.join(S[1:])): rev.append(f'{at}: no turn found after the hook. Where is the surprise?')
        firsts.setdefault(' '.join(key(S[0])[:3]), []).append(n); lasts.setdefault(' '.join(key(S[-1])), []).append(n)
        if src:
            miss = set()
            for p in paras:
                for x in split(p):
                    for i, m in enumerate(re.finditer(r"[A-Za-zÀ-ÿ]+|\d[\d,]*", x)):
                        v = m.group(); lv = v.lower().replace(',', '')
                        if (v[0].isdigit() or lv in NUM or (v[0].isupper() and i > 0 and v != 'I')) and lv not in have and lv.rstrip('s') not in have: miss.add(v)
            if miss: rev.append(f'{at}: not in the source film, so check the facts: {", ".join(sorted(miss))}')
        if T:
            b = sec.get(n)
            if b is None: err.append(f'{at}: no "## Short {n}" section in shorts_plan.md'); continue
            for x in ('From', 'Viewer', 'Question', 'Spoken hook', 'Screen hook', 'Surprise', 'Answer', 'First frame', 'YouTube title', 'Instagram caption', 'AI or rights'):
                if blank(field(b, x)): err.append(f'{at}: "{x}" is empty in the plan')
            sh, tx = field(b, 'Spoken hook'), field(b, 'Screen hook')
            if sh and key(sh) != key(S[0]): err.append(f'{at}: the spoken hook in the plan is not the first sentence of the script')
            if tx and key(tx) and set(key(tx)) <= set(key(S[0])): rev.append(f'{at}: the screen hook only repeats the spoken one')
            if len(words(tx)) > 8: rev.append(f'{at}: the screen hook has {len(words(tx))} words. It must be read at a glance')
            q, nx = set(key(field(b, 'Question'))), set(key(field(b, 'Points to')))
            if q and nx and len(q & nx) >= .8*min(len(q), len(nx)): rev.append(f'{at}: it points to the question it should answer. Answer that one here, and point to a new one')
            an = field(b, 'Answer')
            if re.search(r'(?i)watch|find out|see the (film|video)|full (film|video)', an): err.append(f'{at}: the answer sends people to the film. A Short must give its own answer')
            y = field(b, 'YouTube title')
            if len(y) > 100: err.append(f'{at}: YouTube title has {len(y)} characters; the limit is 100')
            h = len(re.findall(r'#\w', field(b, 'Hashtags')))
            if h > 3: rev.append(f'{at}: {h} hashtags. Two or three that name the subject are enough')
            bad = re.findall(r'(?i)#(?:viral\w*|trending\w*|fyp\w*|foryou\w*|explore\w*)', b)
            if bad: err.append(f'{at}: remove {", ".join(bad)}. Hashtags must name the subject')
            if re.search(r'(?i)\bpart\s*(\d+|one|two|three)\b', y): rev.append(f'{at}: the title has a part number. Each Short must stand alone')
            if re.search(r'(?i)go viral|\bwill (get|boost|rank)|expected (views|reach)|\d+\s*%\s*(reach|views|retention)', b): err.append(f'{at}: remove the performance prediction. Nothing supports one')
    for k, v in firsts.items():
        if len(v) > 1 and k: rev.append(f'Shorts {v} open the same way')
    for k, v in lasts.items():
        if len(v) > 1 and k: rev.append(f'Shorts {v} end on the same line. Repeated templates are a risk: vary them')
    if not T: rev.append('no shorts_plan.md yet')
    if not src: rev.append('no --source given, so names and numbers were not compared with the film')
    for name, L in (('ERRORS', err), ('REVIEW', rev)): print(f'\n{name}: {len(L)}'); [print('  ' + x) for x in L]
    print(f'\nSeconds assume {a.wpm} words per minute plus 1 for the start and end. This cannot tell whether a fact is true.'); sys.exit(1 if err else 0)
if __name__ == '__main__': main()
