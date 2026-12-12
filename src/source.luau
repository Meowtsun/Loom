
const Library = script.Parent
const world = require(Library.world)

type class = source<any>
export type source<A> = {
	read set: (this: source<A>, value: A) -> (A),
	read get: (this: source<A>) -> (A),
}


local function shouldUpdate(cached, incoming)
	if type(incoming) == 'table' then
		return true
	end

	return cached ~= incoming
end


local function set(this: class, value: any)
	if shouldUpdate(this.cached, value) then
		this.cached = value
		world.updateOutgoingOf(this)
	end

	return value
end


local function get(this: class)
	world.pushScopeInto(this)
	return this.cached
end


local function source<A> (value: A): source<A>
	local node = world.source(value)

	node.get = get
	node.set = set

	return node
end


return source