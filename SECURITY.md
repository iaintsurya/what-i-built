# Security

## Report a problem

Please [report it privately](https://github.com/iaintsurya/what-i-built/security/advisories/new) instead of opening a public issue. Include the steps to repeat it, your operating system and the AI tool you used.

Reports that matter most:

- a lesson changes a file in the real project, other than `LEARNED.md` and `PROJECT-MAP.md`
- `lab.sh stop` deletes something `lab.sh start` didn't create
- `lab.sh run` reaches the internet
- a key or login from the terminal reaches a command in the copy

Fixes go into the latest version only, so update before you report.

## What is protected

| Risk | What happens |
|---|---|
| Changing your project | Parts are removed only from a temporary copy |
| Old secrets in git history | Only current files are copied, without old commits |
| `.env`, `.envrc`, `.dev.vars`, `.netrc` and `.pgpass` files | Left out of the copy |
| Keys and logins in your terminal | Not passed on to commands in the copy |
| Links from the copy to files outside it | Removed |
| Reaching live services | `run` blocks the internet, or refuses to run |
| Deleting the wrong folder | `stop` deletes only a folder that carries the script's own marker |

## What is not protected

- Commands in the copy still run as you. They can read files elsewhere on your computer, and reach programs running on it, such as a local database or Docker.
- `online` allows the internet, and is meant for installing packages. Those packages can run their own code.
- Secrets written directly in your code are copied along with it.
- The AI decides which commands to suggest, and it can make mistakes. Read them before you say yes.
