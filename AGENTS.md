# RBClauneck Economy — Agent Guide

This file covers this repository only. It describes this package and nothing outside it.

## What this package is

This repository is the RBClauneck Economy library: a server-authoritative currency system. Trusted server modules change balances through one entry point; the client only displays the wallet the server replicates to it.

## Layout

| Path | What lives there |
|---|---|
| `src/server/` | Server-authoritative logic, including the central API module |
| `src/client/` | Read-only client: observes replicated state and drives the UI |
| `src/shared/` | Server/client contract: types, constants, configuration, remote names |
| `wiki/information/` | Human documentation for this package |
| `wiki/logs/` | Release notes, one folder per version |
| `.agents/index/` | Every index of this repository, starting at `root-index.md` |
| `.agents/memory/` | Task records and decisions for this repository |

Start at [`.agents/index/root-index.md`](.agents/index/root-index.md) to find any file in this
repository. Installation is in [`wiki/information/installation.md`](wiki/information/installation.md).

## Central API

`EconomyAPI` ([`src/server/EconomyAPI.luau`](src/server/EconomyAPI.luau)) is the single public entry point of this package. Server-side
consumers require it and nothing else; extend it rather than reaching into the modules behind it.
Its methods are documented in [`wiki/information/api.md`](wiki/information/api.md).

## Coding Standards

When instructed to create, modify, or refactor code, agents MUST follow these
principles:

- **Strict Luau Typing:** Every `.luau` file MUST begin with `--!strict`. Explicitly
  declare types for variables, function parameters, return values, and exported
  module tables.
- **Single Entry Point:** `EconomyAPI` (`src/server/EconomyAPI.luau`) is
  the ONLY module trusted server callers require. Consumers must never reach into
  `CurrencyService`, `ProfileStore`, `Replication`, or `Validation` directly —
  extend the facade rather than bypassing it.
- **Structural Placement (Client-Server separation):** Before writing any code,
  verify its correct location:
  - `src/server/` — authoritative logic: `EconomyAPI` (the central API; `EconomyProvider` only forwards to it),
    `CurrencyService` (core `addMoney`/`minusMoney`/`getBalance` mutations), the
    session-locked `ProfileStore` (in-house DataStore wrapper), `Replication`
    (server→client wallet sync over `WalletSyncEvent`), `Validation`, and the
    bootstrap `init.server.luau`.
  - `src/client/` — read-only wallet display: `WalletController` (mirrors the synced
    wallet, exposes `getBalance`/`onChanged`) and `WalletGui`. It never computes or
    persists a balance.
  - `src/shared/` — the server/client contract: `Types`, `Constants` (DataStore and
    RemoteEvent names, timings), and `CurrencyConfig` (the currency registry). No
    authoritative logic or secrets live here; it replicates to clients.
- **Server-Authoritative Mutations:** All balance changes happen on the server via
  `EconomyAPI.addMoney` / `EconomyAPI.minusMoney`. The client submits
  nothing that mutates money; it only observes the wallet replicated over
  `WalletSyncEvent`.
- **Read-Only Client (ZERO TRUST):** Never trust the client. It exists solely to
  observe state and update the GUI: it never calculates a balance, holds
  authoritative state, or writes to the DataStore. Everything it displays arrives
  from the server and is treated as strictly read-only.
- **Currency Registry:** The four base currencies (`coin`, `copper`, `silver`,
  `gold`) plus any custom currencies are defined in `src/shared/CurrencyConfig.luau`
  — the single source of truth read by both server and client. Register custom
  currencies via `CurrencyConfig.register` before profiles load.
- **Input & Result Validation:** Validate every mutation through `Validation` before
  it touches a wallet. Reject NaN, infinity, negatives, non-integers, overflow, and
  any amount that would breach the per-currency ceiling.
- **Persistence:** Route all DataStore access through the session-locked
  `ProfileStore` with auto-save, `BindToClose` durability, and bounded
  exponential-backoff retries. Do not scatter raw `DataStoreService` calls across
  scripts.
- **Modularity:** Avoid monolithic scripts. Break complex logic into smaller,
  single-responsibility `ModuleScript` files.
- **Non-Blocking Critical Paths:** Do not yield (e.g. `task.wait()`) inside a
  mutation or a tight loop unless explicitly wrapping a Roblox DataStore or
  HttpService asynchronous call.
