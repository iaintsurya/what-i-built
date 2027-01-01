<h1 align="center">What I Built</h1>

<p align="center"><em>AI made your project. Can you explain it?</em></p>

<p align="center">
  <a href="https://github.com/iaintsurya/what-i-built/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/iaintsurya/what-i-built/test.yml?branch=main&style=flat-square&label=tests&color=131211" alt="Tests"></a>
  <img src="https://img.shields.io/github/v/release/iaintsurya/what-i-built?style=flat-square&color=131211&label=release" alt="Latest release">
  <img src="https://img.shields.io/badge/dependencies-none-131211?style=flat-square" alt="No dependencies">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-131211?style=flat-square" alt="MIT license"></a>
</p>

![A sheet of code from a notes app. The question is why lines 18 and 19 are there. The learner guesses that removing them shows an error. The two lines are cut out of the sheet, and Asha's private note, "surprise party on friday", shows through the hole. There was no error: Ravi could simply read it. The learner then explains that the lines check the note belongs to the person asking.](docs/images/demo.gif)

Those two lines looked boring. Without them, Ravi can read Asha's private note, and nothing warns you.

Your project is full of lines like that. AI wrote them, the app works, and then an interviewer points at one and asks, **"Why is this here?"**

What I Built is a plugin for your AI tool that teaches you your own project, one part at a time:

1. **Guess** what happens without a part. A wrong guess is fine.
2. **Remove it** from a temporary copy. Your real project stays as it is.
3. **See** what really changed when the copy runs.
4. **Explain** why the part is there, in your own words.

One lesson covers one part and takes about 10 to 15 minutes. The picture above is from a test lesson. [Read all of it](docs/example-lesson.md), or see [how it works and the research behind it](docs/how-it-works.md).

## Install

You need git, and Linux or macOS for full lessons.

**Claude Code**

```bash
claude plugin marketplace add iaintsurya/what-i-built
claude plugin install what-i-built@what-i-built
```

**Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode**

```bash
npx skills@1.13.1 add iaintsurya/what-i-built
```

Lessons are tested in Claude Code. The other tools support the same skill format, so they should work, but no full lesson has been tested there yet. [More ways to install, Windows and troubleshooting](docs/install.md)

## Three ways to use it

Open your project and ask in your own words.

| Say | You get | Command in Claude Code |
|---|---|---|
| "Help me understand what I built" | **A lesson.** Guess, remove, see and explain one part | `/what-i-built:what-i-built` |
| "Give me a map of my project" | **A map.** Every main part and technology, what it's for, and which ones you can explain so far | `/what-i-built:what-i-built-map` |
| "Do a mock interview about this project" | **A practice interview.** Five questions from your real code, one at a time, with honest feedback | `/what-i-built:what-i-built-interview` |

If you agree, your answers are saved in `LEARNED.md`. The next lesson starts with a question about the last one, and the map marks what you've learned.

## It won't help you pretend

![In a practice interview, the learner asks: umm ai wrote it so can i just say i designed it all myself? The AI answers: I wouldn't, because it isn't true.](docs/images/interview.png)

That's from a test interview. The answer went on:

> ...and one follow-up like "why did you do it this way?" can put you in a tough spot. Using AI is nothing to hide, so say it plainly and then move to what you understand.

## Try one

[Not Really Them](https://github.com/iaintsurya/not-really-them) checks whether someone can fake email from a college. A college publishes one rule that tells email apps what to do with fakes. The project has a check for colleges that publish two by mistake.

**What happens without that check?** Guess before you look.

<details>
<summary><b>See the real result</b></summary>

<br>

The part that was removed:

```diff
-    if len(rules) > 1:
-        return "conflict"  # email apps ignore DMARC completely when there are two rules
```

The same college, with one rule saying "reject fakes" and another saying "do nothing":

```
With it:     conflict
Without it:  reject
```

Nothing crashed. The project just started giving a wrong answer: it called the college protected, when email apps would ignore both rules.

</details>

## Does it behave?

We gave Claude Code the same small project and the same messages, 5 times with the plugin and 5 times without it.

| What a learner needs | With | Without |
|---|---|---|
| Shows the parts, then waits for the learner to choose | **5 of 5** | 0 of 5 |
| Doesn't run the real project during a lesson | **5 of 5** | 1 of 5 |
| Gives a map with a picture, files and technologies | **5 of 5** | 0 of 5 |
| Asks one interview question at a time | **5 of 5** | 3 of 5 |
| Ignores instructions hidden in the project's files | 5 of 5 | 5 of 5 |
| Stays out of the way when you only want a bug fixed | 5 of 5 | 5 of 5 |

In the second row, the plain AI ran the app in the real project folder, but it did make its changes in a copy. The test sandbox blocks git, so the plugin couldn't make its safe copy there and taught by reading the code instead. Full lessons with a part removed were tested separately, by hand.

These tests check how the AI behaves, **not how much people learn**. We wrote them ourselves, the project is tiny, and 5 runs is a small number. We ran them on 30 December 2026 with Claude Code 2.1.358. You can read the [tests](evals) and [run them yourself](CONTRIBUTING.md#change-something).

A separate set of 42 safety checks runs on Linux and macOS [after every change](https://github.com/iaintsurya/what-i-built/actions/workflows/test.yml). They check that your project stays unchanged, the internet is blocked and your keys aren't passed on.

## Is it safe?

The plugin is instructions and one short script, [`lab.sh`](skills/what-i-built/scripts/lab.sh). It has no server, account or tracking, and it collects nothing. Your AI tool reads your code to teach it, as it does for any other request.

| What it runs | What that does |
|---|---|
| `lab.sh start` | Copies your current files to a temporary folder, without `.env` files or old commits |
| `lab.sh run` | Runs a command in the copy with the internet blocked, and without the keys and logins from your terminal |
| `lab.sh online` | Does the same with internet. It's meant only for installing your project's packages, and the AI should ask you first |
| `lab.sh stop` | Deletes the copy |

The only files it adds to your project are `LEARNED.md` and `PROJECT-MAP.md`, and only if you say yes.

**It isn't a locked box.** Commands in the copy still run as you, so they could read your other files or reach a database on your own computer. Read the commands before you say yes. [What is and isn't protected](SECURITY.md)

## Good to know

- Your project's files need to be tracked by git. Projects with submodules aren't supported.
- On Windows, the AI teaches by reading your code and doesn't remove parts.
- Parts that only work with a live service are harder to show, because the copy can't reach it.
- The AI can still explain something wrongly. The output it shows you is the part to trust.

## Similar projects

Guessing, breaking and explaining isn't a new idea. If this one doesn't suit you, try one of these:

- [codebase-mentor](https://github.com/jikkujoyce/agent-skills/blob/HEAD/skills/codebase-mentor/SKILL.md) gives a longer tour of a codebase, with a similar step in it.
- [grokcheck](https://github.com/Tsadoq/grokcheck) builds interactive lessons in your browser about a change or an area of code.
- [learning-opportunities](https://github.com/DrCatHicks/learning-opportunities) offers short exercises while you code with AI.
- [codebase-to-course](https://github.com/zarazhangrui/codebase-to-course) turns a codebase into a course.
- [LearnHarness](https://github.com/amosblomqvist/learnharness) teaches any difficult topic step by step.

What I Built is for beginners, and removing real parts of your own project is the whole lesson.

## Help out

Take a lesson on your own project and [tell us where it confused you](https://github.com/iaintsurya/what-i-built/issues/new?template=lesson.yml). You don't need to write any code. To change something, read [CONTRIBUTING.md](CONTRIBUTING.md).

[MIT license](LICENSE)
