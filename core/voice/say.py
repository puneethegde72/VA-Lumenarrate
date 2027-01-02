"""Text handling shared by the voice tools: sentence splitting, spoken spellings, and comparing speech with text."""
import re, difflib
ONES = 'zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen'.split()
TENS = 'x x twenty thirty forty fifty sixty seventy eighty ninety'.split()
def two(n): return ONES[n] if n < 20 else TENS[n//10] + ('-'+ONES[n%10] if n % 10 else '')
def big(n):
    for v, w in ((10**12,'trillion'), (10**9,'billion'), (10**6,'million'), (1000,'thousand')):
        if n >= v: return big(n//v)+' '+w+(' '+big(n%v) if n % v else '')
    if n >= 100: return ONES[n//100]+' hundred'+(' and '+two(n%100) if n % 100 else '')
    return two(n)
def year(m):
    y = int(m.group()); a, b = divmod(y, 100)
    if 2000 <= y <= 2009: return 'two thousand'+(' and '+ONES[b] if b else '')
    return two(a)+' '+(two(b) if b >= 10 else 'oh '+ONES[b] if b else 'hundred')
YEAR = r'\b(1[5-9]\d\d|20\d\d)\b'
def load(path):
    """say.txt holds one 'Written = Spoken' per line."""
    try: L = open(path).read().split('\n')
    except FileNotFoundError: return []
    return [tuple(x.strip() for x in l.split('=', 1)) for l in L if '=' in l and not l.startswith('#')]
def parts(path):
    """narration.txt -> {number: (title, [paragraph, ...])}, from '# Part N. Title' headings."""
    out = {}; cur = None
    for l in open(path).read().split('\n'):
        m = re.match(r'# Part (\d+)\.\s*(.*)', l)
        if m: cur = int(m.group(1)); out[cur] = (m.group(2).strip(), [])
        elif l.strip() and cur is not None and not l.startswith('#'): out[cur][1].append(l.strip())
    return out
def split(p): return re.split(r'(?:(?<=[.?!])|(?<=[.?!]"))\s+(?=["A-Z0-9])', p)
def sentences(path, part): return [(i, k, s) for i, p in enumerate(parts(path)[part][1]) for k, s in enumerate(split(p))]
def spoken(s, say):
    for a, b in say: s = s.replace(a, b)
    return re.sub(YEAR, year, s).replace('"', '').replace('~', ' ')
def norm(s, say):
    s = s.lower().replace('\u2019', "'").replace('~', ' ')
    for a, b in say: s = s.replace(a.lower(), b.lower())
    s = re.sub(r'(?<=\d),(?=\d)', '', s); s = re.sub(YEAR, year, s)
    s = re.sub(r'\b(\d+)\.(\d+)', lambda m: big(int(m.group(1)))+' point '+' '.join(ONES[int(d)] for d in m.group(2)), s)
    s = re.sub(r'\b(\d+)(st|nd|rd|th)\b', lambda m: {'1':'first','2':'second','3':'third','4':'fourth','5':'fifth'}.get(m.group(1), big(int(m.group(1)))+'th'), s)
    s = re.sub(r'\d+', lambda m: big(int(m.group())), s).replace('%', ' percent')
    for a, b in [('center','centre'), ('color','colour'), ('kilometers','kilometres'), ('meters','metres'), ('gray','grey')]: s = s.replace(a, b)
    return re.sub(r"[^\w' ]", ' ', s.replace('-', ' ')).split()
def compare(text, heard, say):
    """-> (real differences, name spellings the transcriber cannot know)"""
    names = {w for a, b in say for w in norm(a, [])+norm(b, [])}; a, b = norm(text, say), norm(heard, say); bad = []; soft = []
    for t, i, j, k, l in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if t == 'equal': continue
        x, y = a[i:j], b[k:l]
        if ''.join(x) == ''.join(y): continue
        near = difflib.SequenceMatcher(None, ''.join(x), ''.join(y)).ratio() >= .5
        (soft if x and near and any(w in names for w in x) else bad).append((' '.join(x), ' '.join(y)))
    if heard.strip().endswith('?') and not text.strip().endswith('?'): bad.append(('statement', 'sounds like a question'))
    return bad, soft
