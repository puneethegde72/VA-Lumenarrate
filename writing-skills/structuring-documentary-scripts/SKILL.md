---
name: structuring-documentary-scripts
description: Turns checked research into a chapter outline and a packaging brief, with title options and three thumbnail concepts, for science and history documentaries and YouTube films. Also reviews titles and thumbnail images. Use when the user asks for an outline, story structure, chapters, a hook or cold open, title ideas, thumbnail ideas or feedback, how to plan the next video, or says a story feels flat, confusing or like a list of dates. Works from a claim log or other sources. Does not research new facts, write the final narration, draw images or render video.
---

# Structuring documentary scripts

Turn checked facts into one clear story, and fix the title, thumbnail, opening and ending as a single promise before anyone writes the narration. A viewer clicks on a promise, checks within seconds whether the film keeps it, and leaves if it does not. Changing an outline is cheap. Changing a finished film is not.

## Rules that protect the film

1. **Add no facts.** Every fact, title and thumbnail claim needs a row in `claims.csv` that is not `unverified`, or a source the user supplies. Missing facts go on a list for the research skill.
2. **Invent no causes.** "Therefore" is a claim. If the log does not support it, use "then", or change the order.
3. **Promise only what the film shows.** YouTube can remove misleading thumbnails, and a broken promise sends people away early.
4. **Predict nothing.** No expected click rate, views or "the algorithm will". No source supports such numbers. Compare only with the channel's own films.
5. **Never use a death as a twist,** and never tease who lives.
6. **Stop at the plan.** Get the user's yes before narration or images.

## What you need

| Job | Needs | If missing |
|---|---|---|
| New outline | `research/dossier.md` and `claims.csv`, or the user's sources | Offer the `researching-documentary-facts` skill. Do not outline from memory |
| Fix a weak script | The script | Work from it. Do not add facts |
| Titles or thumbnails only | The script or outline | Ask what the film shows and answers |
| Review an image | The image and its title | Do step 8 only |

Also look for `channel/film_log.md`, the user's last films, and the target length. If there is no length, assume 18 to 20 minutes and say so.

## Steps

1. **Write the story in one sentence:** this is the situation, AND this is true, BUT this problem appeared, THEREFORE this happened.
2. **Lock the promise.** Fill in the six lines under "The promise". If the final answer does not answer the title, change one of them now.
3. **Choose a story type** from [references/story-types.md](references/story-types.md), and say why it fits this material. Compare with the last three films. If the shape is the same, change it or give a reason.
4. **Lay out the beats.** Join each to the next with "but" or "therefore". Where only "and then" fits, cut it, move it, or find the real link in the claim log.
5. **Group the beats into parts.** Four to seven middle parts suit most 15 to 25 minute films. Each has a viewer's question, a complication, a partial answer, and a line that leads on. Each partial answer matters: questions with no answers tire people.
6. **Set the word budget.** Films made with Lumenarrate run at about 130 to 140 words per minute, pauses included, so 20 minutes is about 2,600 to 2,800 words. If the user's finished films show another pace, use that.
7. **Write the packaging brief** with [references/packaging-rules.md](references/packaging-rules.md): three titles, and three thumbnail concepts of different kinds.
8. **Check.**

   ```bash
   python3 ~/.claude/skills/structuring-documentary-scripts/scripts/check_outline.py FILM_FOLDER
   ```

   For finished images, on a Mac:

   ```bash
   swift ~/.claude/skills/structuring-documentary-scripts/scripts/check_thumbnail.swift --title "TITLE" --preview preview.png IMAGE...
   ```

   Look at the preview yourself. The script reads size and text. It cannot see whether the picture makes sense.
9. **Present the plan and ask for a yes** on the outline, the title and the first thumbnail concept.

## The promise

| Line | Rule |
|---|---|
| Title promise | What a stranger expects to learn |
| First image and line | Shows that thing at once: an object, action or odd fact, not a date or a title card |
| Driving question | Shares a main word with the title. Asked by about 15 seconds, and why it matters by about 30 |
| Final answer | One plain sentence that answers that question |
| Last image | The opening image again, now understood differently |
| Next question | For another film, raised only after the answer |

The seconds are a writing plan, not a YouTube threshold.

## Vary the films

YouTube does not pay for templated storylines, and its spam policy covers mass-produced, repetitive videos ([monetization](https://support.google.com/youtube/answer/1311392?hl=en), [spam](https://support.google.com/youtube/answer/2801973?hl=en)). More importantly, a story shape should come from its material. So each outline states:
- how it differs from the last three films
- the film's own argument in one sentence, which the user writes or approves. Only the user can turn `no` into `yes`
- three original elements, such as a comparison of sources, a calculation, a diagram or a close reading

If `channel/film_log.md` exists, read it. If not, offer to start one with a row per film: title, question, story type, opening, ending, thumbnail concept, and what was learned.

## Output

Save in the film's `structure` folder. Do not overwrite an existing file without saying so and keeping a copy.

**`outline.md`**

```markdown
# Outline: [working title]
Story sentence: ... AND ... BUT ... THEREFORE ...
Driving question:
Final answer:
Last image:
Story type: [name], because ...
How this differs from the last three films:
Our argument:
Argument approved by the user: no
Original elements: 1. / 2. / 3.
Total words:
Planted early, used later:
Cut list:

## Part 1. [Title]
Target words:
Claims: C01, C02
Viewer's question:
Situation:
Complication:
Partial answer:
Leads on:
On screen:
Tone:
```

**`packaging.md`**

```markdown
# Packaging: [working title]
Title options: 1. / 2. / 3.
Chosen title:
Title claims: C01
Main word shared by title and opening:

## Concept 1, slot 1: the clearest
Type: [number and name from the packaging rules]
Picture shows:
Where in the film: Part _, beat _
Words on image: [or none]
What the words add:
Subject position: [bottom right kept clear]
Look: [bright and colourful, or dark and muted]
Rights or AI:
Why it may work: [a reason, not a number]

## Concept 2, slot 2: the odd detail
## Concept 3, slot 3: the human stake
```

## Gate

- [ ] The checker shows no ERROR.
- [ ] The title question has a one-sentence answer, and the last part gives it.
- [ ] Every "because" and "therefore" rests on a claim row.
- [ ] The main answer uses facts the viewer has already met.
- [ ] Someone reading only the part titles could guess the story, but not the answer.
- [ ] Each thumbnail picture has a place in the film.
- [ ] Uncertainty is part of the story, not hidden in the description.

## Finish with a short report

The story in one sentence, the title you recommend and why, the three concepts in a line each, what you cut, and facts still needed. Ask for a yes. Then offer the `writing-documentary-narration` skill.
