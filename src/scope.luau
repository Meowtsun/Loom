
const Library = script.Parent
const world = require(Library.world)

export type scope = any


local function scope<A> (effect: A): scope
	local parent = world.getScope()
	local node = world.scope()

	if parent and parent.children then
		parent.children[node] = true
	end

	node.effect = effect
	world.evaluate(node)

	return node
end


return scope