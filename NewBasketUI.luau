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
        ScreenInsets = Enum.ScreenInsets.None,
        ClipToDeviceSafeArea = false,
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
    self.Keybind = options.Keybind or Enum.KeyCode.F8
    self.Frame.AnchorPoint = Vector2.zero
    local width, height = 720, 538
    local left, top
    local drag
    local function fit()
        local size = self.Gui.AbsoluteSize
        if size.X < 1 or size.Y < 1 then return end
        scale.Scale = math.min(1, size.X / 660, size.Y / 440)
        local w, h = size.X / scale.Scale, size.Y / scale.Scale
        width = math.min(width, w)
        height = math.min(height, h)
        local visibleHeight = self.Minimized and 60 or height
        left = math.clamp(left or (w - width) / 2, 150 - width, w - 100)
        top = math.clamp(top or (h - visibleHeight) / 2, 0, h - 54)
        self.Frame.Position = UDim2.fromOffset(left * scale.Scale, top * scale.Scale)
        self.Frame.Size = UDim2.fromOffset(width, visibleHeight)
    end
    self:Connect(self.Gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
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
    self.Border = new("UIStroke", self.Frame, {Transparency = 0.38, Thickness = 1.5})
    local band = new("Frame", self.Frame, {
        Size = UDim2.new(1, -44, 0, 2), Position = UDim2.fromOffset(22, 58),
        BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1),
    })
    self.Band = new("UIGradient", band, {
        Transparency = NumberSequence.new(0, 1),
    })
    for i = 1, 7 do
        local stripe = new("Frame", self.Frame, {
            Size = UDim2.fromOffset(7, 26), Position = UDim2.new(1, -179 + 13 * i, 0, 17),
            Rotation = 24, BorderSizePixel = 0, BackgroundTransparency = 0.96 - i * 0.11,
        })
        self:Track(function() stripe.BackgroundColor3 = self.Accent or Color3.new(1, 1, 1) end)
    end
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
    self.Title = title
    self.TitleText = title.Text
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
        self.Minimized = not self.Body.Visible
        fit()
        minimize.Text = self.Body.Visible and "−" or "+"
    end)
    self:Connect(UserInputService.InputBegan, function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
        if self.Binding then
            if input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode ~= Enum.KeyCode.Unknown then
                self.Keybind = input.KeyCode
            end
            self.Binding = false
            self.KeyButton.Text = self.Keybind.Name
            return
        end
        if not processed and input.KeyCode == self.Keybind then
            self.Gui.Enabled = not self.Gui.Enabled
            drag = nil
        end
    end)
    local pointer = new("Frame", self.Gui, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1, Visible = false, ZIndex = 30,
    })
    local function stroke(x, y, length, angle)
        for layer = 1, 2 do
            new("Frame", pointer, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
                Size = UDim2.fromOffset(length + (layer == 1 and 2 or 0), layer == 1 and 5 or 2),
                BackgroundColor3 = layer == 1 and Color3.new() or Color3.new(1, 1, 1),
                BorderSizePixel = 0, Rotation = angle, ZIndex = layer,
            })
        end
    end
    stroke(14, 14, 22, 0)
    for _, sign in ipairs({-1, 1}) do
        stroke(14 + sign * 8, 11, 9, sign * 45)
        stroke(14 + sign * 8, 17, 9, -sign * 45)
    end
    local hint = label(self.Gui, "", 14)
    hint.Visible = false
    hint.ZIndex = 29
    hint.BackgroundColor3 = Color3.fromHex("19191F")
    hint.BackgroundTransparency = 0.05
    hint.TextXAlignment = Enum.TextXAlignment.Center
    hint.Size = UDim2.fromOffset(110, 30)
    corner(hint, 6)
    local previousIcon
    local function restore()
        pointer.Visible = false
        hint.Visible = false
        if previousIcon ~= nil then
            UserInputService.MouseIconEnabled = previousIcon
            previousIcon = nil
        end
    end
    local function release()
        drag = nil
        restore()
    end
    self.ReleasePointer = release
    local hovered
    local function cursor(point, x, y, touch)
        if not x or (x == 0 and y == 0) then restore() return end
        if not touch then
            if previousIcon == nil then previousIcon = UserInputService.MouseIconEnabled end
            UserInputService.MouseIconEnabled = false
            pointer.Position = UDim2.fromOffset(point.X, point.Y)
            pointer.Rotation = x == 0 and 90 or x * y * 45
            pointer.Visible = true
        end
        if drag then
            local size = self.Gui.AbsoluteSize
            hint.Text = string.format("%d × %d", math.round(width * scale.Scale), math.round(height * scale.Scale))
            hint.Position = UDim2.fromOffset(math.max(0, math.min(point.X + 20, size.X - 110)),
                point.Y + 54 > size.Y and point.Y - 52 or point.Y + 20)
            hint.Visible = true
        end
    end
    local function resizeAxis(origin, length, delta, side, minimum, limit)
        if side == 0 then return origin, length end
        local nextLength = math.clamp(length + side * delta, minimum, limit)
        if side < 0 then return origin + length - nextLength, nextLength end
        return origin, nextLength
    end
    local function position(input)
        return Vector2.new(input.Position.X, input.Position.Y)
    end
    local function bind(name, x, y, offset, size)
        local handle = button(self.Frame, "")
        handle.Name = name
        handle.Position = offset
        handle.Size = size
        handle.ZIndex = name == "TitleDrag" and 10 or 12
        handle.Selectable = false
        local resizing = x ~= 0 or y ~= 0
        if resizing then
            local grip = new("Frame", handle, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(x == 0 and 34 or 2, y == 0 and 34 or 2),
                BorderSizePixel = 0, BackgroundTransparency = 0.48,
            })
            if x ~= 0 and y ~= 0 then
                grip.Size = UDim2.fromOffset(14, 2)
                grip.Rotation = -45 * x * y
            end
            corner(grip, 1)
            self:Track(function() grip.BackgroundColor3 = self.Accent or Color3.new(1, 1, 1) end)
            self.Body:GetPropertyChangedSignal("Visible"):Connect(function()
                handle.Visible = self.Body.Visible
            end)
            handle.MouseEnter:Connect(function()
                hovered = {area = handle, x = x, y = y}
                grip.BackgroundTransparency = 0
                if not drag then cursor(UserInputService:GetMouseLocation(), x, y, false) end
            end)
            handle.MouseLeave:Connect(function()
                grip.BackgroundTransparency = 0.48
                if hovered and hovered.area == handle then
                    hovered = nil
                    if not drag then restore() end
                end
            end)
        end
        handle.InputBegan:Connect(function(input)
            local touch = input.UserInputType == Enum.UserInputType.Touch
            if drag or not left or not self.Gui.Enabled then return end
            if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            drag = {input = input, start = position(input), x = x, y = y, touch = touch,
                left = left, top = top, width = width, height = height}
            cursor(UserInputService:GetMouseLocation(), x, y, touch)
        end)
    end
    bind("TitleDrag", 0, 0, UDim2.fromOffset(12, 12), UDim2.new(1, -72, 0, 48))
    for _, side in ipairs({-1, 1}) do
        local edge = side == 1 and UDim.new(1, -12) or UDim.new(0, 0)
        local inset = UDim.new(0, 28)
        bind(side == 1 and "Right" or "Left", side, 0, UDim2.new(edge, inset), UDim2.new(0, 12, 1, -56))
        bind(side == 1 and "Bottom" or "Top", 0, side, UDim2.new(inset, edge), UDim2.new(1, -56, 0, 12))
        for _, vertical in ipairs({-1, 1}) do
            local origin = UDim2.new(side == 1 and 1 or 0, side == 1 and -28 or 0,
                vertical == 1 and 1 or 0, vertical == 1 and -28 or 0)
            local name = (vertical == 1 and "Bottom" or "Top") .. (side == 1 and "Right" or "Left")
            bind(name, side, vertical, origin, UDim2.fromOffset(28, 28))
        end
    end
    self:Connect(UserInputService.InputChanged, function(input)
        if not self.Gui.Enabled then return end
        if drag and drag.touch then
            if input ~= drag.input then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not drag then
            if hovered then cursor(UserInputService:GetMouseLocation(), hovered.x, hovered.y, false) end
            return
        end
        local point = position(input)
        local delta = (point - drag.start) / scale.Scale
        local limit = self.Gui.AbsoluteSize / scale.Scale
        if drag.x == 0 and drag.y == 0 then
            left, top = drag.left + delta.X, drag.top + delta.Y
        else
            local dy = drag.y < 0 and math.max(delta.Y, -drag.top) or delta.Y
            left, width = resizeAxis(drag.left, drag.width, delta.X, drag.x, 650, limit.X)
            top, height = resizeAxis(drag.top, drag.height, dy, drag.y, 430, limit.Y)
        end
        fit()
        cursor(drag.touch and point or UserInputService:GetMouseLocation(), drag.x, drag.y, drag.touch)
    end)
    self:Connect(UserInputService.InputEnded, function(input)
        if drag and (input == drag.input or (not drag.touch and input.UserInputType == Enum.UserInputType.MouseButton1)) then
            release()
        end
    end)
    self:Connect(UserInputService.WindowFocusReleased, release)
    self:Connect(self.Gui:GetPropertyChangedSignal("Enabled"), release)
    self.Gui.Destroying:Connect(release)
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
    self.Border.Color = self.Accent
    self.Band.Color = ColorSequence.new(self.Accent, Color3.fromHex("F5D189"))
    local fonts = {
        Hybrid = Enum.Font.GothamBold, Midnight = Enum.Font.FredokaOne,
        Carbon = Enum.Font.Code, Frost = Enum.Font.GothamMedium,
        Courtside = Enum.Font.GothamBlack, Slate = Enum.Font.SourceSansSemibold,
    }
    self.Title.Font = fonts[name]
    self.Title.Text = (name == "Carbon" or name == "Courtside") and string.upper(self.TitleText) or self.TitleText
    self.Title.TextColor3 = name == "Courtside" and self.Accent or Color3.fromHex("F2F3F8")
    self.Panel = Color3.fromHex(palette[4])
    self.Radius = palette[5]
    self.Frame.BackgroundColor3 = Color3.fromHex(palette[2]):Lerp(Color3.fromHex("111214"), 0.4)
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
    self.ReleasePointer()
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
    local marker = new("Frame", tab.Button, {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -12, 0.5, 0),
    })
    corner(marker, 2)
    local function styleTab()
        marker.Visible = tab.Page.Visible
        marker.BackgroundColor3 = self.Accent
        marker.Rotation = self.Theme == "Courtside" and 14 or 0
        marker.Size = UDim2.fromOffset(self.Theme == "Carbon" and 2 or 4, 21)
        heading.Font = self.Title.Font
        heading.Text = self.Theme == "Courtside" and string.upper(name) or name
    end
    tab.Page:GetPropertyChangedSignal("Visible"):Connect(styleTab)
    self:Track(styleTab)
    heading.Position = UDim2.fromOffset(24, 12)
    heading.Size = UDim2.new(1, -160, 0, 40)
    heading.Font = self.Title.Font
    local reset = button(tab.Page, "Reset defaults")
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
        outline.Enabled = false
        title.TextColor3 = window.Accent
        title.Text = string.upper(name)
        title.TextSize = 13
        section.Frame.BackgroundTransparency = 1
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
    if self.Settings then return self.Settings end
    local window = self
    local settings = self:Tab("Settings")
    self.Settings = settings
    local appearance = settings:Section("Appearance")
    local keyRow = appearance:Row("Show / hide menu")
    local key = button(keyRow, self.Keybind.Name)
    self.KeyButton = key
    key.Size = UDim2.new(0.48, 0, 0, 30)
    key.Position = UDim2.new(1, 0, 0.5, 0)
    key.AnchorPoint = Vector2.new(1, 0.5)
    key.BackgroundTransparency = 0.85
    corner(key, 6)
    self:Track(function() key.BackgroundColor3 = self.Accent end)
    local function cancelBinding()
        self.Binding = false
        key.Text = self.Keybind.Name
    end
    key.Activated:Connect(function()
        if self.Binding then
            cancelBinding()
        else
            self.Binding = true
            key.Text = "Press a key"
        end
    end)
    settings.Page:GetPropertyChangedSignal("Visible"):Connect(cancelBinding)
    self.Body:GetPropertyChangedSignal("Visible"):Connect(cancelBinding)
    self:Connect(UserInputService.TextBoxFocused, cancelBinding)
    self:Connect(UserInputService.WindowFocusReleased, cancelBinding)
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
    local tab = self:AddSettings()
    local section = tab:Section("Configs")
    local nameBox = new("TextBox", section.Frame, {
        PlaceholderText = "Config name", Text = "", ClearTextOnFocus = false,
        Size = UDim2.new(1, 0, 0, 34), Font = Enum.Font.GothamMedium,
        TextSize = 14, TextColor3 = Color3.fromHex("EEEEF5"),
        BackgroundColor3 = Color3.fromHex("101015"), BorderSizePixel = 0,
    })
    corner(nameBox, 6)
    local status = label(section.Frame, filename, 13)
    status.TextTruncate = Enum.TextTruncate.AtEnd
    status.Size = UDim2.new(1, 0, 0, 32)
    local stored = {profiles = {}}
    local selected
    local picker = button(section.Frame, "No saved configs")
    picker.Size = UDim2.new(1, 0, 0, 36)
    picker.BackgroundColor3 = Color3.fromHex("101015")
    picker.BackgroundTransparency = 0
    picker.TextTruncate = Enum.TextTruncate.AtEnd
    corner(picker, 6)
    local arrow = label(picker, "▾", 18)
    arrow.Position = UDim2.new(1, -26, 0, 0)
    arrow.Size = UDim2.fromOffset(22, 36)
    local entries = new("ScrollingFrame", section.Frame, {
        Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4, BorderSizePixel = 0,
    })
    list(entries, 3)
    local rows = {}
    local function expand(open)
        entries.Visible = open and next(rows) ~= nil
        arrow.Text = entries.Visible and "▴" or "▾"
        arrow.Visible = next(rows) ~= nil
        picker.Text = selected or (next(rows) and "Choose a config" or "No saved configs")
    end
    expand(false)
    picker.Activated:Connect(function() expand(not entries.Visible) end)
    local function highlight()
        for name, row in pairs(rows) do
            row.BackgroundColor3 = self.Accent
            row.BackgroundTransparency = selected == name and 0.78 or 0.96
        end
    end
    self:Track(highlight)
    local function selectProfile(name)
        selected = name
        expand(false)
        nameBox.Text = name
        status.Text = "Selected " .. name
        highlight()
    end
    local function refresh()
        for _, row in pairs(rows) do row:Destroy() end
        table.clear(rows)
        local names = {}
        for name in pairs(stored.profiles) do table.insert(names, name) end
        table.sort(names)
        entries.Size = UDim2.new(1, 0, 0, math.min(#names, 4) * 35)
        for index, name in ipairs(names) do
            local row = button(entries, (stored.active == name and "Auto Load   ·   " or "") .. name)
            row.Size = UDim2.new(1, -6, 0, 32)
            row.LayoutOrder = index
            row.TextTruncate = Enum.TextTruncate.AtEnd
            corner(row, 5)
            row.Activated:Connect(function() selectProfile(name) end)
            rows[name] = row
        end
        expand(false)
        highlight()
    end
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
    for name in pairs(stored.profiles) do
        if type(name) ~= "string" then
            status.Text = "Invalid config names"
            return tab
        end
    end
    local function persist(nextData)
        local saved = pcall(function()
            local json = HttpService:JSONEncode(nextData)
            writefile(filename, json)
            assert(readfile(filename) == json)
        end)
        if saved then
            stored = nextData
            refresh()
        end
        return saved
    end
    local function save()
        local name = nameBox.Text:match("^%s*(.-)%s*$")
        if name == "" then
            status.Text = "Enter a config name"
            return
        end
        if stored.profiles[name] and name ~= selected then
            status.Text = "Select this config to overwrite it"
            return
        end
        local profile = {theme = self.Theme, keybind = self.Keybind.Name, values = {}}
        for _, page in ipairs(self.Tabs) do
            for _, control in ipairs(page.Controls) do
                profile.values[control.Key] = control.Value
            end
        end
        local nextData = {active = stored.active, profiles = table.clone(stored.profiles)}
        nextData.profiles[name] = profile
        if persist(nextData) then
            selectProfile(name)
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
        local valid, savedKey = pcall(function() return Enum.KeyCode[profile.keybind] end)
        self.Keybind = valid and typeof(savedKey) == "EnumItem" and savedKey ~= Enum.KeyCode.Unknown
            and savedKey or Enum.KeyCode.F8
        self.Binding = false
        self.KeyButton.Text = self.Keybind.Name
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
    local actions = section
    actions:Button("Save Config", save)
    actions:Button("Load Config", loadProfile)
    local remove = actions:Button("Remove Config", function()
        if not selected or not stored.profiles[selected] then
            status.Text = "Choose a saved config first"
            return
        end
        local name = selected
        local updated = {active = stored.active, profiles = table.clone(stored.profiles)}
        updated.profiles[name] = nil
        if updated.active == name then updated.active = nil end
        if not persist(updated) then
            status.Text = "Remove failed"
            return
        end
        selected = nil
        expand(false)
        if nameBox.Text == name then nameBox.Text = "" end
        if self.Footer.Text == "●  " .. name then self.Footer.Text = "Unsaved" end
        status.Text = "Removed " .. name
    end)
    self:Track(function()
        remove.TextColor3 = Color3.fromHex("FF9298")
        remove.BackgroundColor3 = Color3.fromHex("EF5660")
    end)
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
    refresh()
    if stored.profiles[stored.active] then
        selectProfile(stored.active)
        loadProfile()
    end
    return tab
end

return UI
