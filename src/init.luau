
return {

	-- Reactive components --
	computed = require(script.computed),
	source = require(script.source),
	effect = require(script.effect),
	batch = require(script.batch),
	spring = require(script.spring),
	pulse = require(script.pulse),

	-- Immediate components --
	scope = require(script.scope),
	use = require(script.use),
	warp = require(script.warp),
	close = require(script.close),

	-- Roblox components --
	clone = require(script:FindFirstChild('clone')),
	create = require(script.create),

}