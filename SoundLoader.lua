local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

local SoundLoader = {}

local function normalizeSoundId(id)
	if id == nil then
		return ""
	end
	local s = tostring(id):gsub("%s+", "")
	if s == "" or s == "0" then
		return ""
	end
	if s:match("^rbxassetid://") or s:match("^http") then
		return s
	end
	local digits = s:match("(%d+)")
	if digits then
		return "rbxassetid://" .. digits
	end
	return s
end

function SoundLoader.Init(soundConfig)
	soundConfig = soundConfig or {}

	local existing = SoundService:FindFirstChild("ExtraV1_Sounds")
	if existing then
		existing:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "ExtraV1_Sounds"
	folder.Parent = SoundService

	local ids = soundConfig.Ids or {}
	local volumes = soundConfig.Volumes or {}
	local enabled = soundConfig.Enabled ~= false
	local masterVolume = tonumber(soundConfig.MasterVolume) or 1
	local cooldowns = soundConfig.Cooldowns or {
		Scroll = 0.045,
		Click = 0.02,
		Notification = 0.15,
	}

	local sounds = {}
	local lastPlayed = {}
	local preloadList = {}

	local names = { "Scroll", "Click", "Notification" }
	for _, name in ipairs(names) do
		local snd = Instance.new("Sound")
		snd.Name = name
		snd.SoundId = normalizeSoundId(ids[name])
		snd.Volume = (tonumber(volumes[name]) or 0.5) * masterVolume
		snd.Looped = false
		snd.Parent = folder
		sounds[name] = snd
		lastPlayed[name] = 0

		if snd.SoundId ~= "" then
			table.insert(preloadList, snd)
		end
	end

	if #preloadList > 0 then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(preloadList)
			end)
		end)
	end

	local api = {
		Folder = folder,
		Sounds = sounds,
		Enabled = enabled,
		MasterVolume = masterVolume,
	}

	function api.Play(name)
		if not api.Enabled then
			return
		end
		local snd = sounds[name]
		if not snd or not snd.Parent or snd.SoundId == "" then
			return
		end
		local now = os.clock()
		local cd = cooldowns[name] or 0.03
		if now - (lastPlayed[name] or 0) < cd then
			return
		end
		lastPlayed[name] = now

		pcall(function()
			snd.TimePosition = 0
			snd:Play()
		end)
	end

	function api.SetSoundId(name, newId)
		local snd = sounds[name]
		if not snd then
			return
		end
		snd.SoundId = normalizeSoundId(newId)
		if snd.SoundId ~= "" then
			task.spawn(function()
				pcall(function()
					ContentProvider:PreloadAsync({ snd })
				end)
			end)
		end
	end

	function api.SetVolume(name, vol)
		volumes[name] = math.clamp(tonumber(vol) or 0.5, 0, 2)
		local snd = sounds[name]
		if snd then
			snd.Volume = volumes[name] * api.MasterVolume
		end
	end

	function api.SetMasterVolume(vol)
		api.MasterVolume = math.clamp(tonumber(vol) or 1, 0, 2)
		for name, snd in pairs(sounds) do
			snd.Volume = (tonumber(volumes[name]) or 0.5) * api.MasterVolume
		end
	end

	function api.SetEnabled(state)
		api.Enabled = state == true
	end

	function api.Destroy()
		if folder and folder.Parent then
			folder:Destroy()
		end
		table.clear(sounds)
	end

	return api
end

return SoundLoader
