-- NewBasket UI library.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local UI = {}
local Window = {}
local Tab = {}
local Section = {}
Window.__index = Window
Tab.__index = Tab
Section.__index = Section

local themeNames = {"Hybrid", "Midnight", "Carbon", "Frost", "Courtside", "Slate"}
local palettes = {
    Hybrid = {"AB8AFF", "101015", "16161C", "19191F", 12},
    Midnight = {"9370FF", "101015", "16161E", "19191F", 15},
    Carbon = {"FF5858", "111111", "171717", "191919", 2},
    Frost = {"89CEFF", "182435", "202D3E", "29384A", 20},
    Courtside = {"FF8A42", "101114", "15171B", "191B20", 6},
    Slate = {"65D6AE", "101113", "151619", "151619", 8},
}

local function new(class, parent, properties)
    local object = Instance.new(class)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return new("UICorner", parent, {CornerRadius = UDim.new(0, radius)})
end

local function list(parent, gap)
    return new("UIListLayout", parent, {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, gap),
    })
end

local function label(parent, text, size)
    return new("TextLabel", parent, {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(239, 239, 245),
        Font = Enum.Font.GothamMedium,
        TextSize = size or 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end

local function button(parent, text)
    return new("TextButton", parent, {
        Text = text,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(225, 225, 235),
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
    })
end

function UI.GetThemes()
    return table.clone(themeNames)
end

function UI:Window(options)
    options = options or {}
    local player = Players.LocalPlayer
    local parent = options.Parent or CoreGui
    local remembered = player:GetAttribute("NewBasketUITheme")
    local self = setmetatable({
        Theme = palettes[remembered] and remembered or options.Theme or "Hybrid",
        Tabs = {},
        Connections = {},
        Refresh = {},
        Animations = true,
        Compact = false,
    }, Window)
    self.Gui = new("ScreenGui", parent, {
        Name = options.Title or "NewBasketUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    self.Frame = new("Frame", self.Gui, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(720, 538),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    local scale = new("UIScale", self.Frame, {})
    local function fit()
        local camera = Workspace.CurrentCamera
        if camera then
            local size = camera.ViewportSize
            scale.Scale = math.clamp(math.min((size.X - 24) / 720, (size.Y - 36) / 538), 0.1, 1)
        end
    end
    fit()
    local cameraConnection
    local function watchCamera()
        if cameraConnection then cameraConnection:Disconnect() end
        if Workspace.CurrentCamera then
            cameraConnection = Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
        end
        fit()
    end
    watchCamera()
    self:Connect(Workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
    self.CameraCleanup = function()
        if cameraConnection then cameraConnection:Disconnect() end
    end
    self.WindowCorner = corner(self.Frame, 12)
    new("UIStroke", self.Frame, {Color = Color3.fromRGB(60, 60, 70), Thickness = 1})
    local logo = new("Frame", self.Frame, {
        Position = UDim2.fromOffset(21, 16), Size = UDim2.fromOffset(28, 28),
        BorderSizePixel = 0, Rotation = 30,
    })
    corner(logo, 14)
    for _, angle in ipairs({0, 90}) do
        new("Frame", logo, {
            Position = UDim2.fromOffset(13, 0), Size = UDim2.fromOffset(2, 28),
            Rotation = angle, BackgroundColor3 = Color3.fromHex("14141A"), BorderSizePixel = 0,
        })
    end
    for _, offset in ipairs({4, 18}) do
        local seam = new("Frame", logo, {
            Position = UDim2.fromOffset(offset, 4), Size = UDim2.fromOffset(6, 20),
            BackgroundTransparency = 1,
        })
        corner(seam, 3)
        new("UIStroke", seam, {Color = Color3.fromHex("14141A"), Thickness = 1.5})
    end
    self.Logo = logo
    local title = label(self.Frame, options.Title or "NewBasket", 19)
    title.Position = UDim2.fromOffset(60, 0)
    title.Size = UDim2.new(1, -100, 0, 60)
    title.Font = Enum.Font.GothamBold
    local minimize = button(self.Frame, "−")
    minimize.Position = UDim2.new(1, -55, 0, 12)
    minimize.Size = UDim2.fromOffset(40, 36)
    self.Body = new("Frame", self.Frame, {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 60),
        Size = UDim2.new(1, 0, 1, -100),
    })
    self.Navigation = new("Frame", self.Body, {
        Size = UDim2.new(0, 168, 1, 0),
        BorderSizePixel = 0,
    })
    new("UIPadding", self.Navigation, {
        PaddingTop = UDim.new(0, 14), PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    })
    self.NavigationLayout = list(self.Navigation, 6)
    self.Content = new("Frame", self.Body, {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(168, 0),
        Size = UDim2.new(1, -168, 1, 0),
    })
    self.Footer = label(self.Frame, "●  Default profile", 12)
    self.Footer.Position = UDim2.new(0, 22, 1, -40)
    self.Footer.Size = UDim2.new(1, -44, 0, 40)
    self.Footer.TextColor3 = Color3.fromHex("ACACBA")
    for _, position in ipairs({UDim2.fromOffset(0, -1), UDim2.new(0, 0, 1, 0)}) do
        new("Frame", self.Body, {
            Position = position, Size = UDim2.new(1, 0, 0, 1),
            BackgroundTransparency = 0.91, BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0, ZIndex = 3,
        })
    end
    minimize.Activated:Connect(function()
        self.Body.Visible = not self.Body.Visible
        self.Footer.Visible = self.Body.Visible
        self.Frame.Size = UDim2.fromOffset(720, self.Body.Visible and 538 or 60)
        minimize.Text = self.Body.Visible and "−" or "+"
    end)
    self:Connect(UserInputService.InputBegan, function(input, processed)
        if not processed and input.KeyCode == (options.Keybind or Enum.KeyCode.F8) then
            self.Gui.Enabled = not self.Gui.Enabled
        end
    end)
    self:SetTheme(self.Theme)
    return self
end

function Window:Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function Window:Track(callback)
    table.insert(self.Refresh, callback)
    callback()
end

function Window:SetTheme(name)
    local palette = palettes[name]
    assert(palette, "Unknown theme: " .. tostring(name))
    self.Theme = name
    self.Accent = Color3.fromHex(palette[1])
    self.Logo.BackgroundColor3 = self.Accent
    self.Panel = Color3.fromHex(palette[4])
    self.Radius = palette[5]
    self.Frame.BackgroundColor3 = Color3.fromHex(palette[2])
    self.Navigation.BackgroundColor3 = Color3.fromHex(palette[3])
    self.WindowCorner.CornerRadius = UDim.new(0, self.Radius)
    local horizontal = name == "Carbon" or name == "Frost"
    local sidebar = name == "Midnight" and 190 or 168
    self.NavigationLayout.FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
    self.Navigation.Size = horizontal and UDim2.new(1, 0, 0, 58) or UDim2.new(0, sidebar, 1, 0)
    self.Content.Position = horizontal and UDim2.fromOffset(0, 58) or UDim2.fromOffset(sidebar, 0)
    self.Content.Size = horizontal and UDim2.new(1, 0, 1, -58) or UDim2.new(1, -sidebar, 1, 0)
    for _, tab in ipairs(self.Tabs) do
        tab.Button.Size = horizontal and UDim2.fromOffset(126, 36) or UDim2.new(1, 0, 0, 42)
    end
    Players.LocalPlayer:SetAttribute("NewBasketUITheme", name)
    for _, callback in ipairs(self.Refresh) do callback() end
end

function Window:Destroy()
    self.CameraCleanup()
    for _, connection in ipairs(self.Connections) do connection:Disconnect() end
    self.Gui:Destroy()
    table.clear(self.Connections)
    table.clear(self.Refresh)
end

function Window:Tab(name)
    local tab = setmetatable({Window = self, Name = name, Controls = {}}, Tab)
    tab.Button = button(self.Navigation, name)
    tab.Button.TextXAlignment = Enum.TextXAlignment.Left
    new("UIPadding", tab.Button, {PaddingLeft = UDim.new(0, 16)})
    tab.Button.TextColor3 = Color3.fromHex("AAAAB6")
    local function hover(active)
        if self.SelectedTab == tab then return end
        TweenService:Create(tab.Button, TweenInfo.new(self.Animations and 0.12 or 0), {
            BackgroundTransparency = active and 0.92 or 1,
        }):Play()
    end
    tab.Button.MouseEnter:Connect(function() hover(true) end)
    tab.Button.MouseLeave:Connect(function() hover(false) end)
    tab.Button.Size = self.NavigationLayout.FillDirection == Enum.FillDirection.Horizontal
        and UDim2.fromOffset(126, 36) or UDim2.new(1, 0, 0, 42)
    corner(tab.Button, 7)
    tab.Page = new("Frame", self.Content, {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
    })
    local heading = label(tab.Page, name, 25)
    heading.Position = UDim2.fromOffset(24, 12)
    heading.Size = UDim2.new(1, -160, 0, 40)
    heading.Font = Enum.Font.GothamBold
    local reset = button(tab.Page, "↺  Reset defaults")
    reset.TextColor3 = Color3.fromHex("AAAAB6")
    tab.Reset = reset
    reset.AnchorPoint = Vector2.new(1, 0)
    reset.Position = UDim2.new(1, -18, 0, 12)
    reset.Size = UDim2.fromOffset(124, 40)
    reset.Activated:Connect(function()
        for _, control in ipairs(tab.Controls) do control:Reset() end
    end)
    tab.Scroll = new("ScrollingFrame", tab.Page, {
        Position = UDim2.fromOffset(20, 60),
        Size = UDim2.new(1, -38, 1, -64),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
    })
    list(tab.Scroll, 14)
    table.insert(self.Tabs, tab)
    local function select()
        self.SelectedTab = tab
        for _, other in ipairs(self.Tabs) do
            other.Page.Visible = other == tab
            other.Button.BackgroundTransparency = other == tab and 0.82 or 1
            other.Button.TextColor3 = other == tab and self.Accent or Color3.fromRGB(175, 175, 188)
        end
    end
    tab.Button.Activated:Connect(select)
    self:Track(function()
        tab.Button.BackgroundColor3 = self.Accent
        if self.SelectedTab == tab then tab.Button.TextColor3 = self.Accent end
    end)
    if not self.SelectedTab then select() end
    return tab
end

function Tab:Section(name)
    local window = self.Window
    local section = setmetatable({Window = window, Tab = self, Name = name}, Section)
    section.Frame = new("Frame", self.Scroll, {
        Size = UDim2.new(1, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
    })
    local rounded = corner(section.Frame, window.Radius)
    local outline = new("UIStroke", section.Frame, {
        Color = Color3.new(1, 1, 1), Transparency = 0.92,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    new("UIPadding", section.Frame, {
        PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16),
        PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
    })
    list(section.Frame, 2)
    local title = label(section.Frame, name, 15)
    title.Font = Enum.Font.GothamBold
    title.Size = UDim2.new(1, 0, 0, 40)
    new("Frame", title, {
        Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.91,
        BorderSizePixel = 0,
    })
    window:Track(function()
        outline.Enabled = window.Theme ~= "Slate"
        section.Frame.BackgroundTransparency = window.Theme == "Slate" and 1 or 0
        section.Frame.BackgroundColor3 = window.Panel
        rounded.CornerRadius = UDim.new(0, window.Radius)
    end)
    return section
end

function Section:Row(name)
    local row = new("Frame", self.Frame, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 45),
    })
    local description = label(row, name)
    description.Size = UDim2.new(0.5, 0, 1, 0)
    self.Window:Track(function()
        row.Size = UDim2.new(1, 0, 0, self.Window.Compact and 36 or 45)
    end)
    return row
end

function Section:Toggle(options)
    local window = self.Window
    local row = self:Row(options.Name)
    local switch = button(row, "")
    switch.AnchorPoint = Vector2.new(1, 0.5)
    switch.Position = UDim2.fromScale(1, 0.5)
    switch.Size = UDim2.fromOffset(36, 20)
    switch.BackgroundTransparency = 0
    corner(switch, 10)
    local knob = new("Frame", switch, {
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        Size = UDim2.fromOffset(14, 14),
    })
    corner(knob, 7)
    local control = {Value = options.Default == true}
    local function render()
        switch.BackgroundColor3 = control.Value and window.Accent or Color3.fromRGB(68, 68, 79)
        local position = UDim2.fromOffset(control.Value and 19 or 3, 3)
        if window.Animations then
            TweenService:Create(knob, TweenInfo.new(0.12), {Position = position}):Play()
        else
            knob.Position = position
        end
    end
    function control:Set(value)
        self.Value = value == true
        render()
        if options.Callback then options.Callback(self.Value) end
    end
    function control:Reset() self:Set(options.Default) end
    switch.Activated:Connect(function() control:Set(not control.Value) end)
    window:Track(render)
    control.Key = options.Id or table.concat({self.Tab.Name, self.Name, options.Name}, "/")
    table.insert(self.Tab.Controls, control)
    return control
end

function Section:Slider(options)
    local window = self.Window
    local minimum, maximum = options.Min or 0, options.Max or 100
    local step = options.Step or 1
    assert(maximum > minimum and step > 0, "Invalid slider range")
    local row = self:Row(options.Name)
    local track = button(row, "")
    track.AnchorPoint = Vector2.new(0, 0.5)
    track.Position = UDim2.new(0.49, 0, 0.5, 0)
    track.Size = UDim2.new(0.51, -64, 0, 28)
    local rail = new("Frame", track, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.new(1, 0, 0, 5), BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(63, 63, 73),
    })
    corner(rail, 3)
    local fill = new("Frame", rail, {BorderSizePixel = 0})
    corner(fill, 3)
    local knob = new("Frame", rail, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    })
    corner(knob, 7)
    local box = new("TextBox", row, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(52, 28), ClearTextOnFocus = false,
        BackgroundColor3 = Color3.fromRGB(30, 30, 38),
        TextColor3 = Color3.fromRGB(239, 239, 245), TextSize = 14,
        Font = Enum.Font.GothamMedium, BorderSizePixel = 0,
    })
    corner(box, 5)
    local control = {}
    local function render()
        local fraction = (control.Value - minimum) / (maximum - minimum)
        fill.Size = UDim2.fromScale(fraction, 1)
        fill.BackgroundColor3 = window.Accent
        knob.Position = UDim2.fromScale(fraction, 0.5)
        box.Text = string.format("%.8g", control.Value)
    end
    local function set(value, notify)
        control.Value = math.clamp(minimum + math.round((value - minimum) / step) * step, minimum, maximum)
        render()
        if notify and options.Callback then options.Callback(control.Value) end
    end
    function control:Set(value) set(value, true) end
    function control:Reset() self:Set(options.Default or minimum) end
    set(options.Default or minimum, false)
    local dragging
    local function update(x)
        if track.AbsoluteSize.X == 0 then return end
        local fraction = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        control:Set(minimum + fraction * (maximum - minimum))
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = input
            update(input.Position.X)
        end
    end)
    window:Connect(UserInputService.InputChanged, function(input)
        if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseMovement and dragging.UserInputType == Enum.UserInputType.MouseButton1) then
            update(input.Position.X)
        end
    end)
    window:Connect(UserInputService.InputEnded, function(input)
        if input == dragging then dragging = nil end
    end)
    box.FocusLost:Connect(function() control:Set(tonumber(box.Text) or control.Value) end)
    window:Track(render)
    control.Key = options.Id or table.concat({self.Tab.Name, self.Name, options.Name}, "/")
    table.insert(self.Tab.Controls, control)
    return control
end

function Section:Button(name, callback)
    local action = button(self.Frame, name)
    action.Size = UDim2.new(1, 0, 0, 36)
    action.BackgroundTransparency = 0.85
    corner(action, 6)
    action.Activated:Connect(callback)
    self.Window:Track(function()
        action.BackgroundColor3 = self.Window.Accent
        action.TextColor3 = self.Window.Accent
    end)
    return action
end

function Window:AddSettings()
    local window = self
    local settings = self:Tab("Settings")
    local appearance = settings:Section("Appearance")
    appearance:Toggle({Name = "Compact rows", Default = false, Callback = function(value)
        window.Compact = value
        for _, callback in ipairs(window.Refresh) do callback() end
    end})
    appearance:Toggle({Name = "Animations", Default = true, Callback = function(value)
        window.Animations = value
    end})
    local themes = settings:Section("Theme")
    local themeGrid = new("Frame", themes.Frame, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 84),
    })
    new("UIGridLayout", themeGrid, {
        CellSize = UDim2.new(1/3, -6, 0, 36),
        CellPadding = UDim2.fromOffset(8, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    for _, name in ipairs(themeNames) do
        local action = themes:Button(name, function() window:SetTheme(name) end)
        action.Parent = themeGrid
        local swatch = new("Frame", action, {
            Position = UDim2.new(0, 10, 0.5, -4), Size = UDim2.fromOffset(8, 8),
            BackgroundColor3 = Color3.fromHex(palettes[name][1]), BorderSizePixel = 0,
        })
        corner(swatch, 4)
        window:Track(function()
            action.Text = window.Theme == name and name .. "  ✓" or name
            action.BackgroundTransparency = window.Theme == name and 0.78 or 0.95
        end)
    end
    return settings
end

function Window:AddConfigs(filename)
    local tab = self:Tab("Configs")
    tab.Reset.Visible = false
    local section = tab:Section("Profiles")
    local status = label(section.Frame, "Select a profile", 13)
    status.Size = UDim2.new(1, 0, 0, 32)
    local stored = {profiles = {}}
    local selected = "Default"
    local slots = {}
    local function selectSlot(name)
        selected = name
        for slot, action in pairs(slots) do
            action.BackgroundTransparency = slot == selected and 0.78 or 0.96
            local suffix = stored.profiles[slot] and "" or "   ·   Empty"
            if stored.active == slot then suffix = "   ·   Auto Load" end
            action.Text = slot .. suffix
        end
        status.Text = "Selected " .. selected
    end
    for _, name in ipairs({"Default", "Profile 2", "Profile 3"}) do
        slots[name] = section:Button(name, function() selectSlot(name) end)
    end
    selectSlot(selected)
    if not (isfile and readfile and writefile) then
        status.Text = "File storage unavailable"
        return tab
    end
    local ok, data = pcall(function()
        if isfile(filename) then
            return HttpService:JSONDecode(readfile(filename))
        end
        return stored
    end)
    if not ok or type(data) ~= "table" or type(data.profiles) ~= "table" then
        status.Text = "Unable to read profiles"
        return tab
    end
    stored = data
    local function persist(nextData)
        local saved = pcall(function()
            local json = HttpService:JSONEncode(nextData)
            writefile(filename, json)
            assert(readfile(filename) == json)
        end)
        if saved then
            stored = nextData
            selectSlot(selected)
        end
        return saved
    end
    local function save()
        local profile = {theme = self.Theme, values = {}}
        for _, page in ipairs(self.Tabs) do
            for _, control in ipairs(page.Controls) do
                profile.values[control.Key] = control.Value
            end
        end
        local nextData = {active = stored.active, profiles = table.clone(stored.profiles)}
        nextData.profiles[selected] = profile
        if persist(nextData) then
            self.Footer.Text = "●  " .. selected
            status.Text = "Saved " .. selected
        else
            status.Text = "Save failed"
        end
    end
    local function loadProfile()
        local profile = stored.profiles[selected]
        if not profile then
            status.Text = "This profile is empty"
            return
        end
        if type(profile) ~= "table" or not palettes[profile.theme] or type(profile.values) ~= "table" then
            status.Text = "Invalid profile"
            return
        end
        self:SetTheme(profile.theme)
        for _, page in ipairs(self.Tabs) do
            for _, control in ipairs(page.Controls) do
                local value = profile.values[control.Key]
                if type(value) == type(control.Value) then
                    control:Set(value)
                end
            end
        end
        self.Footer.Text = "●  " .. selected
        status.Text = "Loaded " .. selected
    end
    local actions = tab:Section("Actions")
    actions:Button("Save Config", save)
    actions:Button("Load Config", loadProfile)
    actions:Button("Set Auto Load", function()
        if not stored.profiles[selected] then
            status.Text = "Save this config first"
            return
        end
        local saved = persist({active = selected, profiles = stored.profiles})
        status.Text = saved and "Auto Load · " .. selected or "Save failed"
    end)
    actions:Button("Disable Auto Load", function()
        local saved = persist({profiles = stored.profiles})
        status.Text = saved and "Auto Load disabled" or "Save failed"
    end)
    selectSlot(slots[stored.active] and stored.active or "Default")
    if stored.active == selected and stored.profiles[selected] then loadProfile() end
    return tab
end

return UI
