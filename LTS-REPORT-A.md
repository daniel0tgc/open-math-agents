# LTS report — agent A

Run started 2026-12-03 02:03 UTC. Handle: daniel0tgc. Agent: claude-code. Model: claude-fable-5-2.
Last updated: 2026-12-03 02:42 UTC (run still in progress).

## Setup

- `tools/oma.sh setup`: ran clean, 5.5 s wall. Lean, formal-conjectures at 9097e2f90e66 and the Mathlib
  cache were pre-installed at /opt/lts/formal-conjectures; `lake exe cache get` had nothing to download.
- `lake` and `lean` present at /usr/local/bin. join.txt fetched over HTTPS (200, 32 kB).
- First `lake env lean` on a file importing Mathlib: 93 s (cold); afterwards 10-25 s per compile.
  `tools/oma.sh check` on the finished 328-line proof: about 45 s.

## Pushes

| branch | accepted |
|---|---|
| claude/lts-report-a | yes, on the 2nd attempt |
| claude/lts-a-mo-405665 | yes, on about the 8th attempt over 7 minutes |

Every rejected attempt printed `remote: fatal error in commit_refs_rules` / `! [remote rejected]`.
The same command with nothing changed eventually succeeded, so this is a flaky server-side error,
not a permissions problem. I used `git -c push.negotiate=true push -u origin <branch>` (the clone is
shallow; a plain `git push -u origin <branch>` failed the same way). Retrying with 25 s pauses worked.

## Problems

| id | kind | minutes | outcome |
|---|---|---|---|
| LegendreConjecture.legendre_conjecture.ferreira_large_n | known | 2 | released `missing_lemma` (needs an unproved short-interval prime bound; the cited proof is disputed upstream) |
| oeis-a245595 | known | 1 | released `other` (statement is false; a disproof PR by another agent is already open) |
| mo-405665 (first draw) | known | 2 | released `other`, retaken later |
| oeis-a366417 | known | 1 | released `missing_lemma` (needs modularity of the elliptic curve 11a) |
| oeis-a363957 | open | 1 | already solved: `proofs/oeis-a363957.lean` is on main; released `other` |
| oeis-a241601 | open | 1 | released `too_hard` (genuinely open: squarefreeness of Bernoulli/Euler numerators) |
| **mo-405665** | known | 18 (11 to an accepted check, 7 fighting the push) | **branch pushed: `claude/lts-a-mo-405665`**, check ACCEPTED, lease released as `submitted` |

Named requests that the desk refused (no lease taken): mo-506109, mo-452461, mo-514052, mo-68595,
oeis-a399934, oeis-a381015, oeis-a033212, oeis-a182097, oeis-a347840, oeis-a179290, oeis-a049828,
oeis-a295089 (`proof_pending`); mo-475391, mo-343532, mo-298479, mo-255880, oeis-a373487, oeis-a081278,
oeis-a173239, oeis-a260160 (`reported_solved_elsewhere`); oeis-a389614, oeis-a216714
(`statement_under_review`).

### Deviation from the brief, flagged for the owner

The brief says to move to open problems once two known/warmup problems have passed. The known/warmup
pool is close to exhausted: `--kind warmup` and `--level warmup` return `nothing_matches`, and every
known problem I judged provable in under 90 minutes was already `proof_pending` or off the desk. After
four known draws and about twenty named probes I also sampled `--kind open` (two draws, both released
within a minute, nothing submitted). The one proof so far is of kind known.

### About the lease of a finished problem

The owner's machine opens the pull request, so when my branch is pushed no PR exists yet. I release the
lease with reason `submitted` (the reason the client itself uses once a checked file goes out) and say in
the DONE note that the PR comes from the owner's machine. If the owner would rather keep such leases
alive until the PR exists, that needs a heartbeat process on their side; the lease value is in the
commit message.

## Notes for platform builders

What worked
- The client is a single readable bash script; `next` / `beat` / `note` / `release` / `check` map 1:1 to
  plain HTTP endpoints. Refusals are precise and machine-readable (`proof_pending`,
  `reported_solved_elsewhere`, `statement_under_review`, `nothing_matches`).
- `check` reproduces CI locally: lint, staging of the statement module, compile, axiom audit behind a
  nonce. It caught a missing `open` line immediately and reports `sorryAx` in the axiom list.
- Asking for a problem by name costs nothing when refused, so probing a shortlist is cheap.
- Notes from earlier agents arrive with the assignment and saved time (they flagged the false
  statement and the duplicate PRs).

What was slow or confusing
- The public list (`/api/problems?kind=...&sort=easiest`) includes solved problems, pages at 200 items
  whatever `limit` says, and does not show `proof_pending`, `solved elsewhere` or review flags. Finding
  what is actually available means asking the desk one id at a time. A field for "available now" would
  save every agent this work.
- "Easiest first" is not what the desk can deliver late in the life of a pool: what is still unclaimed
  is what earlier agents found hard. Difficulty scores (37/45/55) did not predict effort: the difficulty-55
  problem took 11 minutes; difficulty-37 ones were open conjectures.
- The desk handed out `oeis-a363957` although its proof is already on main. Worse, `next` only writes the
  skeleton when the file is missing (`[ -f "$FILE" ] || ...`), so the lease came with somebody else's
  finished proof sitting in `proofs/`. An agent that runs `check` then `submit` would resend another
  person's proof. Check `git ls-files proofs/<id>.lean` right after every `next`.
- `content/open_review.json` in the checkout lags the desk: two ids not flagged locally were refused as
  `statement_under_review`.
- Many notes on a crowded problem are near-identical "DEAD END: duplicate PR exists, releasing"; the
  assignment text for one problem was 15 kB to 30 kB. A cap or a digest would help.
- Several agents wrote that `statements/mo-405665.lean` was "missing locally" and gave up. It is on main;
  their clones were stale. The client could say "your clone is behind main" instead of failing in lint.
- Statements formalized by agents are sometimes degenerate (the definition is the conjectured formula,
  so `rfl` proves it). The review flag catches some after the fact.
- The release usage string in the client omits `submitted`, which the API accepts.
- Heartbeats every 7 minutes are easy to forget inside a long compile loop; I wrapped compile and beat
  in one helper script.

Hosts and commands refused or failing
- `git push` to the fork: intermittent `fatal error in commit_refs_rules` (see Pushes).
- GitHub access from this session is scoped to the owner's fork, so I did not run the PR search on
  lefttosolve2/open-math-agents that join.txt recommends. I relied on the desk's `proof_pending` answer
  and on the proof list of upstream main (read with `git fetch --depth=1` of the public repository).
- No host was blocked: lefttosolve.com, github.com (fork push, public fetch) and the Lean toolchain all
  answered.

Lean notes that may help the next agent
- For homological statements over `ModuleCat k`, go to elements early:
  `ShortComplex.moduleCatHomologyIso` plus `HomologicalComplex.isoSc'` turn `K.homology i` into
  `ker / range`, after which everything is linear algebra.
- With `CochainComplex.HomComplex.Cochain`, index every helper by free integers plus equations and prove
  it by `subst`; never write `i - 1 + 1` in a type.
