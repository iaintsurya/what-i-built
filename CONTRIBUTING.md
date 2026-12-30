# Contributing

Thanks for helping. You don't need to write code. **The most useful thing you can do is take a lesson on your own project and tell us where it confused you.**

## Ways to help

| You want to | Do this |
|---|---|
| Tell us about a lesson | [Open a lesson report](https://github.com/iaintsurya/what-i-built/issues/new?template=lesson.yml) |
| Report a bug | [Open a bug report](https://github.com/iaintsurya/what-i-built/issues/new?template=bug.yml) |
| Suggest something | [Open an idea](https://github.com/iaintsurya/what-i-built/issues/new?template=idea.yml) |
| Ask a question | [Start a discussion](https://github.com/iaintsurya/what-i-built/discussions) |
| Report a security problem | [Report it privately](https://github.com/iaintsurya/what-i-built/security/advisories/new) |

Trying a lesson in Codex, Cursor or another tool we haven't tested is especially helpful.

## Change something

1. Fork the repository and make a branch.
2. Try your version in any project: `claude --plugin-dir /path/to/what-i-built`
3. Run the checks below.
4. Open a pull request that says what changes for the learner.

For anything bigger than a small fix, open an idea first.

| You changed | Run |
|---|---|
| Anything | `claude plugin validate . --strict` |
| `lab.sh` | `sh tests/test_lab.sh` |
| A `SKILL.md` | `claude plugin eval . --scaffold --allow-tools Bash Edit Write --judge-model claude-sonnet-5-6` |

The last command uses your own Claude plan. `--scaffold` runs the small setup scripts in `evals/`, so read them first. If you can't run it, say so in the pull request.

## What we look for

- **Beginners come first.** If a sentence needs a computer science degree, rewrite it.
- **The learner does the thinking.** The AI never answers its own question.
- **Nothing is made up.** Results come from a real run, or the AI says it didn't run anything.
- **The real project is never touched.** Changes to `lab.sh` need a test.
- **Small is better.** There are no dependencies, and we'd like to keep it that way.

By taking part, you agree to the [code of conduct](CODE_OF_CONDUCT.md).
