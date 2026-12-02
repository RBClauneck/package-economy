# Code structure audit

Audit of `src/` against the owner's code-optimization rules. No behaviour change is intended by
any step; every public module keeps working.

## 1. Summary

- There is no module named for the package's public API: the entry point is `EconomyProvider`,
  while the task record and installation page promise `EconomyAPI`, so consumers and docs disagree.
- `ProfileStore` writes the fact "another live server owns this lock" three times, in `loadAsync`,
  `save` and `release`; a change to the lock rule would have to be made in three places.
- `ProfileStore.setup` holds three steps (configure, start the auto-save loop, bind the close
  handler) in one 50-line function.
- `CurrencyService.applyDelta` mixes looking up state, computing and checking the new balance, and
  performing the write and replication effects, with a `sign` flag switching add and subtract.
- `WalletGui.mount` is a 270-line god function: it builds every instance, holds view state, filters,
  sorts and wires events.

## 2. Current structure

```
src/
├── server/                     ServerScriptService.Server
│   ├── init.server.luau        bootstrap: player lifecycle -> ProfileStore + CurrencyService
│   ├── EconomyProvider.luau    public facade (the documented entry point)   [!] name differs from EconomyAPI
│   ├── CurrencyService.luau    sessions + balance mutation                  [!] applyDelta mixes decide/compute/effect
│   ├── ProfileStore.luau       session-locked DataStore wrapper             [!] lock rule x3, setup does 3 things
│   ├── Replication.luau        WalletSyncEvent server side
│   └── Validation.luau         pure amount/result checks
├── client/                     StarterPlayerScripts.Client
│   ├── init.client.luau        bootstrap: WalletSyncEvent -> WalletController, mounts WalletGui
│   ├── WalletController.luau   read-only wallet mirror + change signal
│   └── WalletGui.luau          currency panel                               [!] mount() is a god function
└── shared/                     ReplicatedStorage.EconomyShared
    ├── Constants.luau
    ├── CurrencyConfig.luau     currency registry
    └── Types.luau
```

Dependency graph (arrows point at what is required):

```
consumers ──> EconomyProvider ──> CurrencyService ──> Validation ──> Constants
                     │                   ├──────────> ProfileStore ──> Constants, Types
                     │                   ├──────────> Replication ───> Constants, Types
                     │                   └──────────> CurrencyConfig ─> Constants, Types
                     └──────────> CurrencyConfig
init.server ──> CurrencyService, ProfileStore, Replication, CurrencyConfig, Constants
init.client ──> WalletController, WalletGui, Constants
WalletGui ────> WalletController, CurrencyConfig, Types
WalletController ──> CurrencyConfig, Types
```

No cycles and no upward edges. Highest fan-in: `Constants`, `Types`, `CurrencyConfig` (shared
primitives, as expected). Highest fan-out: `init.server` (composition root, as expected) and
`CurrencyService`. [!] The fact "base currencies are coin, copper, silver, gold" is written in both
`CurrencyConfig` and the `init.server` boot log.

Test coverage: none. There is no test runner, Luau compiler or linter in the repository, so every
step below is proven by reading.

## 3. Target structure

```
src/
├── server/        authoritative server side; one public entry module
│   ├── EconomyAPI.luau         THE public entry point for server consumers (new home of the facade)
│   ├── EconomyProvider.luau    thin forwarder: returns EconomyAPI (kept so old requires work)
│   ├── CurrencyService.luau    sessions + mutation; pure balance computation split from effects
│   ├── ProfileStore.luau       persistence; one lock-ownership rule; setup split into steps
│   ├── Replication.luau        unchanged
│   ├── Validation.luau         unchanged
│   └── init.server.luau        composition root; boot log derived from CurrencyConfig
├── client/        read-only observation and display
│   ├── WalletGui.luau          mount() delegates row building and query matching to helpers
│   └── (others unchanged)
└── shared/        server/client contract (unchanged)
```

## 4. Steps

1. **Central API.** Files: `src/server/EconomyAPI.luau` (new), `src/server/EconomyProvider.luau`.
   Move the facade body into `EconomyAPI`, add exported types and a `currencyExists` proxy for the
   public `CurrencyConfig.exists`; `EconomyProvider` becomes `return require(EconomyAPI)`. Risk: low.
   Proof: the forwarder returns the very same table, so `EconomyProvider.x == EconomyAPI.x` for every
   existing function, and each function body is copied unchanged.
2. **One lock-ownership rule.** File: `src/server/ProfileStore.luau`. Extract
   `isHeldByAnotherServer(lock)` and use it at the three call sites. Risk: low. Proof: the helper's
   body is the exact expression that was repeated, with the same evaluation order.
3. **Split `ProfileStore.setup`.** Same file. Move the auto-save loop into `startAutoSave()` and the
   BindToClose body into `bindCloseHandler()`; `setup` calls them in the same order after the same
   `started` guard. Risk: low. Proof: code moved verbatim; `ProfileStore.save`/`release` are read
   from the module table at run time, as before.
4. **Pure balance computation.** File: `src/server/CurrencyService.luau`. Extract
   `computeBalance(current, delta, max)` (validate amount, add, validate result) from `applyDelta`,
   which keeps the session/definition lookup and the write + replicate effects. Risk: low. Proof:
   the check order (session, currency, amount, result) and every reason string are unchanged.
5. **Split `WalletGui.mount` (first slice).** File: `src/client/WalletGui.luau`. Extract
   `matchesQuery(definition, query)` and `createRow(definition, parent)`. Risk: low. Proof:
   instance properties set in the same order on the same instances; filter expression moved verbatim.
6. **One home for base currency names.** File: `src/server/init.server.luau`. Build the boot log
   from `CurrencyConfig.all()` filtered on `isBase`. Risk: low. Proof: the base list is
   coin, copper, silver, gold in insertion order, so the printed string is identical.
7. **Docs.** `wiki/information/api.md` and `README.md` name `EconomyAPI` as the entry point.
8. *(later)* Finish splitting `WalletGui.mount` into panel/controls/launcher builders.
9. *(later)* Replace the `sign` flag in `applyDelta` with a signed delta computed by each caller.

## 5. Examples

Lock ownership, before (three copies):

```luau
if current.lock ~= nil and current.lock.jobId ~= SERVER_ID and isLockLive(current.lock) then
	return nil
end
```

After (one home):

```luau
local function isHeldByAnotherServer(lock: Lock?): boolean
	return lock ~= nil and lock.jobId ~= SERVER_ID and isLockLive(lock)
end

if isHeldByAnotherServer(current.lock) then
	return nil
end
```

Central API, before (`EconomyProvider.luau` held the facade) and after:

```luau
-- src/server/EconomyProvider.luau
return require(script.Parent:WaitForChild("EconomyAPI"))
```

Pure computation split from effects in `CurrencyService`:

```luau
local function computeBalance(current: number, amount: number, sign: number, max: number): (number?, string?)
	local amountOk, amountReason = Validation.checkAmount(amount)
	if not amountOk then
		return nil, amountReason
	end
	local result = current + (sign * amount)
	local resultOk, resultReason = Validation.checkResult(result, max)
	if not resultOk then
		return nil, resultReason
	end
	return result, nil
end
```

## 6. Not changing

- **Bootstrap requires `CurrencyService` directly.** `init.server` is the composition root and needs
  `bindSession`/`unbindSession`, which are deliberately not public; routing it through `EconomyAPI`
  would make lifecycle calls public. Left as is.
- **Wallet back-fill in `CurrencyService.bindSession`.** It overlaps with `ProfileStore`'s reconcile,
  but it also covers a currency registered after load; removing it could change behaviour.
- **`"EconomyShared"` literal in every module.** It is the Rojo mount name used to find `Constants`
  itself, so it cannot live in `Constants`.
- **`Types.luau` returns `nil`.** Only its types are consumed; changing the return value is outside a
  structure refactor.
- **`Validation`, `Replication`, `WalletController`, `Constants`, `CurrencyConfig`.** Each already has
  one responsibility and no duplicated facts.
- **Client payload parsing in `init.client`.** Small, guarded, single-purpose handler.
- **Optimization.** No measurement exists, so nothing is changed for performance.
