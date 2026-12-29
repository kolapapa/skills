---
name: council
description: Put one hard question or one PR in front of agents from different vendors (Claude, Codex, Antigravity) through Orca - independent answers, anonymous cross-examination, one evidence-based decision. Use only when the user asks for it - /council, 开个 council, 多模型会审, "ask several models" - or when another skill calls it.
---

# /council

You are the **chair**: you frame the question, cross-examine the answers and write the
decision. The members, one per vendor, do the answering. Evidence decides, never the
number of votes: models from different vendors can share the same mistake.

Needs Orca running, `jq` and `git`. `council.sh` below is `scripts/council.sh` in the
folder this file is in; call it by its absolute path. Its header lists the options.

| Input | Do |
|---|---|
| `/council <question>` | The full council: steps 1-5 |
| `/council review [#PR]` | Two reviewers on one PR: read `review.md` next to this file, it changes steps 1-4 |
| `/council stats` | `council.sh stats`, then say which vendor has earned its place |

A council costs several full agent runs and sends the question and the code to every
vendor. When one agent could settle the question by reading the code, say so in one line
and just answer it.

## 1. Frame the question

Write `question.md` in a scratch directory, in the user's language:

- the problem and why it needs deciding now
- facts and hard constraints, each with its source
- where to look: paths in the repo, documents, issue numbers. Submodules are empty in the
  members' worktree, so give the absolute path of a checkout for any other repo that
  matters
- what the answer must contain, e.g. "one recommended order of steps, and the riskiest one"

Keep it **neutral**: a preference of yours or the user's stays out, because members
anchor on it. An option already on the table goes in as one option among others; a
decision the user has made goes in as a constraint. If you argued for a position earlier
in this conversation, save it for step 3 as one more claim.

Remove secrets, credentials and customer data.

Done when a reader of `question.md` alone could answer it and could not guess which
answer you expect.

## 2. Start the members

```sh
council.sh start <slug> --question <file>
```

The members share one read-only worktree at the freshly fetched default branch. Use
`--base <ref>` for another commit, `--repo <path>` when you are not inside the repo,
`--no-repo` when the question is not about code.

The members default to `claude,codex,antigravity`. Pass `--agents` when the user names others
or `orca agent installed` lacks one of these, and keep the members on different vendors:
several agents can run another vendor's models.

Tell the user the council started and end your turn; Orca wakes you for each report.
Until every member has reported or failed, end the turn again without commenting on the
early ones. If a member fails, carry on with two or more vendors and name the missing one
in the decision; with fewer than two, stop and tell the user.

## 3. Cross-examine

Read every `<run-dir>/<letter>/report.md` (or the `worker_done` body when a member could
not write it). Leave `members.tsv` closed until step 5 and judge the claim, not the
vendor, even though Orca's mail may show a member's model.

Sort the claims the decision depends on:

- **agreed**: two or more members, on their own evidence
- **disputed**: members contradict each other
- **sole**: one member only. These are what the council is for; do not drop one because
  the others missed it.

For each member write `<run-dir>/cross-<letter>.md`: a numbered list of the disputed and
sole claims that member did **not** make, each with its cited evidence, without saying
who made it. Then run `council.sh cross <run-dir>` and end your turn. One round only.

Skip this step when nothing is disputed and you can check every sole claim yourself in a
few minutes.

## 4. Decide

Open the evidence yourself for every claim the recommendation rests on. A claim whose
evidence does not hold is out, however many members made it.

Write `<run-dir>/decision.md` and give the user the same content, short:

1. **Recommendation**, and how sure you are
2. **Agreed**: the points that carry it
3. **Disputed**: each side's evidence and which one held
4. **Minority view**: the strongest case against the recommendation, even if you reject it
5. **Not verified**: what nobody could check
6. **For you to decide**: at most 3 questions, each with your suggestion

A bot also puts the open decision on its item as Needs you. The council ends at the
decision: implementing it is separate work for one worker, after the user agrees.

## 5. Close

```sh
council.sh close <run-dir> A=<n> B=<n> C=<n>
```

`<n>` is how many of that member's sole claims, or round 2 corrections, you confirmed and
used. This reveals who was who, records the count for `stats` and removes the worktree.
Add one line to your answer saying which vendor found what the others missed. If it
reports the worktree was kept, a member changed something: look at the changes and tell
the user; do not force it.
