local libraryUrl = "https://raw.githubusercontent.com/Modder9021/NewBasket/main/NewBasketUI.luau"
local source = game:HttpGet(libraryUrl)
local loadLibrary, compileError = loadstring(source, "NewBasketUI")
assert(loadLibrary, compileError)
local UI = loadLibrary()

local environment = getgenv()
if environment.NewBasketDemoWindow then
    environment.NewBasketDemoWindow:Destroy()
end

local window = UI:Window({
    Title = "NewBasket",
    Parent = game:GetService("CoreGui"),
    Theme = "Hybrid",
    Keybind = Enum.KeyCode.F8,
})
environment.NewBasketDemoWindow = window

local display = window:Tab("Display")
local sample = display:Section("Live preview")
local preview = Instance.new("TextLabel")
preview.Name = "SamplePanel"
preview.Size = UDim2.new(1, 0, 0, 72)
preview.BackgroundTransparency = 0.1
preview.TextColor3 = Color3.new(1, 1, 1)
preview.Font = Enum.Font.GothamMedium
preview.TextSize = 18
preview.Text = "Sample panel"
preview.BorderSizePixel = 0
preview.Parent = sample.Frame

local rounded = Instance.new("UICorner")
rounded.CornerRadius = UDim.new(0, 8)
rounded.Parent = preview

window:Track(function()
    preview.BackgroundColor3 = window.Accent
end)

local controls = display:Section("Controls")
controls:Toggle({
    Name = "Show sample",
    Default = true,
    Callback = function(value)
        preview.Visible = value
    end,
})
controls:Slider({
    Name = "Width",
    Min = 40,
    Max = 100,
    Default = 100,
    Callback = function(value)
        preview.Size = UDim2.new(value / 100, 0, 0, 72)
    end,
})
controls:Slider({
    Name = "Opacity",
    Min = 0,
    Max = 100,
    Default = 90,
    Callback = function(value)
        preview.BackgroundTransparency = 1 - value / 100
    end,
})
controls:Slider({
    Name = "Text size",
    Min = 12,
    Max = 28,
    Default = 18,
    Callback = function(value)
        preview.TextSize = value
    end,
})

local actions = window:Tab("Buttons")
local buttons = actions:Section("Test buttons")
local presses = 0
buttons:Button("Count a press", function()
    presses += 1
    window.Footer.Text = "Button presses: " .. presses
    preview.Text = "Button presses: " .. presses
end)
buttons:Button("Reset counter", function()
    presses = 0
    window.Footer.Text = "Button presses: 0"
    preview.Text = "Sample panel"
end)
buttons:Button("Unload UI", function()
    window:Destroy()
    environment.NewBasketDemoWindow = nil
end)

window:AddSettings()
window:AddConfigs("NewBasketUI.json")
