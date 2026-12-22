const ContextActionService = game:GetService("ContextActionService")

const computed = require(script.computed)
const source = require(script.source)

export type computed<A> = computed.computed<A>
export type source<A> = source.source<A>
export type scope = {any}

return {

	-- Reactive components --
	computed = computed,
	source = source,
	effect = require(script.effect),
	batch = require(script.batch),
	spring = require(script.spring),
	pulse = require(script.pulse),
	push = require(script.push),
	peek = require(script.peek),

	-- Immediate components --
	scope = require(script.scope),
	use = require(script.use),
	warp = require(script.warp),
	close = require(script.close),

	-- Roblox components --
	clone = require(script:FindFirstChild('clone')),
	create = require(script.create),

}