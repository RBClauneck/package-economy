---
name: project-src-index
description: Index of src/ — the files under `src/`.
---

# Project Src Index

**Scope:** `src/`
**Parent:** [root-index](root-index.md)

## src/client/

| File | Purpose |
|---|---|
| [`src/client/WalletController.luau`](../../src/client/WalletController.luau) | Read-only client mirror of the player's synced wallet with getBalance and an onChanged signal. |
| [`src/client/WalletGui.luau`](../../src/client/WalletGui.luau) | Builds the read-only currency panel (rows, search, sort, open/close) that renders WalletController balances. |
| [`src/client/init.client.luau`](../../src/client/init.client.luau) | Client bootstrap that mounts WalletGui and feeds WalletSyncEvent payloads into WalletController. |

## src/server/

| File | Purpose |
|---|---|
| [`src/server/CurrencyService.luau`](../../src/server/CurrencyService.luau) | Holds player sessions and performs validated balance mutations, replicating each change to the client. |
| [`src/server/EconomyAPI.luau`](../../src/server/EconomyAPI.luau) | Central public API module: the single entry point server consumers require for balances and currencies. |
| [`src/server/EconomyProvider.luau`](../../src/server/EconomyProvider.luau) | Thin backward-compatible forwarder that returns EconomyAPI for existing requires. |
| [`src/server/ProfileStore.luau`](../../src/server/ProfileStore.luau) | Session-locked DataStore wrapper with retries, auto-save, and BindToClose durability. |
| [`src/server/Replication.luau`](../../src/server/Replication.luau) | Owns the WalletSyncEvent RemoteEvent and pushes full or single-balance wallet syncs to clients. |
| [`src/server/Validation.luau`](../../src/server/Validation.luau) | Pure validation of mutation amounts and resulting balances, returning failure reasons. |
| [`src/server/init.server.luau`](../../src/server/init.server.luau) | Server bootstrap that wires player lifecycle to ProfileStore, CurrencyService, and Replication. |

## src/shared/

| File | Purpose |
|---|---|
| [`src/shared/Constants.luau`](../../src/shared/Constants.luau) | Frozen shared constants: DataStore and RemoteEvent names, timings, retry limits, and balance bounds. |
| [`src/shared/CurrencyConfig.luau`](../../src/shared/CurrencyConfig.luau) | Currency registry: base currencies, custom registration, lookups, and default wallet building. |
| [`src/shared/Types.luau`](../../src/shared/Types.luau) | Shared type definitions forming the server/client contract (CurrencyId, Wallet, MutationResult, payloads). |
