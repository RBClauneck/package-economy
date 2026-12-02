--!strict
-- EconomyAPI is the central, public entry point of the economy package. Trusted
-- server modules (Market, Trading, Rewards, ...) and scripts in other packages
-- require this one module to use the economy. It is a thin facade over the
-- library's internal modules (CurrencyService, CurrencyConfig) so callers never
-- need to know that persistence, replication, and validation live in separate
-- files — they call a function here and the library does the rest.
--
-- Client is zero trust: everything below only makes sense as a server-side
-- call. The client never requires this module; it reads state through
-- WalletController instead (see src/client/WalletController.luau) and the
-- server remains the only side that ever decides a balance.
--
-- EconomyProvider (the former entry point) forwards here, so existing
-- requires of EconomyProvider keep working.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EconomyShared = ReplicatedStorage:WaitForChild("EconomyShared")

local CurrencyConfig = require(EconomyShared:WaitForChild("CurrencyConfig"))
local Types = require(EconomyShared:WaitForChild("Types"))
local CurrencyService = require(script.Parent:WaitForChild("CurrencyService"))

export type CurrencyId = Types.CurrencyId
export type Wallet = Types.Wallet
export type MutationResult = Types.MutationResult
export type CurrencyDefinition = Types.CurrencyDefinition
export type CustomCurrencyOptions = CurrencyConfig.CustomCurrencyOptions

local EconomyAPI = {}

-- Adds `amount` of `currency` to the player. Validated against overflow and
-- the currency ceiling. Safe for any trusted server caller.
function EconomyAPI.addMoney(userId: number, currency: CurrencyId, amount: number): MutationResult
	return CurrencyService.addMoney(userId, currency, amount)
end

-- Removes `amount` of `currency`. Fails (without mutating) when the player
-- lacks sufficient funds.
function EconomyAPI.minusMoney(userId: number, currency: CurrencyId, amount: number): MutationResult
	return CurrencyService.minusMoney(userId, currency, amount)
end

-- Reads a single balance. Returns nil if the player has no session or the
-- currency is unknown.
function EconomyAPI.getBalance(userId: number, currency: CurrencyId): number?
	return CurrencyService.getBalance(userId, currency)
end

-- Returns the player's whole wallet, or nil if they have no active session.
function EconomyAPI.getWallet(userId: number): Wallet?
	return CurrencyService.getWallet(userId)
end

-- Convenience guard for purchase flows: true only when the player can
-- afford `amount` of `currency`. Not atomic — still rely on minusMoney's
-- result as the source of truth (it re-checks atomically).
function EconomyAPI.canAfford(userId: number, currency: CurrencyId, amount: number): boolean
	return CurrencyService.canAfford(userId, currency, amount)
end

-- Registers a custom currency. Must be called at boot, before any profile
-- loads. Also register the same currency on the client so the UI can label
-- it (see wiki/information/api.md).
function EconomyAPI.registerCurrency(options: CustomCurrencyOptions): CurrencyDefinition
	return CurrencyConfig.register(options)
end

-- Returns the definition for a currency, or nil if it is not registered.
function EconomyAPI.getCurrencyDefinition(id: CurrencyId): CurrencyDefinition?
	return CurrencyConfig.get(id)
end

-- Returns true when a currency id is registered.
function EconomyAPI.currencyExists(id: CurrencyId): boolean
	return CurrencyConfig.exists(id)
end

-- Returns the frozen, insertion-ordered list of every registered currency.
function EconomyAPI.getAllCurrencies(): { CurrencyDefinition }
	return CurrencyConfig.all()
end

return EconomyAPI
