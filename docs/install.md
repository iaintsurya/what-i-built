# Install

You need git, and Linux or macOS for full lessons.

## Claude Code

```bash
claude plugin marketplace add iaintsurya/what-i-built
claude plugin install what-i-built@what-i-built
```

Start a new session afterwards. To update later:

```bash
claude plugin update what-i-built@what-i-built
```

To remove it:

```bash
claude plugin uninstall what-i-built@what-i-built
```

## Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode and others

Run this in your project folder. It needs Node.js 22.20 or newer.

```bash
npx skills@1.13.1 add iaintsurya/what-i-built
```

These tools document support for the same [skill format](https://agentskills.io/specification), so it should work. We've tested the install for Codex and Cursor, but not a full lesson. If you try one, [tell us how it went](https://github.com/iaintsurya/what-i-built/issues/new?template=lesson.yml).

## Without installing anything

Copy the folders inside [`skills/`](../skills) into the folder where your tool looks for skills, such as `.agents/skills/` or `.claude/skills/` in your project.

## Windows

Lessons can't block the internet on Windows yet, so the AI teaches by reading your code and doesn't remove parts. The map and the practice interview only read your code. WSL may allow full lessons, but it hasn't been tested.

## If something goes wrong

| Message | What to do |
|---|---|
| "this project does not use git yet" | The AI can still teach you by reading the code. To see parts removed, set up git yourself. List files like `.env` in `.gitignore` before your first commit. |
| "cannot block the internet on this computer" | Nothing was run, and the AI teaches by reading instead. On Linux, installing `bubblewrap` often fixes this. |
| "projects with git submodules are not supported" | The AI can still teach you by reading the code. |
| The untouched copy fails | A package, setting or key may be missing. Pick a smaller part that doesn't need it. |
| A `what-i-built` folder is left in `/var/tmp` or your temporary folder | A lesson stopped early. Ask the AI to delete the leftover lesson copy, and give it the folder name. |
| The skill doesn't start | Start a new session. In Claude Code you can also type `/what-i-built:what-i-built`. |

Still stuck? [Open a bug report](https://github.com/iaintsurya/what-i-built/issues/new?template=bug.yml).
