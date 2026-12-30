# How it works

What I Built is three sets of instructions for your AI tool and one short script. There is no server, account or app.

| Part | What it is |
|---|---|
| [`what-i-built`](../skills/what-i-built/SKILL.md) | The lesson |
| [`what-i-built-map`](../skills/what-i-built-map/SKILL.md) | The map of your project |
| [`what-i-built-interview`](../skills/what-i-built-interview/SKILL.md) | The practice interview |
| [`lab.sh`](../skills/what-i-built/scripts/lab.sh) | Makes the safe copy, runs commands in it and deletes it |

## One lesson

1. **Map.** The AI reads your project and shows 3 to 5 parts. You pick one.
2. **Working version.** It copies your project and runs the part, so you see it doing its job.
3. **Guess.** It asks what happens without the part, then stops and waits for you.
4. **Remove.** It takes the part out of the copy and runs the same thing again.
5. **Compare.** You see both results side by side, next to your guess.
6. **Explain.** You say why the part is there. The AI fills the gaps, then asks you to say it as if an interviewer had asked.
7. **Remember.** If you agree, it saves your own words in `LEARNED.md`. The next lesson starts with a question from there.

Sometimes nothing seems to change, because a second check catches the problem. That is a good lesson too, and the AI is told to look for it.

## The safe copy

| Command | What it does |
|---|---|
| `lab.sh start` | Copies the files git tracks, with your latest edits, to a temporary folder. Leaves out `.env` files and old commits, and removes links that lead outside the copy |
| `lab.sh run` | Runs a command in the copy with the internet blocked, and without keys and logins from your terminal. If it can't block the internet, it refuses |
| `lab.sh online` | The same with internet. It's meant only for installing your project's packages, and the AI is told to ask you first |
| `lab.sh stop` | Deletes the copy, and only a copy that `start` made |

On Linux the internet is blocked with `bubblewrap` or `unshare`, and on macOS with `sandbox-exec`. The copy isn't a locked box. See [what is and isn't protected](../SECURITY.md).

## Why guess, remove and explain?

- **Guessing first.** In a [physics class study](https://materials.physics.swarthmore.edu/wp-content/uploads/2012/07/BCCEAug06final.pdf), 30% of students explained a demonstration correctly after predicting it, against 24% who only watched.
- **Explaining it yourself.** In an [early study of 78 beginners](https://arxiv.org/html/2602.20206), 62% could later repair code without AI if they'd had to explain what the AI wrote. With unrestricted AI, 23% could. It's one preprint with one kind of bug, so treat the numbers with care.
- **Seeing it work first.** In a [maths study](https://eric.ed.gov/?id=EJ780439), people with weak basics learned better from correct examples than from a mix with wrong ones. So each lesson starts with the working version and removes only one thing.

**What we don't know:** nobody has yet measured whether removing a part teaches better than just having it explained. We'd like to find out, and we'll publish the answer either way.
