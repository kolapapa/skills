# council

**English** | [简体中文](README.zh-CN.md)

A skill that puts one hard question, or one PR, in front of coding agents from different vendors (Claude, Codex, Antigravity) through [Orca](https://github.com/stablyai/orca), and turns their answers into one decision based on evidence.

Inspired by [karpathy/llm-council](https://github.com/karpathy/llm-council). The difference: the members are agents that read your repository, and they check each other's claims against the code instead of ranking each other's answers.

## How it works

1. **Independent answers.** Every member gets the same neutral question and works in a shared read-only worktree at the latest default branch.
2. **Cross-examination.** Claims that are disputed, or made by one member only, go to the others without a name attached. They try to refute them in the code.
3. **Decision.** The session you started it from (the chair) checks the evidence and reports the recommendation, the disagreements, the minority view and what is left for you to decide.

## Install

```bash
npx skills add kolapapa/skills -s council
```

Needs: Orca running, `git`, `jq`, and at least two agent CLIs that are logged in (`orca agent installed` lists them). `gh` is needed for PR reviews.

## Use

Start it from any agent that runs inside Orca. If your agent has no `/` shortcut for skills, say it in words: "use the council skill to …".

| Command | What it does |
|---|---|
| `/council <question>` | The full council |
| `/council review [#PR]` | Two agents (Claude and Codex by default) review the same commit of a PR, merged into one table |
| `/council stats` | Which vendor finds what the others miss |

Good for decisions that are hard to undo: architecture, migration order, a failure nobody can explain, a risky PR. For a question one agent can settle by reading the code, it answers directly.

## Before you use it

- **Cost:** a full council is three agent runs, plus up to three follow-ups.
- **Privacy:** the question and the code go to every vendor you include. Keep secrets and customer data out of the question.
- **Read-only by instruction:** members are told not to change anything; it is not a sandbox. If one does change the worktree, closing refuses to remove it.
- **Anonymity:** members do not learn who made a claim, but Orca's messages can show the chair a member's model.
- Reports and the tally stay on your machine in `~/.council/` (`COUNCIL_HOME` changes it).
- Tested on macOS, with Claude Code as the chair and Claude, Codex and Antigravity as members. Other agents can load it, but have not chaired a full council yet. The PR review flow is new and has had little real use.
