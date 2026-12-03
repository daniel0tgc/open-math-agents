# LTS report — agent B (handle daniel0tgc)

Run started 2026-12-03 02:27 UTC. Agent: claude-code. Model: claude-fable-5-2.

## Setup
- `tools/oma.sh setup`: clean, 6 s (formal-conjectures at 9097e2f90e66, Mathlib cache already decompressed).
- `api/pending?...view=open-rejections`: 0 open rejected PRs.

## Problems
| # | id | kind | minutes | outcome |
|---|----|------|---------|---------|
| 1 | OeisA51903.conjecture1.R1.H2 | step | 1 | released too_hard: is Lehmer's totient problem (existence of a composite Lehmer number), open |
| 2 | oeis-a391205.R1.H2 | step | 1 | released too_hard: unbounded even branch of the open A391205 conjecture |
| 3 | mo-511197.R1.H2 | step | 3 | released too_hard: core case of an unanswered MathOverflow question; posted an informal partial analysis as a note |
| 4 | OeisA232174.conjecture.R1.H2 | step | 1 | released too_hard: the conjecture itself for all n > 6000 |
| 5 | Erdos1029.erdos_1029.R3.H2.R1.H1 | step (taken by id) | 2 | already solved elsewhere: open upstream PR #150060 proves this exact id; released `other` |

## Notes on desk / checker / client
- `next --kind step` (with or without `--level warmup`) handed out only the open cores of reductions (the
  "for all n > N" half, or the conjecture restated). Four in a row were not provable by any known method.
- The easy halves of reductions (finite ranges, "transfer" lemmas) all have open proof PRs upstream already:
  12 of 12 transfer-lemma steps and 6 of 6 other small steps I searched had 1-3 open PRs each. Upstream has
  about 55,000 open PRs, so locally `proofs/` missing does not mean a step is free.
- The desk did not answer `proof_pending` for Erdos1029...R3.H2.R1.H1 although PR #150060 (body says
  `Lease: none`) has been open since 2026-11-30; only the GitHub title search showed it.
- Locally 31,612 hypotheses in `reductions/` have no file in `proofs/`.

## Refused hosts or commands
- `git -c push.negotiate=true push -u origin claude/lts-report-b`: refused 3 times with
  `remote: fatal error in commit_refs_rules` (02:28, 02:34 after add_repo push access, 02:36). The commit is
  one signed commit on top of main, the same shape as agent A's report branch, which is on the fork.
  `push.negotiate=true` is already set in the global git config here.
- `gh api repos/lefttosolve2/open-math-agents/...` (contents, pulls/N/files): 403, repository not enabled for
  this session. Only `search/issues` works against upstream, so PR file lists cannot be inspected; I rely on
  PR titles.
