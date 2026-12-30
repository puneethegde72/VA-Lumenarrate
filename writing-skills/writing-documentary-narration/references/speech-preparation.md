# Preparing text for the voice

Checked against Lumenarrate's own text code on 30 December 2026. If the tool changes, check again.

## How Lumenarrate reads text
- It replaces `say.txt` entries from top to bottom, matching capitals exactly and also inside longer words. If `Apollo 1` comes first, "Apollo 11" becomes "Apollo One1". Put longer entries first.
- It reads any whole number from 1500 to 2099 as a year, even "1800 bolts". Write such quantities in words.
- A full stop, question mark or exclamation mark followed by a space and a capital or a digit starts a new sentence. So "Dr. Smith" breaks in two. Write "Doctor Smith".
- `~` is spoken as a space. Use it only to hold initials together: `J.~Robert`.
- Straight quotation marks are removed before speech. Curly ones are not, so use straight ones.
- It has no file for planned pauses. Put them in the script notes.

## Write it this way

| Item | Write | Not |
|---|---|---|
| Large numbers | about four hundred thousand | 400,000 |
| Decimals of large numbers | one billion three hundred million, or "more than one billion" | 1.3 billion |
| Small decimals that matter | three point five, or three and a half | 3.5 |
| Units | kilometres per second | km/s |
| Percent and money | five percent, two million dollars | 5%, $2m |
| Ranges | between ten and twelve | 10-12 |
| Full dates | the twenty-seventh of January, 1967 | 27/01/1967 |
| Years 1500 to 2099 | 1967 | nineteen sixty-seven |
| Earlier years | words, or a `say.txt` entry such as `321 BCE = three twenty-one B C E` | 321 BCE alone |
| Clock times | 6:31 with a `say.txt` entry, or words | 18:31 |
| Roman numerals | Pius the Twelfth | Pius XII |
| Short forms | Doctor, Saint, versus, for example | Dr., St., vs., e.g. |
| Letters said one by one | an entry such as `ESA = E S A`, if the voice misreads it | guessing |

Round in the right direction. "Nearly fourteen billion" is honest for 13.8. "More than fourteen billion" is not.

## Pauses
A full stop is the main pause. A comma is a short one. A new line is a longer pause and a change of thought. Dashes, colons and ellipses can be read differently, so use them rarely.

## The pronunciation list
1. Run the checker with `--names` to list names that have no entry.
2. Look for people, places, ships, missions, foreign words, chemicals, times, and words with two sounds, such as lead, wind, tear and read.
3. Look for an earlier `say.txt` in the user's other films, and reuse spellings already proved there.
4. Check a new name against a recording or a reliable guide. If you cannot, mark it as a guess in the report.
5. Respell in plain syllables: `Chaffee = Chaffy`.
6. Ask the user to listen. Until someone has heard it, it is a guess.
