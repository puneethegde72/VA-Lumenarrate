# Lumenarrate

A [Claude Code](https://claude.com/claude-code) skill that turns a script or topic into a narrated, animated video on your Mac. It makes the voice, the animation, the music and the final 1080p MP4 files. Narration, animation and rendering all run on your Mac.

![Ready-made scenes](gallery.png)

## What you need

- A Mac with Apple silicon. Built and tested on macOS 27.
- Xcode command line tools (`xcode-select --install`)
- Claude Code
- About 4.3 GB of disk space for the voice engine

## Install

```bash
git clone https://github.com/puneethegde72/Video-Audio-generation.git ~/.claude/skills/lumenarrate
```

```bash
bash ~/.claude/skills/lumenarrate/setup.sh download
```

The second command downloads Python, the Chatterbox speech model and their libraries from GitHub, Hugging Face and PyPI, into `~/Library/Application Support/Lumenarrate`. The Python and main model files are checked against known checksums.

## Use

Start a new Claude Code session and type `/lumenarrate` with your script or topic, or just ask: "make a narrated video about volcanoes".

Claude writes the scenes and music for your topic, and works one part at a time so you can review each one.

You can also run the working example yourself:

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py new my-video && cd my-video
```

```bash
python3 ~/.claude/skills/lumenarrate/lumen.py voice 1 && python3 ~/.claude/skills/lumenarrate/lumen.py fit 1 && python3 ~/.claude/skills/lumenarrate/lumen.py render 1
```

That makes a 33-second video in `my-video/out/`. All commands are in [SKILL.md](SKILL.md), and the scenes and drawing tools are in [REFERENCE.md](REFERENCE.md).

## Limits

- Output is always 1920x1080 at 30 fps.
- English narration, in one built-in voice.

## Licence

Free for anyone to use, change and share, including for paid work, on two conditions:

1. **Credit it in your videos.** Any video made with Lumenarrate that you publish or share must show this line, on screen or in its description:

   > Made with Lumenarrate by puneethegde72, github.com/puneethegde72/Video-Audio-generation

2. Keep the licence file with any copy of the code.

These are the MIT licence's terms with the video credit added, so it is a custom licence, not the standard MIT licence. See [LICENSE](LICENSE).

## Credits

The voice is [Chatterbox](https://github.com/resemble-ai/chatterbox) by Resemble AI. It is downloaded during setup, not included here, and comes under its own licence. Its audio carries an inaudible watermark that marks it as AI-made.
