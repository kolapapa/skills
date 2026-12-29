# skills

我自己写的 agent skills。换电脑时克隆下来跑一次 `install.sh` 就能用。

My own agent skills for Claude Code. Clone and run `install.sh` to set up a new machine.

## 安装 / Install

```bash
git clone https://github.com/kolapapa/skills.git ~/workspace/skills
~/workspace/skills/install.sh
```

- 每个 skill 会软链接到 `~/.claude/skills/`，以后 `git pull` 就能更新。加了新 skill 再跑一次脚本。
- 已有的同名 skill 会移到 `~/.claude/skills/.backup-<时间>/`，不会删除。
- `./install.sh --check` 只查看状态，不改任何东西。

只装其中一个 / Install just one: `npx skills add kolapapa/skills -s council -g -a claude-code`

## Skills

| Skill | 用法 / Usage | 做什么 / What it does | 需要 / Needs |
|---|---|---|---|
| [council](skills/council/README.zh-CN.md) ([EN](skills/council/README.md)) | `/council <问题>`、`/council review [#PR]`、`/council stats` | 让不同厂商的 agent 各自回答、匿名互相挑错，再按证据给结论。Agents from different vendors answer, cross-examine each other, and the evidence decides | [Orca](https://github.com/stablyai/orca), `git`, `jq`, `gh` |

## 加一个 skill / Add one

放到 `skills/<name>/SKILL.md`，在上面的表里加一行，再跑 `./install.sh`。仓库是公开的，提交前确认没有密钥、内部地址和公司信息。
