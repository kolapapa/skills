# skills

[English](README.md) | **简体中文**

给编码 agent 用的 skill 合集。每个 skill 就是一个带 `SKILL.md` 的文件夹，支持 [Agent Skills](https://agentskills.io) 格式的 agent 都能用，比如 Codex、pi、omp、Antigravity、Claude Code。

## 有哪些 skill

| Skill | 做什么 | 需要 |
|---|---|---|
| [council](skills/council/README.zh-CN.md) | 把一个难题或一个 PR 交给不同厂商的 agent，各自独立回答，再互相挑错；最后看证据，不看票数 | [Orca](https://github.com/stablyai/orca)、`git`、`jq`；评审 PR 还要 `gh` |

## 安装

用 [skills CLI](https://github.com/vercel-labs/skills)，它会问你装给哪些 agent：

```bash
npx skills add kolapapa/skills
```

也可以克隆后建链接，以后 `git pull` 一次，所有 agent 都会更新：

```bash
git clone https://github.com/kolapapa/skills.git
./skills/install.sh
```

`install.sh` 会把每个 skill 链接到很多 agent 共用的 `~/.agents/skills`；装了 Claude Code 的话，也会链接到 `~/.claude/skills`。如果你的 agent 读别的目录，加上 `--dir <目录>`。同名的其他 skill 会移到备份目录，不会删除。`./install.sh --check` 只查看状态，不改任何东西。

装完要新开一个 agent 会话才会生效。

## 使用

直接说 skill 的名字就行，比如“用 council 帮我决定……”。很多 agent 也有快捷写法，例如 `/council`，具体形式看你用的 agent。

## 参与贡献

欢迎提 issue 和 PR。新 skill 放在 `skills/<name>/SKILL.md`，并在两份 README 的表格里各加一行。说明里尽量不要写只有某个 agent 才有的路径和工具；确实需要的话，请写清楚。

## 许可证

[MIT](LICENSE)
