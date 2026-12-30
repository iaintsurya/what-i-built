# What I Built

**AI made your project. Can you explain it?**

Remove one part. See what breaks. Know why it's there.

What I Built is a skill for AI coding tools. It teaches you the project you already have, one part at a time, until you can explain it yourself.

## How a lesson goes

1. You see a small map of your project.
2. You guess what happens if one part is taken out.
3. The AI takes it out of a temporary copy and runs it.
4. You see the real result and explain why the part exists.
5. You practise saying it in two sentences, as if an interviewer had asked.

A lesson covers one part and takes about 10 to 15 minutes. If you like, your answers are saved in `LEARNED.md`, and the next lesson starts with a question about the last one.

## Example

[Not Really Them](https://github.com/iaintsurya/not-really-them) checks whether someone can fake email from a college. A college publishes one rule that tells email apps what to do with fakes. The project has a check for colleges that publish two.

What happens without that check? Guess before you look.

<details>
<summary>See the real result</summary>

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

## Install

You need git. On Windows, use Git Bash or WSL.

**Claude Code**

```bash
claude plugin marketplace add iaintsurya/what-i-built
claude plugin install what-i-built@what-i-built
```

**Other tools**

```bash
npx skills add iaintsurya/what-i-built
```

Then open your project and say:

> Help me understand what I built.

| Tool | Status |
|---|---|
| Claude Code | Tested |
| Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode | Should work, because they document support for the same [skill format](https://agentskills.io/specification). Not tested yet. |

## Is it safe?

Parts are only removed from a temporary copy, which is deleted afterwards. Your files and git history aren't touched. The copy leaves out `.env` files, and commands run without the keys and logins from your terminal.

**It is not a sandbox.** If your code contains a live database address or a key, running the copy could still reach the real thing. The skill tells the AI to look for this, ask you before running anything, and explain without running if it isn't sure. An AI can miss things, so read the commands before you say yes.

## Limits

- Your project needs git and at least one commit. Projects with submodules aren't supported.
- Packages are installed again in the copy when a lesson needs them.
- The AI can still explain something wrongly. The output it shows you is the part to trust.
- Nobody has yet measured whether removing a part teaches better than just having it explained.

## Why it works this way

- **Guessing first:** in a [physics class study](https://materials.physics.swarthmore.edu/wp-content/uploads/2012/07/BCCEAug06final.pdf), 30% of students explained a demonstration correctly after predicting it, against 24% who only watched.
- **Explaining it yourself:** in an [early study of 78 beginners](https://arxiv.org/html/2602.20206), 62% could later repair code without AI if they'd had to explain what the AI wrote. With unrestricted AI, 23% could.
- **Seeing it work first:** in a [maths study](https://eric.ed.gov/?id=EJ780439), people with weak basics learned better from correct examples than from a mix with wrong ones. So each lesson starts with the working version and removes only one thing.

## Similar projects

The idea of guessing, breaking and explaining isn't new, and these are worth a look:

- [codebase-mentor](https://github.com/jikkujoyce/agent-skills/blob/HEAD/skills/codebase-mentor/SKILL.md) includes a similar step in a longer tour of a codebase.
- [grokcheck](https://github.com/Tsadoq/grokcheck) changes single lines and asks which tests will fail.
- [learning-opportunities](https://github.com/DrCatHicks/learning-opportunities) offers short exercises while you code with AI.
- [codebase-to-course](https://github.com/zarazhangrui/codebase-to-course) turns a codebase into a course.
- [LearnHarness](https://github.com/amosblomqvist/learnharness) teaches any difficult topic step by step.

What I Built is for beginners, and removing real parts of your own project is the whole lesson.

## Contributing

The lesson is in [`SKILL.md`](skills/what-i-built/SKILL.md), and the copy is made by [`lab.sh`](skills/what-i-built/scripts/lab.sh). Run the safety tests with:

```bash
sh tests/test_lab.sh
```

The most useful report is a lesson that confused you: open an issue with what you expected and what the AI said.

## License

[MIT](LICENSE)
