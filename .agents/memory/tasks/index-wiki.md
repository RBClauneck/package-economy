# Index, wiki, and code structure

**Status:** done

## Goal

Bring this repository in line with the owner's index-creator, information-creator, and code-optimization
rules, so every package is mapped, documented, and structured the same way.

## Objective

- Every index lives in `.agents/index/` as `{scope}-index.md`, reachable from `root-index.md`, and no `INDEX.md` remains.
- Human wiki pages live under `wiki/{folder}/`, with an installation page that uses this repository's real commands.
- `src/` has one central API module, `EconomyAPI`, that every consumer goes through, and the code follows the code-optimization standing rules (one responsibility per unit, effects at the edge, one-way dependencies).
- Release `0.1.1` is logged and indexed.

## Detail

- No behaviour change is intended anywhere. The refactor keeps every existing public module working as a thin forwarder where a name moves.
- Version `0.1.1` is a patch: documentation, structure, and a non-breaking API addition.
- `wiki/logs/` keeps its version folders; only its index moves.

## Tasks

| # | Title | Scope | Branch | PR |
|---|---|---|---|---|
| 1 | Task record | Write this record before any work | `plan/index-wiki` | #17 |
| 2 | Wiki pages | Move wiki pages into `wiki/information/` and add an installation page | `docs/wiki-pages` | #18 |
| 3 | Code optimization | Audit the code, add the central `EconomyAPI` server module, apply behaviour-preserving refactors | `refactor/code-structure` | #19 |
| 4 | Agent guide | Create or rewrite `AGENTS.md` with only this package's own content | `docs/agents-guide` | #20 |
| 5 | Index tree | Move every index into `.agents/index/` and delete `INDEX.md` files | `docs/index-tree` | #21 |
| 6 | Release 0.1.1 | Version bump, changelog, log index row, and closing this record | `release/0.1.1` | this pull request |

## Progress

### Task 1 — plan/index-wiki

- Landed: this record, before any of the work.
- Left: every other task.

### Task 2 — docs/wiki-pages

- Landed: `wiki/API.md` → `wiki/information/api.md`, `wiki/information/installation.md`; links updated.
- Left: the refactor, the index tree, and the release.
- Next task depends on: the `wiki/information/` paths, which the index lists.

### Task 3 — refactor/code-structure

- Landed:
  - `.agents/memory/decisions/code-audit.md`, the code structure audit and plan.
  - `src/server/EconomyAPI.luau`, the central public API module; `src/server/EconomyProvider.luau` is now a
    thin forwarder that returns it. `EconomyAPI` re-exports its types and adds `currencyExists`.
  - `ProfileStore`: one home for the lock ownership rule (`isHeldByAnotherServer`).
  - `ProfileStore`: `setup` split into `startAutoSave` and `bindCloseHandler`.
  - `CurrencyService`: pure `computeBalance` extracted from `applyDelta`.
  - `WalletGui`: `createRow` and `matchesQuery` extracted from `mount`.
  - `init.server`: boot log derives base currency ids from `CurrencyConfig`.
  - `wiki/information/api.md` and `README.md` name `EconomyAPI` as the entry point.
- Left: the rest of the `WalletGui.mount` split (panel, controls, launcher builders); replacing the `sign` flag in
  `applyDelta`; the bootstrap keeps requiring `CurrencyService` for session lifecycle; `AGENTS.md` still names
  `EconomyProvider` (needs the owner's approval to edit).
- Next task depends on: the new paths `src/server/EconomyAPI.luau` and `.agents/memory/decisions/code-audit.md`,
  which the index lists.

### Task 4 — docs/agents-guide

- Added at the owner's request after this record was written; the task list above is updated at release.
- Landed: `AGENTS.md` rewritten to describe only this package: what it is, its layout, its central API, and its own coding standards. Generic Git, commit, and indexing rules that come from outside this repository are gone.
- Next task depends on: `AGENTS.md` pointing at `.agents/index/root-index.md`, which the index task creates.

### Task 5 — docs/index-tree

- Landed: `root-index.md`, `project-index.md`, `project-src-index.md`, `project-wiki-index.md`, `project-wiki-logs-index.md`, `memory-index.md` under `.agents/index/`; every `INDEX.md` deleted.
- Next task depends on: `project-wiki-logs-index.md`, which the release adds its row to.

### Task 6 — release/0.1.1

- Landed: `wally.toml` version `0.1.1`, `wiki/logs/0/1/1/CHANGELOG.md`, its row in `project-wiki-logs-index.md`,
  the PR column above, and this closing entry.
- Left: nothing. No git tag was created.
- Record closed.
