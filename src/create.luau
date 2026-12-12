
const Library = script.Parent
const world = require(Library.world)
const use = require(Library.use)


local function create(class: string)
	const built = Instance.new(class)
	return use(built)
end


return create :: typeof(Instance.new)