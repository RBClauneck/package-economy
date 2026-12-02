--!strict
-- EconomyProvider is the former public entry point of the economy package.
-- The facade now lives in EconomyAPI; this module only forwards to it so
-- existing `require(...EconomyProvider)` calls keep working and receive the
-- very same module table. New code should require EconomyAPI directly.

return require(script.Parent:WaitForChild("EconomyAPI"))
