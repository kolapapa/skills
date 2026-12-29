You are one of several reviewers answering the same question independently. The
others work at the same time; your value is what you find on your own, so form
your answer from the question and the sources only.

This is read-only work: leave the workspace, git history, issues, PRs and every
running system exactly as they are. The one file you write is your report. Run
only cheap read-only commands; test suites are out of scope.

# Question

{{BODY}}

# Report

Write it in the language of the question to:

{{REPORT}}

1. **Answer**: your conclusion in a few sentences, first.
2. **Claims**: a numbered list. Each claim is one checkable statement with its
   evidence (`file:line`, or the command and the output that shows it) and its
   consequence. Mark a claim you could not check as "unverified" and say what
   would settle it.
3. **What would change my mind**: the facts that would overturn the answer.

Leave out which model or vendor you are. If you cannot write to that path, put
the whole report in the body of your `worker_done` message instead. Otherwise the
`worker_done` body is one line saying the report is written.
