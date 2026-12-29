# skills

**English** | [简体中文](README.zh-CN.md)

Skills for coding agents. Each one is a plain folder with a `SKILL.md`, so any agent that supports the [Agent Skills](https://agentskills.io) format can use it: Codex, pi, omp, Antigravity, Claude Code and others.

## Skills

| Skill | What it does | Needs |
|---|---|---|
| [council](skills/council/README.md) | Puts one hard question or one PR in front of agents from different vendors. They answer independently and cross-examine each other; the evidence decides, not a vote | [Orca](https://github.com/stablyai/orca), `git`, `jq`; `gh` for PRs |

## Install

With the [skills CLI](https://github.com/vercel-labs/skills), which asks which agents to install to:

```bash
npx skills add kolapapa/skills
```

Or clone and link, so `git pull` updates every agent at once:

```bash
git clone https://github.com/kolapapa/skills.git
./skills/install.sh
```

`install.sh` links each skill into `~/.agents/skills`, the folder many agents share, and into `~/.claude/skills` when Claude Code is present. For an agent that reads another folder, add `--dir <folder>`. A different skill with the same name is moved to a backup folder, never deleted. `./install.sh --check` reports without changing anything.

Start a new agent session afterwards so it picks the skills up.

## Use

Ask for a skill by name, for example "use the council skill to decide …". Many agents also have a shortcut, such as `/council`; the exact form depends on the agent.

## Contributing

Issues and pull requests are welcome. A new skill goes in `skills/<name>/SKILL.md` with a row in both READMEs. Keep the instructions free of agent-specific paths and tools, or say clearly what they need.

## License

[MIT](LICENSE)
