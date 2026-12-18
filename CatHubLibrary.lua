--[=[
    Cat Hub UI Library
    Extracted/rebuilt from the Cat Hub GUI in Sleep_v9_cat.

    API:
      local Library = loadstring(game:HttpGet("RAW_LIBRARY_URL"))()
      Library:ConfigureIntro({ Enabled = false })
      local Window = Library:NewWindow("The Hollow - Mega Store")
      local Robux = Window:NewSection("Robux")
      local Settings = Window:NewSection("Settings")
      local Main = Window:NewSection("Main")
      Main:NewButton("Example", function() print("Clicked") end)
      Main:NewLabel("Hello")
      Main:NewToggle("Example toggle", false, function(value) print(value) end)
      Main:NewInput("Name", "Type here", function(value) print(value) end)

    The built-in Robux page contains the giveaway join/Discord verification UI.
    Points earning, points codes, and payout UI are intentionally not included.
]=]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Library = {}
Library.__index = Library
local SectionMethods = {}
SectionMethods.__index = SectionMethods

local COLORS = {
    Background = Color3.fromRGB(31, 20, 16),
    Panel = Color3.fromRGB(42, 27, 20),
    Card = Color3.fromRGB(53, 35, 26),
    Divider = Color3.fromRGB(90, 58, 40),
    Accent = Color3.fromRGB(255, 140, 42),
    Glow = Color3.fromRGB(255, 176, 102),
    Text = Color3.fromRGB(255, 242, 230),
    SubText = Color3.fromRGB(201, 165, 138),
    Muted = Color3.fromRGB(130, 100, 82),
    Green = Color3.fromRGB(80, 220, 130),
    Red = Color3.fromRGB(230, 80, 100),
}

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 7)
    c.Parent = object
    return c
end

local function stroke(object, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.Divider
    s.Thickness = 1
    s.Transparency = transparency or 0.35
    s.Parent = object
    return s
end

local function makeLabel(parent, text, size, color, bold)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, 22)
    label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    label.TextSize = size or 11
    label.TextColor3 = color or COLORS.Text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Text = tostring(text or "")
    label.Parent = parent
    return label
end

local function makeButton(parent, text, primary)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 32)
    button.BackgroundColor3 = primary and COLORS.Accent or COLORS.Card
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.TextColor3 = COLORS.Text
    button.Text = tostring(text or "Button")
    button.Parent = parent
    corner(button, 6)
    if not primary then stroke(button, COLORS.Divider, 0.5) end
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = primary and COLORS.Glow or COLORS.Panel}):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = primary and COLORS.Accent or COLORS.Card}):Play()
    end)
    return button
end

local function makePage(parent, name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = COLORS.Accent
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = parent
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 10)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = page
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    return page
end

function Library:ConfigureIntro(options)
    self.IntroEnabled = not (options and options.Enabled == false)
end

function Library:NewWindow(title)
    if self.Window and self.Window.Gui and self.Window.Gui.Parent then
        if self.Window.TitleLabel then
            self.Window.TitleLabel.Text = title or self.Window.TitleLabel.Text
        end
        return self.Window
    end
    local old = PlayerGui:FindFirstChild("CatHubLibrary")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "CatHubLibrary"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = PlayerGui

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = UDim2.fromOffset(640, 440)
    main.BackgroundColor3 = COLORS.Background
    main.BorderSizePixel = 0
    main.Parent = gui
    corner(main, 12)
    stroke(main, COLORS.Divider, 0.1)

    local scale = Instance.new("UIScale")
    scale.Parent = main
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        scale.Scale = math.clamp(math.min((viewport.X - 20) / 640, (viewport.Y - 20) / 440), 0.45, 1)
    end

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 55)
    header.BackgroundColor3 = COLORS.Panel
    header.BorderSizePixel = 0
    header.Parent = main
    corner(header, 12)

    local titleLabel = makeLabel(header, title or "The Hollow - Mega Store", 15, COLORS.Text, true)
    titleLabel.Position = UDim2.fromOffset(16, 8)
    titleLabel.Size = UDim2.new(1, -100, 0, 20)
    local subtitle = makeLabel(header, "CAT HUB UI LIBRARY", 9, COLORS.SubText, false)
    subtitle.Position = UDim2.fromOffset(16, 29)
    subtitle.Size = UDim2.new(1, -100, 0, 14)

    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(28, 28)
    close.Position = UDim2.new(1, -38, 0, 13)
    close.BackgroundTransparency = 1
    close.Text = "X"
    close.Font = Enum.Font.GothamBold
    close.TextSize = 14
    close.TextColor3 = COLORS.Text
    close.Parent = header
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local sidebar = Instance.new("Frame")
    sidebar.Position = UDim2.fromOffset(8, 63)
    sidebar.Size = UDim2.new(0, 130, 1, -71)
    sidebar.BackgroundColor3 = COLORS.Panel
    sidebar.BorderSizePixel = 0
    sidebar.Parent = main
    corner(sidebar, 9)
    stroke(sidebar)

    local navList = Instance.new("ScrollingFrame")
    navList.Size = UDim2.new(1, 0, 1, -8)
    navList.Position = UDim2.fromOffset(0, 4)
    navList.BackgroundTransparency = 1
    navList.BorderSizePixel = 0
    navList.ScrollBarThickness = 2
    navList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    navList.CanvasSize = UDim2.new()
    navList.Parent = sidebar
    local navLayout = Instance.new("UIListLayout")
    navLayout.Padding = UDim.new(0, 4)
    navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    navLayout.SortOrder = Enum.SortOrder.LayoutOrder
    navLayout.Parent = navList

    local content = Instance.new("Frame")
    content.Position = UDim2.fromOffset(146, 63)
    content.Size = UDim2.new(1, -154, 1, -71)
    content.BackgroundTransparency = 1
    content.Parent = main

    local window = setmetatable({
        Gui = gui, Main = main, Sidebar = navList, Content = content, TitleLabel = titleLabel,
        Sections = {}, ActiveSection = nil, SectionCount = 0,
    }, {__index = self})

    function window:_Select(section)
        for _, item in ipairs(self.Sections) do
            item.Page.Visible = item == section
            item.Button.BackgroundTransparency = item == section and 0 or 1
            item.Button.BackgroundColor3 = item == section and COLORS.Accent or COLORS.Card
            item.Button.TextColor3 = item == section and Color3.new(1,1,1) or COLORS.SubText
        end
        self.ActiveSection = section
    end

    function window:NewSection(name)
        self.SectionCount += 1
        local button = Instance.new("TextButton")
        button.Name = tostring(name) .. "TabButton"
        button.Size = UDim2.new(1, -14, 0, 30)
        button.BackgroundColor3 = COLORS.Card
        button.BackgroundTransparency = 1
        button.BorderSizePixel = 0
        button.Text = "   " .. tostring(name)
        button.TextXAlignment = Enum.TextXAlignment.Left
        button.Font = Enum.Font.GothamMedium
        button.TextSize = 11
        button.TextColor3 = COLORS.SubText
        button.LayoutOrder = self.SectionCount
        button.Parent = self.Sidebar
        corner(button, 7)

        local page = makePage(self.Content, tostring(name))
        local section = setmetatable({
            Name = tostring(name), Window = self, Button = button, Page = page,
            LayoutOrder = 0,
        }, {__index = SectionMethods})
        table.insert(self.Sections, section)
        button.MouseButton1Click:Connect(function() self:_Select(section) end)
        if #self.Sections == 1 then self:_Select(section) end
        return section
    end

    window.NewTab = window.NewSection
    return window
end


function SectionMethods:_AddCard(height)
    self.LayoutOrder += 1
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, height or 48)
    card.BackgroundColor3 = COLORS.Panel
    card.BorderSizePixel = 0
    card.LayoutOrder = self.LayoutOrder
    card.Parent = self.Page
    corner(card, 7)
    stroke(card, COLORS.Divider, 0.5)
    return card
end

function SectionMethods:NewLabel(text)
    local card = self:_AddCard(38)
    local label = makeLabel(card, text, 11, COLORS.Text, false)
    label.Position = UDim2.fromOffset(12, 8)
    label.Size = UDim2.new(1, -24, 0, 22)
    return label
end

function SectionMethods:NewParagraph(title, text)
    local card = self:_AddCard(76)
    local heading = makeLabel(card, title, 12, COLORS.Glow, true)
    heading.Position = UDim2.fromOffset(12, 8)
    heading.Size = UDim2.new(1, -24, 0, 18)
    local body = makeLabel(card, text, 10, COLORS.SubText, false)
    body.Position = UDim2.fromOffset(12, 29)
    body.Size = UDim2.new(1, -24, 0, 40)
    body.TextYAlignment = Enum.TextYAlignment.Top
    return card
end

function SectionMethods:NewButton(text, callback)
    local card = self:_AddCard(48)
    local button = makeButton(card, text, true)
    button.Position = UDim2.fromOffset(8, 8)
    button.Size = UDim2.new(1, -16, 0, 32)
    button.MouseButton1Click:Connect(function()
        if type(callback) == "function" then task.spawn(callback) end
    end)
    return button
end

function SectionMethods:NewToggle(text, default, callback)
    local card = self:_AddCard(48)
    local label = makeLabel(card, text, 11, COLORS.Text, true)
    label.Position = UDim2.fromOffset(12, 13)
    label.Size = UDim2.new(1, -90, 0, 20)
    local toggle = makeButton(card, default and "ON" or "OFF", default == true)
    toggle.Size = UDim2.fromOffset(58, 28)
    toggle.Position = UDim2.new(1, -70, 0, 10)
    local value = default == true
    toggle.MouseButton1Click:Connect(function()
        value = not value
        toggle.Text = value and "ON" or "OFF"
        toggle.BackgroundColor3 = value and COLORS.Accent or COLORS.Card
        if type(callback) == "function" then callback(value) end
    end)
    return toggle
end

function SectionMethods:NewInput(title, placeholder, callback)
    local card = self:_AddCard(76)
    local label = makeLabel(card, title, 10, COLORS.SubText, true)
    label.Position = UDim2.fromOffset(10, 5)
    label.Size = UDim2.new(1, -20, 0, 16)
    local box = Instance.new("TextBox")
    box.Position = UDim2.fromOffset(8, 27)
    box.Size = UDim2.new(1, -16, 0, 36)
    box.BackgroundColor3 = COLORS.Card
    box.BorderSizePixel = 0
    box.Font = Enum.Font.Gotham
    box.TextSize = 11
    box.TextColor3 = COLORS.Text
    box.PlaceholderColor3 = COLORS.Muted
    box.PlaceholderText = placeholder or "Enter text"
    box.Text = ""
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.Parent = card
    corner(box, 6)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 9)
    pad.Parent = box
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed and type(callback) == "function" then callback(box.Text) end
    end)
    return box
end

-- Built-in Robux giveaway page: verification + join only; no points or payouts.
local function buildGiveawayPage(section)
    local SERVER_URL = "https://cathub-giveaway.creatingscript67.workers.dev"
    local DISCORD_INVITE = "https://discord.gg/FJK6QzNnf7"
    local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    local rid = tostring(LocalPlayer.UserId)
    local state = nil
    local joining = false

    local function api(method, path, body)
        if not httpRequest then return nil, "Your executor does not support HTTP requests." end
        local ok, response = pcall(httpRequest, {
            Url = SERVER_URL .. path,
            Method = method,
            Headers = { ["Content-Type"] = "application/json" },
            Body = body and HttpService:JSONEncode(body) or nil,
        })
        if not ok or not response then return nil, "Could not connect to the giveaway server." end
        local decodedOK, data = pcall(function() return HttpService:JSONDecode(response.Body or "") end)
        if not decodedOK or type(data) ~= "table" then return nil, "Invalid server response." end
        local code = response.StatusCode or 0
        if code < 200 or code >= 300 then return nil, data.error or "Request failed." end
        return data
    end

    local statusCard = section:_AddCard(106)
    local heading = makeLabel(statusCard, "ROBUX GIVEAWAY", 13, COLORS.Glow, true)
    heading.Position = UDim2.fromOffset(12, 9)
    heading.Size = UDim2.new(1, -24, 0, 18)
    local statusLabel = makeLabel(statusCard, "Loading giveaway status...", 11, COLORS.Text, true)
    statusLabel.Position = UDim2.fromOffset(12, 34)
    statusLabel.Size = UDim2.new(1, -24, 0, 20)
    local details = makeLabel(statusCard, "Entries: --   |   Prize: -- Robux", 10, COLORS.SubText, false)
    details.Position = UDim2.fromOffset(12, 59)
    details.Size = UDim2.new(1, -24, 0, 18)

    local verifyCard = section:_AddCard(130)
    local verifyTitle = makeLabel(verifyCard, "DISCORD VERIFICATION", 11, COLORS.Glow, true)
    verifyTitle.Position = UDim2.fromOffset(12, 8)
    verifyTitle.Size = UDim2.new(1, -24, 0, 18)
    local verifyInfo = makeLabel(verifyCard, "Join the Discord server, generate your code, then use /verify in Discord.", 10, COLORS.SubText, false)
    verifyInfo.Position = UDim2.fromOffset(12, 30)
    verifyInfo.Size = UDim2.new(1, -24, 0, 34)
    verifyInfo.TextYAlignment = Enum.TextYAlignment.Top
    local discordButton = makeButton(verifyCard, "Copy Discord invite", false)
    discordButton.Position = UDim2.fromOffset(8, 73)
    discordButton.Size = UDim2.new(0.5, -12, 0, 32)
    local codeButton = makeButton(verifyCard, "Get verification code", false)
    codeButton.Position = UDim2.new(0.5, 4, 0, 73)
    codeButton.Size = UDim2.new(0.5, -12, 0, 32)

    local joinCard = section:_AddCard(82)
    local joinButton = makeButton(joinCard, "Join giveaway", true)
    joinButton.Position = UDim2.fromOffset(8, 8)
    joinButton.Size = UDim2.new(1, -16, 0, 32)
    local message = makeLabel(joinCard, "Verify in Discord first to join.", 10, COLORS.SubText, false)
    message.Position = UDim2.fromOffset(10, 45)
    message.Size = UDim2.new(1, -20, 0, 20)

    local function refresh()
        local data, err = api("GET", "/status?rid=" .. rid)
        if not data then
            statusLabel.Text = err or "Unable to load giveaway."
            return
        end
        state = data
        local phase = data.phase or "none"
        statusLabel.Text = (phase == "open" and "Giveaway is OPEN")
            or (phase == "upcoming" and "Giveaway starts soon")
            or (phase == "claiming" and "Winner selected")
            or (phase == "done" and "Giveaway ended")
            or "No active giveaway"
        details.Text = "Entries: " .. tostring(data.entries or 0) .. "   |   Prize: " .. tostring(data.prize or "--") .. " Robux"
        local you = data.you or {}
        if you.verified then
            verifyInfo.Text = "Your Discord account is verified. You can join when the giveaway is open."
            joinButton.Text = you.joined and "Already joined" or (phase == "open" and "Join giveaway" or "Waiting for giveaway")
            message.Text = you.joined and "You are entered in the giveaway." or (phase == "open" and "Tap to enter." or "The giveaway is not open yet.")
        else
            verifyInfo.Text = "Join Discord, copy your code, then enter /verify in the server."
            joinButton.Text = "Verify in Discord first"
            message.Text = "Verification is required before joining."
        end
    end

    discordButton.MouseButton1Click:Connect(function()
        if setclipboard then
            pcall(setclipboard, DISCORD_INVITE)
            message.Text = "Discord invite copied. Open Discord and join."
        else
            message.Text = DISCORD_INVITE
        end
    end)

    codeButton.MouseButton1Click:Connect(function()
        verifyInfo.Text = "Requesting verification code..."
        task.spawn(function()
            local data, err = api("POST", "/register", {rid = rid, name = LocalPlayer.Name})
            if not data then
                verifyInfo.Text = tostring(err)
            elseif data.verified then
                verifyInfo.Text = "Already verified. You can join the giveaway."
                refresh()
            else
                local code = tostring(data.code or "")
                if setclipboard and code ~= "" then pcall(setclipboard, code) end
                verifyInfo.Text = "Your code: " .. code .. "\nUse /verify in the Discord server."
            end
        end)
    end)

    joinButton.MouseButton1Click:Connect(function()
        if joining then return end
        if not state or state.phase ~= "open" then
            message.Text = "The giveaway is not open right now."
            return
        end
        if not (state.you and state.you.verified) then
            message.Text = "Verify in Discord first."
            return
        end
        if state.you.joined then
            message.Text = "You have already joined."
            return
        end
        joining = true
        joinButton.Text = "Joining..."
        task.spawn(function()
            local _, err = api("POST", "/join", {rid = rid})
            message.Text = err and tostring(err) or "You joined the giveaway!"
            joining = false
            refresh()
        end)
    end)

    task.spawn(function()
        while section.Window.Gui.Parent do
            refresh()
            task.wait(8)
        end
    end)
end

-- Create the two requested built-in tabs. Additional tabs can be added with NewSection.
local Window = Library:NewWindow("The Hollow - Mega Store")
local Robux = Window:NewSection("Robux")
local Settings = Window:NewSection("Settings")
buildGiveawayPage(Robux)

Settings:NewParagraph("Appearance", "Choose a theme for the window. The original Cat Hub orange theme is selected by default.")

local function applyTheme(background, panel, card, divider, accent, glow, textColor, subText)
    local old = {
        [COLORS.Background] = background,
        [COLORS.Panel] = panel,
        [COLORS.Card] = card,
        [COLORS.Divider] = divider,
        [COLORS.Accent] = accent,
        [COLORS.Glow] = glow,
        [COLORS.Text] = textColor,
        [COLORS.SubText] = subText,
    }
    for _, object in ipairs(Window.Gui:GetDescendants()) do
        if object:IsA("GuiObject") then
            if old[object.BackgroundColor3] then object.BackgroundColor3 = old[object.BackgroundColor3] end
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                if old[object.TextColor3] then object.TextColor3 = old[object.TextColor3] end
                if object:IsA("TextBox") and old[object.PlaceholderColor3] then
                    object.PlaceholderColor3 = old[object.PlaceholderColor3]
                end
            end
            if object:IsA("ScrollingFrame") and object.ScrollBarImageColor3 == COLORS.Accent then
                object.ScrollBarImageColor3 = accent
            end
        elseif object:IsA("UIStroke") and old[object.Color] then
            object.Color = old[object.Color]
        end
    end
    COLORS.Background, COLORS.Panel, COLORS.Card, COLORS.Divider = background, panel, card, divider
    COLORS.Accent, COLORS.Glow, COLORS.Text, COLORS.SubText = accent, glow, textColor, subText
end

Settings:NewButton("Orange Theme", function()
    applyTheme(Color3.fromRGB(31,20,16), Color3.fromRGB(42,27,20), Color3.fromRGB(53,35,26), Color3.fromRGB(90,58,40), Color3.fromRGB(255,140,42), Color3.fromRGB(255,176,102), Color3.fromRGB(255,242,230), Color3.fromRGB(201,165,138))
end)
Settings:NewButton("Dark Theme", function()
    applyTheme(Color3.fromRGB(15,15,18), Color3.fromRGB(25,25,30), Color3.fromRGB(37,37,44), Color3.fromRGB(65,65,75), Color3.fromRGB(120,125,255), Color3.fromRGB(170,175,255), Color3.fromRGB(245,245,250), Color3.fromRGB(180,180,195))
end)
Settings:NewButton("White Theme", function()
    applyTheme(Color3.fromRGB(225,228,235), Color3.fromRGB(242,244,248), Color3.fromRGB(255,255,255), Color3.fromRGB(190,195,205), Color3.fromRGB(70,110,210), Color3.fromRGB(100,140,235), Color3.fromRGB(25,28,36), Color3.fromRGB(85,90,105))
end)
Settings:NewButton("Close GUI", function()
    if Window.Gui and Window.Gui.Parent then Window.Gui:Destroy() end
end)

Library.Window = Window
Library.Robux = Robux
Library.Settings = Settings

return Library
