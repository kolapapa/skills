# orca-council

[English](README.md) | **简体中文**

一个 Claude Code skill：通过 [Orca](https://github.com/stablyai/orca) 把一个难题或一个 PR 同时交给不同厂商的编码 agent（Claude、Codex、Antigravity），再按证据汇总成一个结论。

灵感来自 [karpathy/llm-council](https://github.com/karpathy/llm-council)。不同的是，这里的成员是能读你仓库的 agent；它们不给彼此的答案排名，而是到代码里核对对方的说法。

## 流程

1. **独立回答。** 每个成员拿到同一个中立的问题，在共用的只读工作区里看最新的默认分支。
2. **互相挑错。** 有分歧的、只有一家提出的说法，去掉名字后发给其他成员，让它们到代码里推翻。
3. **给出结论。** 发起会话（主席）核对证据，给出建议、分歧、少数意见，以及要你决定的事。

## 安装

```bash
npx skills add kolapapa/orca-council -g -a claude-code
```

也可以克隆后软链接，以后 `git pull` 就能更新：

```bash
git clone https://github.com/kolapapa/orca-council.git
ln -s "$PWD/orca-council/skills/council" ~/.claude/skills/council
```

需要：Orca 正在运行，装有 `git`、`jq`，以及至少两个已登录的 agent CLI（用 `orca agent installed` 查看）。评审 PR 还需要 `gh`。

## 使用

| 命令 | 做什么 |
|---|---|
| `/council <问题>` | 完整流程 |
| `/council review [#PR]` | Claude 和 Codex 评审 PR 的同一个提交，意见合并成一张表 |
| `/council stats` | 统计哪家能找到别家漏掉的问题 |

适合不好回头的决定：架构、迁移顺序、查不清的故障、风险高的 PR。一个 agent 读代码就能答清的问题，它会直接回答。

## 使用前要知道

- **成本：** 完整流程要跑三个 agent，最多再加三次追问。
- **隐私：** 问题和代码会发给你选的每一家厂商。问题里不要放密钥和客户数据。
- **只读靠指令约束：** 成员被要求不改任何东西，但这不是沙箱。如果有成员改了工作区，收尾时会拒绝删除它。
- **匿名：** 成员不知道说法是谁提的，但 Orca 的消息可能让主席看到成员的模型。
- 报告和统计只存在本机的 `~/.council/`（可用 `COUNCIL_HOME` 修改）。
- 只在 macOS 上测试过。PR 评审流程刚做好，实际使用还很少。
