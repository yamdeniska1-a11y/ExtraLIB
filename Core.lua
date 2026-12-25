local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local BASE_URL = "https://raw.githubusercontent.com/yamdeniska1-a11y/ExtraLIB/main/"

local URLS = {
	SoundLoader  = BASE_URL .. "SoundLoader.lua",
	ValidVersion = BASE_URL .. "ValidVersion.lua",
	UILibrary    = BASE_URL .. "UILibrary.lua",
	GUI          = BASE_URL .. "GUI.lua",
}

local SOUND_CONFIG = {
	Enabled = true,
	MasterVolume = 1,
	Ids = {
		Scroll       = "rbxassetid://0",
		Click        = "rbxassetid://0",
		Notification = "rbxassetid://0",
	},
	Volumes = {
		Scroll       = 0.35,
		Click        = 0.50,
		Notification = 0.65,
	},
	Cooldowns = {
		Scroll       = 0.045,
		Click        = 0.02,
		Notification = 0.15,
	},
}

if getgenv and getgenv().ExtraCore then
	pcall(function()
		if getgenv().ExtraCore.GUI and getgenv().ExtraCore.GUI.Unload then
			getgenv().ExtraCore.GUI.Unload()
		elseif getgenv().ExtraCore.Sounds and getgenv().ExtraCore.Sounds.Destroy then
			getgenv().ExtraCore.Sounds.Destroy()
		end
	end)
end

local function getAlertParent()
	local parent = nil
	local okCore = pcall(function()
		local test = Instance.new("Folder")
		test.Parent = CoreGui
		test:Destroy()
		parent = CoreGui
	end)
	if not okCore or not parent then
		local lp = Players.LocalPlayer
		if lp then
			parent = lp:FindFirstChild("PlayerGui")
		end
	end
	return parent
end

local function showFallbackToast(title, message, duration, accentColor)
	duration = duration or 6
	accentColor = accentColor or Color3.fromRGB(235, 75, 90)

	local parent = getAlertParent()
	if not parent then
		return
	end

	local old = parent:FindFirstChild("ExtraCoreAlert")
	if old then
		old:Destroy()
	end

	local sg = Instance.new("ScreenGui")
	sg.Name = "ExtraCoreAlert"
	sg.IgnoreGuiInset = true
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 100
	sg.Parent = parent

	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(1, 1)
	box.Position = UDim2.new(1, 320, 1, -18)
	box.Size = UDim2.fromOffset(310, 76)
	box.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
	box.BorderSizePixel = 0
	box.Parent = sg

	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(44, 44, 58)
	st.Thickness = 1
	st.Parent = box

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, 0)
	bar.BackgroundColor3 = accentColor
	bar.BorderSizePixel = 0
	bar.Parent = box

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.fromOffset(14, 10)
	tLbl.Size = UDim2.new(1, -24, 0, 18)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.Text = tostring(title)
	tLbl.TextColor3 = Color3.fromRGB(238, 238, 244)
	tLbl.TextSize = 13
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = box

	local mLbl = Instance.new("TextLabel")
	mLbl.BackgroundTransparency = 1
	mLbl.Position = UDim2.fromOffset(14, 29)
	mLbl.Size = UDim2.new(1, -24, 0, 38)
	mLbl.Font = Enum.Font.Gotham
	mLbl.Text = tostring(message)
	mLbl.TextColor3 = Color3.fromRGB(180, 180, 195)
	mLbl.TextSize = 11
	mLbl.TextWrapped = true
	mLbl.TextYAlignment = Enum.TextYAlignment.Top
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.Parent = box

	TweenService:Create(
		box,
		TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = UDim2.new(1, -18, 1, -18) }
	):Play()

	task.delay(duration, function()
		if not sg.Parent then
			return
		end
		local tw = TweenService:Create(
			box,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(1, 320, 1, -18) }
		)
		tw:Play()
		tw.Completed:Wait()
		if sg.Parent then
			sg:Destroy()
		end
	end)
end

local function showConfirmToast(title, message, playSoundFn)
	local parent = getAlertParent()
	if not parent then
		return false
	end

	local old = parent:FindFirstChild("ExtraCoreAlert")
	if old then
		old:Destroy()
	end

	local sg = Instance.new("ScreenGui")
	sg.Name = "ExtraCoreAlert"
	sg.IgnoreGuiInset = true
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 100
	sg.Parent = parent

	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(1, 1)
	box.Position = UDim2.new(1, 330, 1, -18)
	box.Size = UDim2.fromOffset(320, 118)
	box.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
	box.BorderSizePixel = 0
	box.Parent = sg

	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(44, 44, 58)
	st.Thickness = 1
	st.Parent = box

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, 0)
	bar.BackgroundColor3 = Color3.fromRGB(245, 168, 52)
	bar.BorderSizePixel = 0
	bar.Parent = box

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.fromOffset(14, 10)
	tLbl.Size = UDim2.new(1, -24, 0, 18)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.Text = tostring(title)
	tLbl.TextColor3 = Color3.fromRGB(238, 238, 244)
	tLbl.TextSize = 13
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = box

	local mLbl = Instance.new("TextLabel")
	mLbl.BackgroundTransparency = 1
	mLbl.Position = UDim2.fromOffset(14, 30)
	mLbl.Size = UDim2.new(1, -24, 0, 44)
	mLbl.Font = Enum.Font.Gotham
	mLbl.Text = tostring(message)
	mLbl.TextColor3 = Color3.fromRGB(180, 180, 195)
	mLbl.TextSize = 11
	mLbl.TextWrapped = true
	mLbl.TextYAlignment = Enum.TextYAlignment.Top
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.Parent = box

	local btnRow = Instance.new("Frame")
	btnRow.BackgroundTransparency = 1
	btnRow.Position = UDim2.fromOffset(14, 80)
	btnRow.Size = UDim2.new(1, -28, 0, 26)
	btnRow.Parent = box

	local yesBtn = Instance.new("TextButton")
	yesBtn.Size = UDim2.new(0.5, -4, 1, 0)
	yesBtn.Position = UDim2.new(0, 0, 0, 0)
	yesBtn.BackgroundColor3 = Color3.fromRGB(56, 178, 108)
	yesBtn.BackgroundTransparency = 0.15
	yesBtn.BorderSizePixel = 0
	yesBtn.Font = Enum.Font.GothamBold
	yesBtn.Text = "Yes"
	yesBtn.TextColor3 = Color3.fromRGB(238, 238, 244)
	yesBtn.TextSize = 12
	yesBtn.AutoButtonColor = false
	yesBtn.Parent = btnRow

	local yesStroke = Instance.new("UIStroke")
	yesStroke.Color = Color3.fromRGB(56, 178, 108)
	yesStroke.Thickness = 1
	yesStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	yesStroke.Parent = yesBtn

	local noBtn = Instance.new("TextButton")
	noBtn.Size = UDim2.new(0.5, -4, 1, 0)
	noBtn.Position = UDim2.new(0.5, 4, 0, 0)
	noBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
	noBtn.BorderSizePixel = 0
	noBtn.Font = Enum.Font.GothamBold
	noBtn.Text = "No"
	noBtn.TextColor3 = Color3.fromRGB(238, 238, 244)
	noBtn.TextSize = 12
	noBtn.AutoButtonColor = false
	noBtn.Parent = btnRow

	local noStroke = Instance.new("UIStroke")
	noStroke.Color = Color3.fromRGB(235, 75, 90)
	noStroke.Thickness = 1
	noStroke.Transparency = 0.35
	noStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	noStroke.Parent = noBtn

	local decided = false
	local result = false

	local function closeWith(choice)
		if decided then
			return
		end
		decided = true
		result = choice
		if playSoundFn then
			playSoundFn("Click")
		end
		local tw = TweenService:Create(
			box,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(1, 330, 1, -18) }
		)
		tw:Play()
		tw.Completed:Wait()
		if sg.Parent then
			sg:Destroy()
		end
	end

	yesBtn.MouseEnter:Connect(function()
		if playSoundFn then
			playSoundFn("Scroll")
		end
		TweenService:Create(yesBtn, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
	end)
	yesBtn.MouseLeave:Connect(function()
		TweenService:Create(yesBtn, TweenInfo.new(0.12), { BackgroundTransparency = 0.15 }):Play()
	end)
	noBtn.MouseEnter:Connect(function()
		if playSoundFn then
			playSoundFn("Scroll")
		end
		TweenService:Create(noBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(38, 22, 26) }):Play()
	end)
	noBtn.MouseLeave:Connect(function()
		TweenService:Create(noBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(22, 22, 30) }):Play()
	end)

	yesBtn.MouseButton1Click:Connect(function()
		closeWith(true)
	end)
	noBtn.MouseButton1Click:Connect(function()
		closeWith(false)
	end)

	TweenService:Create(
		box,
		TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = UDim2.new(1, -18, 1, -18) }
	):Play()

	while not decided and sg.Parent do
		task.wait(0.05)
	end

	return result
end

local function fetchModule(name, url, ...)
	local args = table.pack(...)
	local okGet, source = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not okGet or type(source) ~= "string" or source == "" then
		return false, nil, string.format("Failed to download %s from URL.", name)
	end

	local fn, compileErr = loadstring(source, name)
	if not fn then
		return false, nil, string.format("Failed to compile %s: %s", name, tostring(compileErr))
	end

	local okRun, result = pcall(fn, table.unpack(args, 1, args.n))
	if not okRun then
		return false, nil, string.format("Runtime error in %s: %s", name, tostring(result))
	end

	return true, result, nil
end

local Core = {
	URLS = URLS,
	SoundConfig = SOUND_CONFIG,
	Sounds = nil,
	ValidVersion = nil,
	VersionInfo = nil,
	UILibrary = nil,
	GUI = nil,
}

function Core.PlaySound(name)
	if Core.Sounds and Core.Sounds.Play then
		Core.Sounds.Play(name)
	end
end

function Core.Notify(title, message, duration, color)
	if Core.GUI and Core.GUI.Notify then
		Core.GUI.Notify(title, message, duration, color)
	else
		Core.PlaySound("Notification")
		showFallbackToast(title, message, duration, color)
	end
end

if getgenv then
	getgenv().ExtraCore = Core
end

local okSound, SoundLoader, errSound = fetchModule("SoundLoader", URLS.SoundLoader)
if not okSound or type(SoundLoader) ~= "table" or type(SoundLoader.Init) ~= "function" then
	showFallbackToast("EXTRA V1 • Loader Error", errSound or "Invalid SoundLoader module.", 6)
	return Core
end
Core.Sounds = SoundLoader.Init(SOUND_CONFIG)

local okVer, ValidVersion, errVer = fetchModule("ValidVersion", URLS.ValidVersion)
if not okVer or type(ValidVersion) ~= "table" or type(ValidVersion.Check) ~= "function" then
	Core.PlaySound("Notification")
	showFallbackToast("EXTRA V1 • Version Error", errVer or "Invalid ValidVersion module.", 6)
	return Core
end
Core.ValidVersion = ValidVersion

local isValid, versionInfo = ValidVersion.Check()
Core.VersionInfo = versionInfo

if not isValid then
	Core.PlaySound("Notification")
	local msg = tostring(versionInfo.Message or "Game version does not match ValidVersion.")
	msg = msg:gsub("^Load cancelled:%s*", "") .. " Load anyway at your own risk?"
	local proceed = showConfirmToast(
		"EXTRA V1 • " .. tostring(versionInfo.Reason or "Version Mismatch"),
		msg,
		Core.PlaySound
	)
	if not proceed then
		return Core
	end
end

local okLib, UILibrary, errLib = fetchModule("UILibrary", URLS.UILibrary)
if not okLib or type(UILibrary) ~= "table" or type(UILibrary.new) ~= "function" then
	Core.PlaySound("Notification")
	showFallbackToast("EXTRA V1 • Library Error", errLib or "Invalid UILibrary module.", 6)
	return Core
end
Core.UILibrary = UILibrary

local okGui, GuiAPI, errGui = fetchModule("GUI", URLS.GUI, Core)
if not okGui then
	Core.PlaySound("Notification")
	showFallbackToast("EXTRA V1 • GUI Error", errGui or "Failed to load GUI.", 6)
	return Core
end
Core.GUI = GuiAPI

return Core
