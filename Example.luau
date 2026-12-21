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

local settings = window:AddSettings()
window:Track(function()
    window.Navigation.Visible = false
    window.Content.Position = UDim2.fromOffset(0, 0)
    window.Content.Size = UDim2.fromScale(1, 1)
end)
window:AddConfigs("NewBasketUI.json")
settings:Section("Session"):Button("Unload UI", function()
    window:Destroy()
    environment.NewBasketDemoWindow = nil
end)
