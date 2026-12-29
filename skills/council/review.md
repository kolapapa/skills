# /council review [#PR]

Two reviewers from different vendors look at the same commit at the same time, and their
findings are fixed in one pass. It replaces the PR's single review; it is not a second
round. Without a number, use the current branch's PR (`gh pr view --json number`).

**Step 1.** `question.md` holds:

- the PR number, what it is meant to do, and the acceptance criteria from its issue
- the diff to read: `git diff $(git merge-base origin/<base> HEAD) HEAD` in the worktree
- the repo rules that apply (paths, such as `AGENTS.md` and the rule for that area)
- the job: "Find defects this diff introduces: wrong behaviour, missed callers, broken
  contracts, security, deploy order. Give each a severity (blocking / should fix / minor),
  the input or state that triggers it, and `file:line`. No style remarks. Finding nothing
  is a valid result; then list what you checked."

Leave out known weak spots and earlier review findings.

**Step 2.** `council.sh start pr-<n> --question <file> --pr <n> --agents claude,codex`,
or any two installed agents from different vendors.

**Step 3.** Check every finding against the code yourself. Use `council.sh cross` only for
a blocking finding you cannot settle.

**Step 4.** Report one merged table instead of the decision format: finding, severity,
`file:line`, found by (A / B / both), confirmed or rejected with the reason. List every
rejected finding, above all when you wrote the PR yourself.

If this session owns the PR, fix the confirmed findings in one pass; otherwise stop at
the table. Post to the PR only when the user or the calling skill asks. Close as in step 5;
a finding both reviewers made counts for neither.
