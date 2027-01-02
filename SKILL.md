---
name: lumenarrate
description: "Lumenarrate: make a narrated, animated video from a script or topic, on this Mac. Use when asked to create, generate, build, render or preview a video, YouTube documentary, explainer, voiceover, narration, soundtrack or text-to-video, to add a voice or music to a video, to fix or re-record a line, or to join parts into one film. Also makes vertical YouTube Shorts and Instagram Reels, and can play real footage. Has two looks: standard (space and ideas) and a dark, cinematic documentary look (animals, fossils, mysteries, size comparisons)."
---

# Lumenarrate

Turns a script into a finished 1080p, 30 fps video: a natural offline voice, Metal animation, and synthesised music, all timed to the spoken sentences. Everything is driven by `python3 ~/.claude/skills/lumenarrate/lumen.py`, run inside a project folder. Nothing is uploaded.

Mac with Apple silicon only: it uses Metal, AVFoundation and Apple's on-device speech recognition. Output is 1920x1080, or 1080x1920 for Shorts and Reels.

## How to work with the user

These are the defaults. The user's current request wins over them.
- **Stay inside the script.** Rewording is fine. Added facts are not. Label anything invented for the picture "Illustrative" or "Not to scale", and tell the user about it.
- **No narration captions in the picture.** Short titles, labels and credits are fine. Every Short also gets a subtitle file to upload beside it, and `subtitles` makes one for a film part. Draw the spoken words with `spokenWords()` only if the user asks.
- **One part at a time**, in the script's order. Finish a part, share it, and ask before starting the next.
- **The voice** is Chatterbox's built-in narrator. It is an AI voice and carries an inaudible watermark: leave that in, and never present it as a real person.
- **Credit every borrowed picture** on screen while it shows.
- **Credit Lumenarrate in every video that is published or shared**, on screen or in its description. The licence requires it. The line is: "Made with Lumenarrate by puneethegde72, github.com/puneethegde72/VA-Lumenarrate". `join` prints it. Tell the user about it when you hand over the finished video.
- You cannot hear the result. Say so, and give the user the times of lines to listen to.

## Choose the look

| Look | Use it for | Start with | See |
|---|---|---|---|
| Standard | Space, physics, ideas, history told with objects | `lumen.py new DIR` | `gallery.png` |
| Documentary | Animals, fossils, evidence, "how big was it?", mysteries | `lumen.py new DIR documentary` | `gallery-documentary.png` |
| Short or Reel | Vertical, 20 to 45 seconds, either look | `lumen.py new DIR short` | the example itself |

If the user links a video or picture as the style they want, study it first and say which look is closer. Draw a few test frames for them before narrating. Both looks can be mixed in one film: the globe, stars and charts of the standard look sit well between documentary shots.

What makes the documentary look work:
- **A new shot about every 3 seconds**, faster in the first 15 seconds. Cut on the voice with `shot(a,b)`, with times from `A`, `B` and `mixT`.
- **Dark pictures with one bright subject.** Start each shot with `night()` and finish with `edgeDark()`, then draw the words on top.
- **Real evidence first.** One real photo of the bone, place or object is worth more than any drawing. Cut objects out with `cutout`, light them with `relic()`, fill the screen with `photo()`, and show `credit()` for as long as the picture shows.
- **One big line at a time**, on the word that says it. Never over an eye, a face or the sun.
- **Show doubt.** Mark an uncertain size with `rangeMark()` and write "Illustration" on drawn evidence.
- **Vary the shots:** eye, body, scale, map, bone, landscape. Do not use the same subject twice in a row.
- **Play real footage where it exists.** `footage()` fills the screen with a clip. For space films, agency footage and portraits with `nameTag()`, dark diagrams with `glowLine()`, a map, and `runClock()` in the corner when time matters is the look closest to the popular films we studied.

## The first 30 seconds of a film

Viewers decide here, so build these shots first and with the most care:
1. **The first picture is the thing in the title and thumbnail,** large, moving, on screen before the first word. No title card, logo or date.
2. **By 10 seconds,** one person or object in one moment. **By 20,** the fact that does not fit. **By 30,** the question, as one big line.
3. The same picture returns at the end, when the viewer understands it.

If the script opens on a date or background, say so and offer the `writing-documentary-narration` skill before animating it.

## Setup

Needs the Xcode command line tools (`swiftc`). Check whether the voice engine (4.3 GB) is already there:

```bash
ls ~/Library/Application\ Support/Lumenarrate/engine/bin
```

If that lists `check mux pts stretch transcribe`, skip this. If not, ask the user before downloading 4.3 GB, then:

```bash
bash ~/.claude/skills/lumenarrate/setup.sh download
```

## Make a video

Start a project. The template is a working 33-second example, so every step below runs before you change anything.

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py new my-video
```

```bash
cd my-video
```

1. **Write `narration.txt`.** One `# Part N. Title` heading per part, one paragraph per line. Paragraph and sentence numbers (p/k) are how scenes find their timing:

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py list
```

2. **Start the voice in the background.** It takes about two minutes per minute of speech and retries unclear sentences itself. Put names it would misread in `say.txt` first.

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py voice 1
```

3. **Meanwhile write `part1/scenes.swift` and `part1/music.swift`.** Look at `gallery.png` in the skill folder for the ready-made scenes, and read `REFERENCE.md` for how to use them. For part 2, copy those two files into a new `part2/` folder and rewrite them for its sentences. Then draw test frames and look at `part1/frames.png`:

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py timing 1
```

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py frames 1
```

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py frames 1 2.5 2/0/.5 2/1/.9
```

4. **Lay out the real voice.** This replaces the estimated timing, so draw frames again afterwards.

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py fit 1
```

5. **Fix unclear sentences.** `retake` makes three versions and prints what was heard. Pick one with `use`, then `fit` again. New wording can follow the sentence number.

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py retake 1 2/0
```

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py use 1 2/0 1
```

6. **Render.** Makes `out/Part 01 - Title.mp4` and checks its words, frames and sound. Look at `part1/final.png` before sharing.

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py render 1
```

7. **Join the parts** once all are rendered. The picture is not re-encoded, loudness is evened out, and chapter times are printed.

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py join "My film"
```

A 5-minute part takes 10 to 15 minutes to narrate and about a minute to render. The film is about 150 MB a minute.

## Make a Short or Reel

`lumen.py new DIR short` starts a working 19-second vertical example. The steps are the same as above, with these differences:
- **Each `# Part` is its own Short** and makes `out/Short N - Title.mp4` with a `.srt` beside it. There is no `join`.
- **The voice is faster:** about 185 to 195 words a minute. Its own natural speed is higher still, so this is the recording slowed less, not sped up. `format.txt` holds the speed and pauses.
- **Nothing fades in or out,** so the first picture is the cover and the video can run back into its start. End within a second of the answer.
- **Show the subject, large, in the first picture,** with `hookText()`. Six words at most, and not the words being spoken.
- **Change the picture every 2 to 3 seconds,** one idea each.
- **Keep words between x 60 and 920 and y 480 and 1700.** The apps put buttons and titles over the rest. These limits are a safe guess, so check on a phone.
- **Use film shots again** with `slice(cx){ ... }`, which shows a vertical strip of a wide drawing. Draw the words outside it, and move `cx` to follow the subject.
- The script and plan come from the `writing-documentary-shorts` skill.

## After publishing

If the user brings numbers, compare them with the channel's own earlier videos only. Few clicks points to the title and thumbnail, a fall before 30 seconds to the opening, a later fall to the structure. For Shorts use engaged views, because a plain view counts every start. Never promise views.

## Gotchas

- **Part 1 of a new film speaks after 1 second,** set in `lead.txt`, so viewers are not kept waiting. Other parts wait 5.5 seconds. Older projects have no `lead.txt` and keep 5.5 everywhere. After changing it, run `fit` and `frames` again.
- **Always look at the PNG.** A scene that compiles can still be black, clipped or overlapping. Labels crossing the lower third and objects touching the edges are the usual faults.
- **Time everything with `A`, `B` and `mixT`**, never fixed seconds. The real voice is always faster or slower than the estimate.
- **The transcriber drops zeros** from large numbers, so "640 million" may be heard as "6400000". The voice usually says it correctly, so give the user the time to listen to instead of re-recording again and again.
- **Say "one billion three hundred million"**, not "1.3 billion": the decimal is easily misheard.
- **A capital letter after a full stop starts a new sentence.** Write initials as `J.~Robert`: the `~` is spoken as a space.
- **Only one narration job at a time.** Two at once swap memory and run slower than one. The driver refuses the second.
- **`u.glow` is always centred on the screen.** Move an object off centre and its glow stays behind.
- **The pace is in `format.txt`.** New films speak at 3.2 words a second with short pauses. Projects without the file keep their old timing exactly. After changing it, run `fit` and `frames` again. Do not go above 3.8: the voice has little left to give and sentences run together.
- **Footage plays without its own sound,** and has to be in `assets`. Check its licence first and keep `credit()` on for as long as it shows.
- **Changing `narration.txt`** re-records only the sentences that changed. Run `voice` and `fit` again.
- **`timing` replaces the real voice timing with an estimate.** After `fit`, do not run it. If you did, run `fit` again.
- **Snakes cannot blink.** They have no eyelids. Check the small facts of any animal you draw.
- **The kit's scaled bodies are slow to draw.** An 80-second film full of them took about 10 minutes to render. Do not render two films at once.

## Troubleshooting

- **`Swift errors ... part1/build/picture.swift`**: your code sits in the middle of that generated file. Fix it in `scenes.swift`.
- **`There is no sentence 2/0 in this part`**: scenes or music copied from another part still name its sentences.
- **`There is no kit`**: the name after `//== KIT` in `scenes.swift` is misspelled. The kit is called `documentary`.
- **`needs code under a line starting "//== FRAME"`**: a section marker is missing or misspelled.
- **Swift reads `x=-1` as an unknown operator**: put spaces around it, `x = -1`.
