local Core = ...
if not Core and getgenv then
	Core = getgenv().ExtraCore
end

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local playSound = function(name)
	if Core and Core.PlaySound then
		Core.PlaySound(name)
	end
end

local function getGuiParent()
	local ok, parent = pcall(function()
		local test = Instance.new("Folder")
		test.Parent = CoreGui
		test:Destroy()
		return CoreGui
	end)
	if ok and parent then
		return parent
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local old = guiParent:FindFirstChild("ExtraV1GUI")
if old then
	old:Destroy()
end

local Icons = {
	settings = "rbxassetid://10734950309",
	locate = "rbxassetid://10723434236",
	home = "rbxassetid://10723407389",
	layers = "rbxassetid://10723426798",
	chevronRight = "rbxassetid://10709791437",
}

local Config = {
	Title = "EXTRA",
	Badge = "V1",
	ToggleKey = Enum.KeyCode.LeftAlt,
	DestroyKey = Enum.KeyCode.Home,
	SpawnPosition = Vector2.new(50, 50),
	Width = 250,
	Height = 460,
	DragSmoothness = 14,
	DefaultBgImage = "rbxthumb://type=GameIcon&id=9885372266&w=512&h=512",
	DefaultBgOpacity = 58,
	DefaultBgDim = 48,
}

local BgImagePresets = {
	{ Name = "Default", Image = "rbxthumb://type=GameIcon&id=9885372266&w=512&h=512" },
	{ Name = "Alt", Image = "rbxthumb://type=GameThumbnail&id=9885372266&w=480&h=270" },
	{ Name = "None", Image = "" },
}

local Theme = {
	Background = Color3.fromRGB(10, 10, 15),
	Drawer = Color3.fromRGB(14, 14, 20),
	Item = Color3.fromRGB(22, 22, 30),
	ItemHover = Color3.fromRGB(30, 30, 40),
	Divider = Color3.fromRGB(34, 34, 46),
	Stroke = Color3.fromRGB(44, 44, 58),
	Accent = Color3.fromRGB(56, 178, 108),
	Text = Color3.fromRGB(238, 238, 244),
	SubText = Color3.fromRGB(160, 160, 174),
	Muted = Color3.fromRGB(112, 112, 128),
}

local BgPresets = {
	Color3.fromRGB(10, 10, 15),
	Color3.fromRGB(18, 18, 22),
	Color3.fromRGB(12, 16, 26),
	Color3.fromRGB(22, 14, 26),
	Color3.fromRGB(12, 22, 18),
	Color3.fromRGB(28, 30, 38),
}

local AccentPresets = {
	Color3.fromRGB(56, 178, 108),
	Color3.fromRGB(52, 180, 235),
	Color3.fromRGB(150, 102, 255),
	Color3.fromRGB(235, 75, 90),
	Color3.fromRGB(245, 168, 52),
	Color3.fromRGB(232, 232, 238),
}

local Registry = {
	Bg = {},
	Drawer = {},
	Item = {},
	Divider = {},
	Accent = {},
}

local Connections = {}
local CleanupCallbacks = {}

local function track(conn)
	table.insert(Connections, conn)
	return conn
end

local Root

local function applyTheme()
	for _, f in ipairs(Registry.Bg) do
		if f.Parent then
			f.BackgroundColor3 = Theme.Background
			f.BackgroundTransparency = (f == Root) and 0 or 0.32
		end
	end
	for _, f in ipairs(Registry.Drawer) do
		if f.Parent then
			f.BackgroundColor3 = Theme.Drawer
			f.BackgroundTransparency = 0.28
		end
	end
	for _, f in ipairs(Registry.Item) do
		if f.Parent then
			f.BackgroundColor3 = Theme.Item
			f.BackgroundTransparency = 0.26
		end
	end
	for _, d in ipairs(Registry.Divider) do
		if d.Parent then
			d.BackgroundColor3 = Theme.Divider
		end
	end
	for _, entry in ipairs(Registry.Accent) do
		if entry.Obj.Parent then
			entry.Obj[entry.Prop] = Theme.Accent
		end
	end
end

local function bindAccent(obj, prop)
	obj[prop] = Theme.Accent
	table.insert(Registry.Accent, { Obj = obj, Prop = prop })
end

local function makeIcon(parent, image, size, color)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromOffset(size, size)
	img.Image = image
	img.ImageColor3 = color
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = parent
	return img
end

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function normalizeImageId(input)
	if not input then
		return ""
	end
	local s = tostring(input):gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" or s:lower() == "none" or s == "0" then
		return ""
	end
	if s:match("^rbxassetid://") or s:match("^rbxthumb://") or s:match("^http") then
		return s
	end
	local digits = s:match("^%d+$") or s:match("id=(%d+)")
	if digits then
		return "rbxassetid://" .. digits
	end
	return s
end

local FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SMOOTH = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local Lib = nil
if Core and Core.UILibrary and type(Core.UILibrary.new) == "function" then
	Lib = Core.UILibrary.new({
		Theme = Theme,
		Registry = Registry,
		BindAccent = bindAccent,
		Tween = tween,
		Track = track,
		FAST = FAST,
		SMOOTH = SMOOTH,
		PlaySound = playSound,
		MakeIcon = makeIcon,
		ChevronIcon = Icons.chevronRight,
	})
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ExtraV1GUI"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 50
ScreenGui.Parent = guiParent

local NotifyHost = Instance.new("Frame")
NotifyHost.Name = "Notifications"
NotifyHost.AnchorPoint = Vector2.new(1, 1)
NotifyHost.Position = UDim2.new(1, -18, 1, -18)
NotifyHost.Size = UDim2.fromOffset(270, 320)
NotifyHost.BackgroundTransparency = 1
NotifyHost.Parent = ScreenGui

local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.Padding = UDim.new(0, 8)
NotifyLayout.Parent = NotifyHost

local function Notify(title, message, duration, customColor)
	if not ScreenGui.Parent then
		return
	end
	playSound("Notification")

	duration = tonumber(duration) or 4
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(270, 62)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = NotifyHost

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(270, 62)
	box.Position = UDim2.fromOffset(290, 0)
	box.BackgroundColor3 = Theme.Background
	box.BackgroundTransparency = 0
	box.BorderSizePixel = 0
	box.Parent = holder

	local st = Instance.new("UIStroke")
	st.Color = Theme.Stroke
	st.Thickness = 1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = box

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, 0)
	bar.BorderSizePixel = 0
	bar.Parent = box
	if customColor then
		bar.BackgroundColor3 = customColor
	else
		bindAccent(bar, "BackgroundColor3")
	end

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.fromOffset(14, 10)
	tLbl.Size = UDim2.new(1, -24, 0, 18)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.Text = tostring(title or Config.Title)
	tLbl.TextColor3 = Theme.Text
	tLbl.TextSize = 13
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = box

	local mLbl = Instance.new("TextLabel")
	mLbl.BackgroundTransparency = 1
	mLbl.Position = UDim2.fromOffset(14, 28)
	mLbl.Size = UDim2.new(1, -24, 0, 26)
	mLbl.Font = Enum.Font.Gotham
	mLbl.Text = tostring(message or "")
	mLbl.TextColor3 = Theme.SubText
	mLbl.TextSize = 11
	mLbl.TextWrapped = true
	mLbl.TextYAlignment = Enum.TextYAlignment.Top
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.Parent = box

	tween(box, SMOOTH, { Position = UDim2.fromOffset(0, 0) })

	task.delay(duration, function()
		if not box.Parent then
			return
		end
		local tw = tween(box, FAST, { Position = UDim2.fromOffset(290, 0) })
		tw.Completed:Wait()
		if holder.Parent then
			holder:Destroy()
		end
	end)
end

local function showWelcome()
	if not ScreenGui.Parent then
		return
	end
	playSound("Notification")

	local lp = Players.LocalPlayer
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(270, 62)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = NotifyHost

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(270, 62)
	box.Position = UDim2.fromOffset(290, 0)
	box.BackgroundColor3 = Theme.Background
	box.BackgroundTransparency = 0
	box.BorderSizePixel = 0
	box.Parent = holder

	local st = Instance.new("UIStroke")
	st.Color = Theme.Stroke
	st.Thickness = 1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = box

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, 0)
	bar.BorderSizePixel = 0
	bar.Parent = box
	bindAccent(bar, "BackgroundColor3")

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.fromOffset(42, 42)
	avatar.Position = UDim2.fromOffset(12, 10)
	avatar.BackgroundColor3 = Theme.Item
	avatar.BorderSizePixel = 0
	avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(lp.UserId) .. "&w=100&h=100"
	avatar.ScaleType = Enum.ScaleType.Crop
	avatar.Parent = box

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.fromOffset(64, 12)
	tLbl.Size = UDim2.new(1, -74, 0, 18)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.Text = "Hello, " .. lp.Name
	tLbl.TextColor3 = Theme.Text
	tLbl.TextSize = 14
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = box

	local versionSuffix = ""
	if Core and Core.VersionInfo and Core.VersionInfo.PlaceVersion then
		versionSuffix = " • v" .. tostring(Core.VersionInfo.PlaceVersion)
	end

	local mLbl = Instance.new("TextLabel")
	mLbl.BackgroundTransparency = 1
	mLbl.Position = UDim2.fromOffset(64, 32)
	mLbl.Size = UDim2.new(1, -74, 0, 16)
	mLbl.Font = Enum.Font.Gotham
	mLbl.Text = Config.Title .. " " .. Config.Badge .. versionSuffix
	mLbl.TextColor3 = Theme.SubText
	mLbl.TextSize = 11
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.Parent = box

	tween(box, SMOOTH, { Position = UDim2.fromOffset(0, 0) })

	task.delay(5, function()
		if not box.Parent then
			return
		end
		local tw = tween(box, FAST, { Position = UDim2.fromOffset(290, 0) })
		tw.Completed:Wait()
		if holder.Parent then
			holder:Destroy()
		end
	end)
end

Root = Instance.new("Frame")
Root.Name = "Root"
Root.BackgroundColor3 = Theme.Background
Root.BackgroundTransparency = 0
Root.BorderSizePixel = 0
Root.Position = UDim2.fromOffset(Config.SpawnPosition.X, Config.SpawnPosition.Y)
Root.Size = UDim2.fromOffset(Config.Width, Config.Height)
Root.ClipsDescendants = true
Root.Parent = ScreenGui
table.insert(Registry.Bg, Root)

local RootStroke = Instance.new("UIStroke")
RootStroke.Color = Theme.Stroke
RootStroke.Thickness = 1
RootStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
RootStroke.Parent = Root

local BgImage = Instance.new("ImageLabel")
BgImage.Name = "BgImage"
BgImage.Size = UDim2.fromScale(1, 1)
BgImage.Position = UDim2.fromOffset(0, 0)
BgImage.BackgroundTransparency = 1
BgImage.BorderSizePixel = 0
BgImage.Image = Config.DefaultBgImage
BgImage.ImageTransparency = 1 - (Config.DefaultBgOpacity / 100)
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 1
BgImage.Parent = Root

local BgDim = Instance.new("Frame")
BgDim.Name = "BgDim"
BgDim.Size = UDim2.fromScale(1, 1)
BgDim.Position = UDim2.fromOffset(0, 0)
BgDim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BgDim.BackgroundTransparency = 1 - (Config.DefaultBgDim / 100)
BgDim.BorderSizePixel = 0
BgDim.ZIndex = 2
BgDim.Parent = Root

local function setBackgroundImage(raw)
	local img = normalizeImageId(raw)
	BgImage.Image = img
	BgImage.Visible = (img ~= "")
end

local Header = Instance.new("Frame")
Header.Position = UDim2.fromOffset(0, 0)
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Theme.Background
Header.BackgroundTransparency = 0.32
Header.BorderSizePixel = 0
Header.Active = true
Header.ZIndex = 3
Header.Parent = Root
table.insert(Registry.Bg, Header)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.fromOffset(16, 0)
TitleLabel.Size = UDim2.new(0, 0, 1, 0)
TitleLabel.AutomaticSize = Enum.AutomaticSize.X
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.Text = Config.Title
TitleLabel.TextColor3 = Theme.Text
TitleLabel.TextSize = 20
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local BadgeFrame = Instance.new("Frame")
BadgeFrame.BackgroundTransparency = 1
BadgeFrame.AnchorPoint = Vector2.new(0, 0.5)
BadgeFrame.Position = UDim2.new(0, 96, 0.5, 0)
BadgeFrame.Size = UDim2.fromOffset(28, 18)
BadgeFrame.Parent = Header

local BadgeStroke = Instance.new("UIStroke")
BadgeStroke.Thickness = 1.2
BadgeStroke.Parent = BadgeFrame
bindAccent(BadgeStroke, "Color")

local BadgeText = Instance.new("TextLabel")
BadgeText.BackgroundTransparency = 1
BadgeText.Size = UDim2.fromScale(1, 1)
BadgeText.Font = Enum.Font.GothamBold
BadgeText.Text = Config.Badge
BadgeText.TextSize = 11
BadgeText.Parent = BadgeFrame
bindAccent(BadgeText, "TextColor3")

local function updateBadgePos()
	local w = math.max(TitleLabel.TextBounds.X, TitleLabel.AbsoluteSize.X)
	BadgeFrame.Position = UDim2.new(0, 16 + w + 10, 0.5, 0)
end
updateBadgePos()
TitleLabel:GetPropertyChangedSignal("TextBounds"):Connect(updateBadgePos)
TitleLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBadgePos)
task.defer(updateBadgePos)

local SettingsBtn = Instance.new("TextButton")
SettingsBtn.AnchorPoint = Vector2.new(1, 0.5)
SettingsBtn.Position = UDim2.new(1, -12, 0.5, 0)
SettingsBtn.Size = UDim2.fromOffset(28, 28)
SettingsBtn.BackgroundColor3 = Theme.Item
SettingsBtn.BackgroundTransparency = 1
SettingsBtn.BorderSizePixel = 0
SettingsBtn.Text = ""
SettingsBtn.AutoButtonColor = false
SettingsBtn.Parent = Header

local SettingsIcon = makeIcon(SettingsBtn, Icons.settings, 16, Theme.SubText)
SettingsIcon.AnchorPoint = Vector2.new(0.5, 0.5)
SettingsIcon.Position = UDim2.fromScale(0.5, 0.5)

SettingsBtn.MouseEnter:Connect(function()
	playSound("Scroll")
	tween(SettingsBtn, FAST, { BackgroundTransparency = 0 })
	tween(SettingsIcon, FAST, { ImageColor3 = Theme.Text })
end)
SettingsBtn.MouseLeave:Connect(function()
	tween(SettingsBtn, FAST, { BackgroundTransparency = 1 })
	tween(SettingsIcon, FAST, { ImageColor3 = Theme.SubText })
end)

local HeaderDiv = Instance.new("Frame")
HeaderDiv.Position = UDim2.fromOffset(0, 48)
HeaderDiv.Size = UDim2.new(1, 0, 0, 1)
HeaderDiv.BackgroundColor3 = Theme.Divider
HeaderDiv.BorderSizePixel = 0
HeaderDiv.ZIndex = 3
HeaderDiv.Parent = Root
table.insert(Registry.Divider, HeaderDiv)

local BodyScroll = Instance.new("ScrollingFrame")
BodyScroll.Name = "Body"
BodyScroll.Position = UDim2.fromOffset(0, 49)
BodyScroll.Size = UDim2.new(1, 0, 1, -82)
BodyScroll.BackgroundTransparency = 1
BodyScroll.BorderSizePixel = 0
BodyScroll.ScrollBarThickness = 2
BodyScroll.ScrollBarImageColor3 = Theme.Muted
BodyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
BodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
BodyScroll.ZIndex = 3
BodyScroll.Parent = Root

local BodyLayout = Instance.new("UIListLayout")
BodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
BodyLayout.Parent = BodyScroll

local FooterDiv = Instance.new("Frame")
FooterDiv.Position = UDim2.new(0, 0, 1, -33)
FooterDiv.Size = UDim2.new(1, 0, 0, 1)
FooterDiv.BackgroundColor3 = Theme.Divider
FooterDiv.BorderSizePixel = 0
FooterDiv.ZIndex = 3
FooterDiv.Parent = Root
table.insert(Registry.Divider, FooterDiv)

local Footer = Instance.new("Frame")
Footer.Position = UDim2.new(0, 0, 1, -32)
Footer.Size = UDim2.new(1, 0, 0, 32)
Footer.BackgroundColor3 = Theme.Background
Footer.BackgroundTransparency = 0.32
Footer.BorderSizePixel = 0
Footer.ZIndex = 3
Footer.Parent = Root
table.insert(Registry.Bg, Footer)

local HintLabel = Instance.new("TextLabel")
HintLabel.BackgroundTransparency = 1
HintLabel.Position = UDim2.fromOffset(14, 0)
HintLabel.Size = UDim2.new(1, -50, 1, 0)
HintLabel.Font = Enum.Font.GothamMedium
HintLabel.Text = "LeftAlt / Home"
HintLabel.TextColor3 = Theme.Muted
HintLabel.TextSize = 11
HintLabel.TextXAlignment = Enum.TextXAlignment.Left
HintLabel.Parent = Footer

local ResetBtn = Instance.new("TextButton")
ResetBtn.AnchorPoint = Vector2.new(1, 0.5)
ResetBtn.Position = UDim2.new(1, -10, 0.5, 0)
ResetBtn.Size = UDim2.fromOffset(24, 24)
ResetBtn.BackgroundTransparency = 1
ResetBtn.Text = ""
ResetBtn.AutoButtonColor = false
ResetBtn.Parent = Footer

local ResetIcon = makeIcon(ResetBtn, Icons.locate, 14, Theme.SubText)
ResetIcon.AnchorPoint = Vector2.new(0.5, 0.5)
ResetIcon.Position = UDim2.fromScale(0.5, 0.5)

ResetBtn.MouseEnter:Connect(function()
	playSound("Scroll")
	tween(ResetIcon, FAST, { ImageColor3 = Theme.Text })
end)
ResetBtn.MouseLeave:Connect(function()
	tween(ResetIcon, FAST, { ImageColor3 = Theme.SubText })
end)

local targetPos = Vector2.new(Config.SpawnPosition.X, Config.SpawnPosition.Y)
local currentPos = targetPos
local isDragging = false
local dragStartMouse = Vector2.zero
local dragStartPos = Vector2.zero
local guiOpen = true
local destroyed = false

local function clampPosition(pos)
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
	local maxX = math.max(0, viewport.X - Config.Width)
	local maxY = math.max(0, viewport.Y - Config.Height)
	return Vector2.new(math.clamp(pos.X, 0, maxX), math.clamp(pos.Y, 0, maxY))
end

Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = true
		dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
		dragStartPos = targetPos
	end
end)

track(UserInputService.InputChanged:Connect(function(input)
	if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartMouse
		targetPos = clampPosition(dragStartPos + delta)
	end
end))

track(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = false
	end
end))

local frameCount = 0
local fpsTimer = 0
local currentFps = 0
local fpsLabelRef = nil
local pingLabelRef = nil
local timeLabelRef = nil
local dateLabelRef = nil

track(RunService.RenderStepped:Connect(function(dt)
	local alpha = 1 - math.exp(-Config.DragSmoothness * dt)
	if (targetPos - currentPos).Magnitude > 0.05 then
		currentPos = currentPos:Lerp(targetPos, alpha)
		Root.Position = UDim2.fromOffset(math.round(currentPos.X), math.round(currentPos.Y))
	end

	frameCount += 1
	fpsTimer += dt
	if fpsTimer >= 0.5 then
		currentFps = math.round(frameCount / fpsTimer)
		frameCount = 0
		fpsTimer = 0

		if fpsLabelRef and fpsLabelRef.Parent then
			fpsLabelRef.Text = tostring(currentFps)
		end

		if pingLabelRef and pingLabelRef.Parent then
			local okPing, pingVal = pcall(function()
				return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			end)
			if okPing and type(pingVal) == "number" then
				pingLabelRef.Text = tostring(math.round(pingVal)) .. " ms"
			else
				pingLabelRef.Text = "--"
			end
		end

		if timeLabelRef and timeLabelRef.Parent then
			timeLabelRef.Text = os.date("%H:%M:%S")
		end

		if dateLabelRef and dateLabelRef.Parent then
			dateLabelRef.Text = os.date("%d.%m.%Y")
		end
	end
end))

ResetBtn.MouseButton1Click:Connect(function()
	playSound("Click")
	targetPos = clampPosition(Config.SpawnPosition)
end)

local function unloadGui()
	if destroyed then
		return
	end
	playSound("Click")
	destroyed = true
	Root.Visible = false
	for _, fn in ipairs(CleanupCallbacks) do
		pcall(fn)
	end
	table.clear(CleanupCallbacks)
	for _, c in ipairs(Connections) do
		c:Disconnect()
	end
	table.clear(Connections)
	if ScreenGui.Parent then
		ScreenGui:Destroy()
	end
	if Core and Core.Sounds and Core.Sounds.Destroy then
		Core.Sounds.Destroy()
	end
end

local SettingsDrawer = Instance.new("Frame")
SettingsDrawer.LayoutOrder = 1
SettingsDrawer.Size = UDim2.new(1, 0, 0, 0)
SettingsDrawer.AutomaticSize = Enum.AutomaticSize.Y
SettingsDrawer.BackgroundColor3 = Theme.Drawer
SettingsDrawer.BackgroundTransparency = 0.28
SettingsDrawer.BorderSizePixel = 0
SettingsDrawer.Visible = false
SettingsDrawer.Parent = BodyScroll
table.insert(Registry.Drawer, SettingsDrawer)

local SettingsLayout = Instance.new("UIListLayout")
SettingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
SettingsLayout.Padding = UDim.new(0, 7)
SettingsLayout.Parent = SettingsDrawer

local SettingsPad = Instance.new("UIPadding")
SettingsPad.PaddingTop = UDim.new(0, 10)
SettingsPad.PaddingBottom = UDim.new(0, 10)
SettingsPad.PaddingLeft = UDim.new(0, 12)
SettingsPad.PaddingRight = UDim.new(0, 12)
SettingsPad.Parent = SettingsDrawer

local refreshToggles = {}

do
	local order = 1
	Lib:CreateLabel(SettingsDrawer, "Background Color", order); order += 1

	local bgRow = Instance.new("Frame")
	bgRow.LayoutOrder = order; order += 1
	bgRow.Size = UDim2.new(1, 0, 0, 24)
	bgRow.BackgroundTransparency = 1
	bgRow.Parent = SettingsDrawer

	local bgLayout = Instance.new("UIListLayout")
	bgLayout.FillDirection = Enum.FillDirection.Horizontal
	bgLayout.Padding = UDim.new(0, 6)
	bgLayout.Parent = bgRow

	local rSlider, gSlider, bSlider
	local function setBackground(col)
		Theme.Background = col
		Theme.Drawer = Color3.new(math.clamp(col.R + 0.015, 0, 1), math.clamp(col.G + 0.015, 0, 1), math.clamp(col.B + 0.02, 0, 1))
		Theme.Item = Color3.new(math.clamp(col.R + 0.045, 0, 1), math.clamp(col.G + 0.045, 0, 1), math.clamp(col.B + 0.06, 0, 1))
		Theme.ItemHover = Color3.new(math.clamp(col.R + 0.08, 0, 1), math.clamp(col.G + 0.08, 0, 1), math.clamp(col.B + 0.1, 0, 1))
		applyTheme()
	end

	for _, col in ipairs(BgPresets) do
		local sw = Instance.new("TextButton")
		sw.Size = UDim2.fromOffset(32, 22)
		sw.BackgroundColor3 = col
		sw.BorderSizePixel = 0
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.Parent = bgRow

		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(255, 255, 255)
		st.Transparency = 0.78
		st.Thickness = 1
		st.Parent = sw

		sw.MouseEnter:Connect(function()
			playSound("Scroll")
		end)
		sw.MouseButton1Click:Connect(function()
			playSound("Click")
			setBackground(col)
			if rSlider and gSlider and bSlider then
				rSlider.Set(col.R * 255, true)
				gSlider.Set(col.G * 255, true)
				bSlider.Set(col.B * 255, true)
			end
		end)
	end

	rSlider = Lib:CreateSlider(SettingsDrawer, "R", 0, 255, Theme.Background.R * 255, "", order, function(v)
		setBackground(Color3.fromRGB(math.round(v), math.round(Theme.Background.G * 255), math.round(Theme.Background.B * 255)))
	end); order += 1
	gSlider = Lib:CreateSlider(SettingsDrawer, "G", 0, 255, Theme.Background.G * 255, "", order, function(v)
		setBackground(Color3.fromRGB(math.round(Theme.Background.R * 255), math.round(v), math.round(Theme.Background.B * 255)))
	end); order += 1
	bSlider = Lib:CreateSlider(SettingsDrawer, "B", 0, 255, Theme.Background.B * 255, "", order, function(v)
		setBackground(Color3.fromRGB(math.round(Theme.Background.R * 255), math.round(Theme.Background.G * 255), math.round(v)))
	end); order += 1

	Lib:CreateLabel(SettingsDrawer, "Accent", order); order += 1

	local acRow = Instance.new("Frame")
	acRow.LayoutOrder = order; order += 1
	acRow.Size = UDim2.new(1, 0, 0, 24)
	acRow.BackgroundTransparency = 1
	acRow.Parent = SettingsDrawer

	local acLayout = Instance.new("UIListLayout")
	acLayout.FillDirection = Enum.FillDirection.Horizontal
	acLayout.Padding = UDim.new(0, 6)
	acLayout.Parent = acRow

	for _, col in ipairs(AccentPresets) do
		local sw = Instance.new("TextButton")
		sw.Size = UDim2.fromOffset(32, 22)
		sw.BackgroundColor3 = col
		sw.BorderSizePixel = 0
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.Parent = acRow

		sw.MouseEnter:Connect(function()
			playSound("Scroll")
		end)
		sw.MouseButton1Click:Connect(function()
			playSound("Click")
			Theme.Accent = col
			applyTheme()
			for _, t in ipairs(refreshToggles) do
				t.RefreshTheme()
			end
		end)
	end

	Lib:CreateDivider(SettingsDrawer, order); order += 1
	Lib:CreateLabel(SettingsDrawer, "Background Image", order); order += 1

	local presetRow = Instance.new("Frame")
	presetRow.LayoutOrder = order; order += 1
	presetRow.Size = UDim2.new(1, 0, 0, 24)
	presetRow.BackgroundTransparency = 1
	presetRow.Parent = SettingsDrawer

	local presetLayout = Instance.new("UIListLayout")
	presetLayout.FillDirection = Enum.FillDirection.Horizontal
	presetLayout.Padding = UDim.new(0, 6)
	presetLayout.Parent = presetRow

	local bgInputRef
	for _, preset in ipairs(BgImagePresets) do
		local pBtn = Instance.new("TextButton")
		pBtn.Size = UDim2.new(1 / #BgImagePresets, -4, 1, 0)
		pBtn.BackgroundColor3 = Theme.Item
		pBtn.BackgroundTransparency = 0.26
		pBtn.BorderSizePixel = 0
		pBtn.Font = Enum.Font.GothamSemibold
		pBtn.Text = preset.Name
		pBtn.TextColor3 = Theme.Text
		pBtn.TextSize = 11
		pBtn.AutoButtonColor = false
		pBtn.Parent = presetRow
		table.insert(Registry.Item, pBtn)

		local pSt = Instance.new("UIStroke")
		pSt.Color = Theme.Stroke
		pSt.Thickness = 1
		pSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		pSt.Parent = pBtn

		pBtn.MouseEnter:Connect(function()
			playSound("Scroll")
			tween(pBtn, FAST, { BackgroundColor3 = Theme.ItemHover })
		end)
		pBtn.MouseLeave:Connect(function()
			tween(pBtn, FAST, { BackgroundColor3 = Theme.Item })
		end)
		pBtn.MouseButton1Click:Connect(function()
			playSound("Click")
			setBackgroundImage(preset.Image)
			if bgInputRef then
				bgInputRef.Set(preset.Image, true)
			end
		end)
	end

	bgInputRef = Lib:CreateTextBox(SettingsDrawer, nil, "Image ID / rbxassetid:// / rbxthumb://", "", order, function(txt)
		setBackgroundImage(txt)
		if txt ~= "" then
			Notify("Background Updated", "Custom background image applied.", 2.5)
		end
	end, false); order += 1

	Lib:CreateSlider(SettingsDrawer, "BG Opacity", 0, 100, Config.DefaultBgOpacity, "%", order, function(v)
		BgImage.ImageTransparency = 1 - (v / 100)
	end); order += 1

	Lib:CreateSlider(SettingsDrawer, "BG Dim", 0, 95, Config.DefaultBgDim, "%", order, function(v)
		BgDim.BackgroundTransparency = 1 - (v / 100)
	end); order += 1

	Lib:CreateDivider(SettingsDrawer, order); order += 1

	local soundToggle = Lib:CreateToggle(SettingsDrawer, "UI Sounds", true, order, function(state)
		if Core and Core.Sounds and Core.Sounds.SetEnabled then
			Core.Sounds.SetEnabled(state)
		end
	end); order += 1
	table.insert(refreshToggles, soundToggle)

	Lib:CreateSlider(SettingsDrawer, "Drag Smooth", 4, 30, Config.DragSmoothness, "", order, function(v)
		Config.DragSmoothness = v
	end); order += 1

	Lib:CreateButton(SettingsDrawer, "Reset Position", order, function()
		targetPos = clampPosition(Config.SpawnPosition)
	end)
end

local settingsOpen = false
SettingsBtn.MouseButton1Click:Connect(function()
	playSound("Click")
	settingsOpen = not settingsOpen
	SettingsDrawer.Visible = settingsOpen
	tween(SettingsIcon, SMOOTH, { Rotation = settingsOpen and 90 or 0, ImageColor3 = settingsOpen and Theme.Accent or Theme.SubText })
end)

local MainSection = Lib:CreateSection(BodyScroll, "Main", Icons.home, 2, false)
timeLabelRef = MainSection:AddStatRow("Time", os.date("%H:%M:%S"))
dateLabelRef = MainSection:AddStatRow("Date", os.date("%d.%m.%Y"))
fpsLabelRef = MainSection:AddStatRow("FPS", "0")
pingLabelRef = MainSection:AddStatRow("Ping", "--")
MainSection:AddButton("Test Notification", function()
	Notify("Notification", "All sounds and modules loaded via Core.", 3)
end)
MainSection:AddButton("Delete", unloadGui)

local DemoSection = Lib:CreateSection(BodyScroll, "Components", Icons.layers, 3, false)
local demoToggle = DemoSection:AddToggle("Example Toggle", false, function(state)
	Notify("Toggle Changed", "State: " .. tostring(state), 2)
end)
table.insert(refreshToggles, demoToggle)

DemoSection:AddSlider("Example Slider", 0, 100, 50, "%", function(val)

end)

DemoSection:AddTextBox("Example TextBox", "Type something...", "", function(text, enterPressed)
	if enterPressed and text ~= "" then
		Notify("TextBox", "Entered: " .. text, 2.5)
	end
end, false)

DemoSection:AddDropdown("Example Mode", { "Legit", "Balanced", "Fast" }, "Balanced", function(choice)
	Notify("Mode Selected", tostring(choice), 2)
end)

DemoSection:AddKeybind("Example Keybind", Enum.KeyCode.RightShift, function(key)
	Notify("Keybind", "Bound to " .. key.Name, 2)
end)

local function setGuiVisible(state)
	if destroyed then
		return
	end
	guiOpen = state
	if state then
		Root.Visible = true
		Root.Position = UDim2.fromOffset(math.round(currentPos.X), math.round(currentPos.Y) - 6)
		tween(Root, SMOOTH, { Position = UDim2.fromOffset(math.round(currentPos.X), math.round(currentPos.Y)) })
	else
		local tw = tween(Root, FAST, { Position = UDim2.fromOffset(math.round(currentPos.X), math.round(currentPos.Y) - 6) })
		tw.Completed:Connect(function()
			if not guiOpen then
				Root.Visible = false
			end
		end)
	end
end

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or destroyed then
		return
	end
	if input.KeyCode == Config.ToggleKey then
		setGuiVisible(not guiOpen)
	elseif input.KeyCode == Config.DestroyKey then
		unloadGui()
	end
end))

showWelcome()

return {
	ScreenGui = ScreenGui,
	Notify = Notify,
	SetBackgroundImage = setBackgroundImage,
	Library = Lib,
	Unload = unloadGui,
	MainSection = MainSection,
	BodyScroll = BodyScroll,
}
