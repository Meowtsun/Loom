
const Library = script.Parent
const world = require(Library.world)

type class = computed<any>
export type computed<A> = {
	read get: (this: computed<A>) -> (A),
}


local function get(this: class)
	world.pushScopeInto(this)
	return this.cached
end


local function computed<A> (effect: () -> (A)): computed<A>
	local node = world.node()

	node.effect = effect
	node.get = get
	world.evaluate(node)

	return node
end


return computed