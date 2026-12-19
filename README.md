# Loom

Loom is an immediate-reactive UI library for Roblox. Create instances with ordinary Luau, then use reactive values to update just the properties that change.

## Quick start

Place the `Loom` ModuleScript from [Loom.rbxm](./Loom.rbxm) in `ReplicatedStorage`. Add a `ScreenGui` to `StarterGui` and put this `LocalScript` inside it.

```luau
local Loom = require(game:GetService("ReplicatedStorage").Loom)

local counter = Loom.warp(function()
    local clicks = Loom.source(0)

    local button = Loom.create("TextButton")
    button.Size = UDim2.fromOffset(160, 48)
    button.Position = UDim2.fromOffset(24, 24)
    button.Parent = script.Parent

    Loom.effect(function()
        button.Text = `Clicks: {clicks:get()}`
    end)

    Loom.use(button.Activated:Connect(function()
        clicks:set(clicks:get() + 1)
    end))
end)
```

The button starts at **Clicks: 0**. Each click updates the source. Because the effect reads `clicks:get()`, it runs again and updates the text. The button and its connection stay in place.

When you're done with the counter, call `Loom.close(counter)` in the same script. Loom destroys the button created with `Loom.create` and disconnects the event registered with `Loom.use`.

## Choosing what updates

- Use `Loom.warp` for setup that should stay in place. Reading a source directly inside a warp won't make the warp rerun.
- Use `Loom.effect` to update an existing property, like the button text above.
- Use `Loom.scope` when a change should rebuild part of the UI. It tracks the values it reads and cleans up its instances and connections before running again.

Keep these callbacks synchronous. If you need to wait for an instance, do it before setup.
