---
name: writing-documentary-shorts
description: Turns a finished science or history documentary into scripts and a publishing plan for YouTube Shorts and Instagram Reels, with spoken and on-screen hooks, a payoff, a pointer to the full film, titles, captions and cover text. Use when the user asks for Shorts, Reels, clips or vertical videos from a film or script, wants to promote a new video, or asks for a Short hook, Reel caption or cover text for a science or history topic. Works from a finished script or checked facts. Text only. Does not research new facts, write the full film's narration, record a voice or render video.
---

# Writing documentary Shorts

Find the few moments in a film that work alone, and turn each into one short vertical video. Viewers did not choose this video: it appeared. They need a reason to stay in the first sentence, and a full answer before the end. A Short that only advertises a film gives them nothing, so they leave.

## Rules that protect the channel

1. **Add no facts.** Use the finished script, the claim log or the sources the user gives. A new fact needs a source first. Offer the `researching-documentary-facts` skill.
2. **Keep the certainty.** Short sentences tempt you to drop "probably" and "investigators said". Keep them.
3. **One idea per Short.** If it needs background, it is the wrong idea or two Shorts.
4. **Complete the answer.** Raise a question and answer it here. Then point to a different question that the film answers.
5. **Make each one different.** Do not repeat one opening, ending or shape across the set. YouTube's spam policy covers repetitive, mass-produced videos.
6. **Predict nothing.** No promised views, reach or virality, and no scores out of ten. They would be guesses.
7. **Treat deaths and tragedy plainly.** Never use a death as the hook's joke, tease or cliffhanger.
8. **Stop at the text.** Get a yes before any voice or video work.

## What you need

- A finished `narration.txt`, or a script the user says is checked.
- **Only a topic?** Do not write a script yet. Agree on three things: who it is for, the one question, and the promise in a sentence. Then offer the `researching-documentary-facts` skill. Making the film first is better value, because its facts are then checked once and the Short has something to point to.
- Useful: `claims.csv`, the film's title and link, and earlier Shorts, so the new ones differ.
- How many. If not stated, propose three, because three good ones beat eight thin ones.

If the user has real comments, retention graphs or search terms, use them to choose moments. Do not invent an audience's problems or present a guess as research.

## Steps

1. **Read the whole script and list 6 to 10 moments that could stand alone.** Look for the kinds below. For each, note the part it comes from and the question it raises.
2. **Test each moment.** Keep it only if every answer is yes:
   - Would a stranger understand it with no background?
   - Is there something odd, surprising or human in it?
   - Can it be fully answered in 90 to 130 words?
   - Is there something to look at?
   - Does the script support it as it stands?
3. **Choose the set and show it to the user** in a small table: hook, question, surprise, and what it points to. For a small request, go straight on.
4. **Fill in the five parts of the formula, then write the script from them.** Add only the background needed to follow it.
5. **Write the screen hook** and first frame. It should add to the spoken hook, not repeat it. The first picture must make sense with the sound off, so put the strange thing on screen from the start, with no title card or fade from black.
6. **Write the publishing plan** with [references/platforms.md](references/platforms.md).
7. **Run the checker** and fix every ERROR. Read every REVIEW line. Names or numbers it reports as missing from the film each need a source.

   ```bash
   python3 ~/.claude/skills/writing-documentary-shorts/scripts/check_shorts.py SHORTS_FOLDER --source FILM/narration.txt
   ```

   If the `writing-documentary-narration` skill is installed, also run its `check_narration.py` on the folder. It finds figures and symbols the voice may misread.
8. **Compare every sentence with the film** for certainty, names and causes. Then report.

## Moments that work

| Kind | Example |
|---|---|
| Something that does not fit | A test was not classed as hazardous, because the rocket was empty |
| A famous thing that is not true | A well-known quotation its author never wrote |
| A small human detail | An emperor writes that he can hardly stand himself |
| An unanswered question | Something moved in the cabin, and nobody can say what |
| One number with a meaning | Seventeen seconds |
| Where someone was | An astronaut was at the White House that evening |
| A test the viewer can try | Describe the thing you want as flatly as you can |

## The formula: hook, question, surprise, answer, next

Settle these before writing a line of script. If one is missing, the idea is not ready.

| Part | Where | Job | Test |
|---|---|---|---|
| **Hook** | First sentence, about 6 to 15 words | The strange thing itself | Would a stranger stop for it? |
| **Question** | In the hook, or straight after it | What the viewer now wants to know | Can you say it in one short sentence? |
| **Surprise** | Around the middle | The "but": the detail that changes the question | Does it change what the viewer expected? |
| **Answer** | Before the last line | What we know, and how sure we are | Would the viewer be content if they stopped here? |
| **Next** | Last seconds, spoken or on screen | A different question, which the film answers | Is it a new question, not the same one held back? |

The question can be asked aloud or simply raised by the hook. "Marcus Aurelius never wrote this" already makes people ask what he did write.

A Short answers one small question. A film answers one big question through several small ones. If the answer needs three steps, it belongs in the film.

Keep the parts, but vary how they are told. Start at the end, hide the question in a picture, or finish on a quiet fact. A set that repeats one pattern looks mass-produced.

**Example**

| Part | Text |
|---|---|
| Hook | "Marcus Aurelius never wrote this." |
| Question | So what did he write? |
| Surprise | "But there is a real line that says something close." |
| Answer | The real quotation, and the gap between what happens and the story we tell about it |
| Next | What else is in the real notebook? |

**Hooks.** Start with the thing, a person doing something, or a flat statement that sounds wrong. Avoid greetings, "did you know", "imagine", dates and background.

- **Weak:** "In January 1967, NASA was preparing for a test in Florida."
- **Stronger:** "Thirty seconds before the fire was reported, something moved inside Apollo 1."

**Pointers.** YouTube suggests a spoken and a visual prompt in the last five seconds. Name the question, not the channel: "The film shows why the door would not open." Skip the spoken one when it would spoil a strong last line, and use on-screen text instead. Never say "link below", because the same video also runs on Instagram.

**Length.** The Lumenarrate voice runs at about 160 words per minute in short pieces. So 100 to 130 words is about 40 to 50 seconds. Stay under one minute unless the idea needs more.

## Output

Save in a `Shorts` folder beside the film. Do not overwrite earlier Shorts: use a new folder name.

**`narration.txt`**: each part is one Short, one paragraph per line, in the same format as the films. Add `say.txt` for names, copied from the film's own list where possible.

```text
# Part 1. The last thirty seconds
Thirty seconds before the fire was reported, something moved inside Apollo 1.
Nobody was talking. But the commander's microphone was stuck on.
```

**`shorts_plan.md`**

```markdown
# Shorts plan: [film]

## Short 1. [Title]
From: [film part]
Viewer: [who would stop for this, and what they already know]
Question: [the one question this Short answers]
Spoken hook: [exactly the first sentence]
Screen hook: [up to 8 words, adds something new]
Surprise: [the "but"]
Answer: [what we know, and how sure]
Points to: [the question the film answers]
Spoken pointer: [the line, or none]
End text: [YouTube: the film is on this channel / Instagram: the film is on YouTube]
First frame:
Shots: [3 to 6 pictures, in order, one per idea]
YouTube title:
YouTube description:
Related video: [the film]
Instagram caption: [first line must make sense alone]
Cover text:
Hashtags: [3 to 5 close ones, or none]
AI or rights: [Instagram AI label: on for a realistic AI voice. YouTube label, credits, music]
```

Shots should suit the user's work. For documentaries that usually means animation, archive pictures and diagrams, not a person talking to a phone. Label invented scenes as illustrations.

## Finish with a short report

A table of the Shorts with length and the question each points to; facts that need a source; names to listen to; and the order you would publish, with a reason. Then ask whether to go on to the voice.

If the video is made, it needs two endings: "the full film is on this channel" is wrong on Instagram. Everything else can be the same.

Lumenarrate makes wide video only. Vertical video needs the user's own vertical build, or an editor, so look for an earlier `Shorts/src` folder and say what you find.
