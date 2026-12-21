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
preview.Font = Enum.Font.GothamBlack
preview.TextSize = 18
preview.Text = "PTS   00"
preview.TextXAlignment = Enum.TextXAlignment.Left
preview.ClipsDescendants = true
local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 16)
padding.Parent = preview
preview.BorderSizePixel = 0
preview.Parent = sample.Frame

local rounded = Instance.new("UICorner")
rounded.CornerRadius = UDim.new(0, 8)
rounded.Parent = preview

local function courtLine(x, y, width, height, radius)
    local shape = Instance.new("Frame")
    shape.Size = UDim2.fromOffset(width, height)
    shape.Position = UDim2.new(1, x, 0.5, y)
    shape.BackgroundTransparency = 1
    shape.Parent = preview
    local outline = Instance.new("UIStroke")
    outline.Transparency = 0.52
    outline.Color = Color3.new(1, 1, 1)
    outline.Thickness = 1.5
    outline.Parent = shape
    if radius then
        local curve = Instance.new("UICorner")
        curve.CornerRadius = UDim.new(0, radius)
        curve.Parent = shape
    end
    return shape
end
local arc = courtLine(-130, -106, 212, 212, 106)
local lane = courtLine(-80, -26, 82, 52)
local circle = courtLine(-100, -20, 40, 40, 20)
local rim = courtLine(-30, -6, 12, 12, 6)
local function fitCourt()
    for _, shape in ipairs({arc, lane, circle, rim}) do
        shape.Visible = preview.AbsoluteSize.X >= 320
    end
end
preview:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCourt)
fitCourt()

window:Track(function()
    preview.BackgroundColor3 = window.Accent:Lerp(Color3.fromHex("10141D"), 0.47)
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
    preview.Text = string.format("PTS   %02d", presses)
end)
buttons:Button("Reset counter", function()
    presses = 0
    window.Footer.Text = "Button presses: 0"
    preview.Text = "PTS   00"
end)
buttons:Button("Unload UI", function()
    window:Destroy()
    environment.NewBasketDemoWindow = nil
end)

window:AddSettings()
window:AddConfigs("NewBasketUI.json")
