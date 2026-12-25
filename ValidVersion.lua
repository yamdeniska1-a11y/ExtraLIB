local ValidVersion = {

	ScriptVersion = "1.0.0",

	StrictPlaceId = true,

	StrictPlaceVersion = true,

	StrictGameId = false,

	AllowStudio = false,

	Places = {

		[9885372266] = {
			Name = "Target Game",
			GameId = 0,
			Version = 1,

		},
	},
}

local function isVersionAllowed(entry, currentVersion)
	if type(entry.Versions) == "table" and #entry.Versions > 0 then
		for _, v in ipairs(entry.Versions) do
			if v == currentVersion then
				return true, table.concat(entry.Versions, ", ")
			end
		end
		return false, table.concat(entry.Versions, ", ")
	end

	if entry.MinVersion ~= nil or entry.MaxVersion ~= nil then
		local minV = entry.MinVersion or -math.huge
		local maxV = entry.MaxVersion or math.huge
		local ok = currentVersion >= minV and currentVersion <= maxV
		local expected = string.format("%s-%s", tostring(entry.MinVersion or "any"), tostring(entry.MaxVersion or "any"))
		return ok, expected
	end

	if entry.Version ~= nil then
		return currentVersion == entry.Version, tostring(entry.Version)
	end

	return true, "any"
end

function ValidVersion.Check()
	local RunService = game:GetService("RunService")
	local placeId = game.PlaceId
	local gameId = game.GameId
	local placeVersion = game.PlaceVersion

	if ValidVersion.AllowStudio and RunService:IsStudio() then
		return true, {
			PlaceId = placeId,
			GameId = gameId,
			PlaceVersion = placeVersion,
			ScriptVersion = ValidVersion.ScriptVersion,
			Name = "Studio",
			ExpectedVersion = "any",
		}
	end

	local entry = ValidVersion.Places[placeId]

	if not entry then
		if ValidVersion.StrictPlaceId then
			return false, {
				Reason = "Unsupported Place",
				Message = string.format(
					"Load cancelled: PlaceId %d is not supported (script v%s, game v%d).",
					placeId,
					ValidVersion.ScriptVersion,
					placeVersion
				),
				PlaceId = placeId,
				PlaceVersion = placeVersion,
				ExpectedVersion = "none",
			}
		end

		return true, {
			PlaceId = placeId,
			GameId = gameId,
			PlaceVersion = placeVersion,
			ScriptVersion = ValidVersion.ScriptVersion,
			Name = "Unlisted",
			ExpectedVersion = "any",
		}
	end

	if ValidVersion.StrictGameId and entry.GameId and entry.GameId ~= 0 and gameId ~= entry.GameId then
		return false, {
			Reason = "GameId Mismatch",
			Message = string.format(
				"Load cancelled: GameId mismatch for %s. Expected %d, got %d (game v%d).",
				entry.Name or tostring(placeId),
				entry.GameId,
				gameId,
				placeVersion
			),
			PlaceId = placeId,
			PlaceVersion = placeVersion,
			ExpectedVersion = tostring(entry.GameId),
		}
	end

	if ValidVersion.StrictPlaceVersion then
		local ok, expectedText = isVersionAllowed(entry, placeVersion)
		if not ok then
			return false, {
				Reason = "Version Mismatch",
				Message = string.format(
					"Load cancelled: Game version mismatch for %s. Valid: v%s, current: v%d (script v%s).",
					entry.Name or tostring(placeId),
					expectedText,
					placeVersion,
					ValidVersion.ScriptVersion
				),
				PlaceId = placeId,
				PlaceVersion = placeVersion,
				ExpectedVersion = expectedText,
			}
		end
	end

	return true, {
		PlaceId = placeId,
		GameId = gameId,
		PlaceVersion = placeVersion,
		ScriptVersion = ValidVersion.ScriptVersion,
		Name = entry.Name or tostring(placeId),
		ExpectedVersion = tostring(entry.Version or "range"),
	}
end

return ValidVersion
