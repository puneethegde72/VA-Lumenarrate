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
| Review an image | The image and its title | Do step 9 only |

Also look for `channel/film_log.md`, the user's last films, and the target length. If there is no length, assume 10 to 14 minutes for a channel under 100,000 subscribers and 16 to 20 for a larger one, and say so. Choose the length the story needs: never stretch it.

## Steps

1. **Name the idea.** Read [references/what-worked.md](references/what-worked.md) and say which of its five ideas this film is: the last minutes, a belief that is wrong, extreme scale, you are in it, or a complete set. If it is none of them, say what would make a stranger choose it. A subject ("the story of black holes") is not an idea.
2. **Write the story in one sentence:** this is the situation, AND this is true, BUT this problem appeared, THEREFORE this happened.
3. **Lock the promise.** Fill in the six lines under "The promise". If the final answer does not answer the title, change one of them now.
4. **Choose a story type** from [references/story-types.md](references/story-types.md), and say why it fits this material. Compare with the last three films. If the shape is the same, change it or give a reason.
5. **Lay out the beats.** Join each to the next with "but" or "therefore". Where only "and then" fits, cut it, move it, or find the real link in the claim log.
6. **Group the beats into parts.** Three to five middle parts suit a 10 to 14 minute film, four to seven a longer one. Each has a viewer's question, a complication, a partial answer, and a line that leads on. Each partial answer matters: questions with no answers tire people.
7. **Set the word budget.** New Lumenarrate projects run at about 150 to 165 words per minute, pauses included, so 12 minutes is about 1,900 words. Projects without a `format.txt` keep the older pace of 130 to 145. For a calm or sad film, go slower on purpose.
8. **Write the packaging brief** with [references/packaging-rules.md](references/packaging-rules.md): three titles, and three thumbnail concepts of different kinds.
9. **Check.**

   ```bash
   python3 ~/.claude/skills/structuring-documentary-scripts/scripts/check_outline.py FILM_FOLDER
   ```

   For finished images, on a Mac:

   ```bash
   swift ~/.claude/skills/structuring-documentary-scripts/scripts/check_thumbnail.swift --title "TITLE" --preview preview.png IMAGE...
   ```

   Look at the preview yourself. The script reads size and text. It cannot see whether the picture makes sense.
10. **Present the plan and ask for a yes** on the outline, the title and the first thumbnail concept.

## The promise

| Line | Rule |
|---|---|
| Title promise | What a stranger expects to learn |
| First image and line | By 10 seconds: one person or object in one moment. Not a date, a press conference, background or a title card |
| What we know and they do not | By 20 seconds: the hidden danger, or the fact that does not fit |
| Driving question | By 30 seconds: one question. Shares a main word with the title |
| Final answer | One plain sentence that answers that question, held for the last part. Name that part so viewers see the answer is there |
| Last image | The opening image again, now understood differently |
| Next question | For another film, raised only after the answer |

The seconds are a writing plan, not a YouTube threshold.

## Vary the films

The patterns above are for choosing an idea, not for repeating one film. YouTube does not pay for templated storylines, and its spam policy covers mass-produced, repetitive videos ([monetization](https://support.google.com/youtube/answer/1311392?hl=en), [spam](https://support.google.com/youtube/answer/2801973?hl=en)). More importantly, a story shape should come from its material. So each outline states:
- how it differs from the last three films
- the film's own argument in one sentence, which the user writes or approves. Only the user can turn `no` into `yes`
- three original elements, such as a comparison of sources, a calculation, a diagram or a close reading

If `channel/film_log.md` exists, read it. If not, offer to start one with a row per film: title, idea, question, story type, opening, ending, thumbnail concept, and after a week its click rate, share still watching at 30 seconds, average percentage watched, and what was learned.

## Output

Save in the film's `structure` folder. Do not overwrite an existing file without saying so and keeping a copy.

**`outline.md`**

```markdown
# Outline: [working title]
Idea: [one of the five], because ...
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
- [ ] A stranger who has never seen the channel understands the title, and it asks one question or makes one claim.
- [ ] The title question has a one-sentence answer, and the last part gives it.
- [ ] Every "because" and "therefore" rests on a claim row.
- [ ] The main answer uses facts the viewer has already met.
- [ ] Someone reading only the part titles could guess the story, but not the answer.
- [ ] Each thumbnail picture has a place in the film.
- [ ] Uncertainty is part of the story, not hidden in the description.

## Finish with a short report

The story in one sentence, the title you recommend and why, the three concepts in a line each, what you cut, and facts still needed. Ask for a yes. Then offer the `writing-documentary-narration` skill.

## After the film is out

When the user brings numbers, a week or more after publishing:
- Compare with the channel's own films only: click rate (the idea, title and thumbnail), the 30-second mark (the opening), average percentage watched (the structure).
- Say which one is weakest and change that first. One film proves little, so look for the same sign in two or three.
- **If a film does far better than the rest, plan a second one on the same subject next,** with a new question. Channels in the study followed a hit within weeks. Do not remake the same film.
