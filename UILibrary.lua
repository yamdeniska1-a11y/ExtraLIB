local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local UILibrary = {}

local function defaultTween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

function UILibrary.new(ctx)
	ctx = ctx or {}
	local Theme = ctx.Theme
	local Registry = ctx.Registry
	local bindAccent = ctx.BindAccent or function(obj, prop)
		obj[prop] = Theme.Accent
	end
	local tween = ctx.Tween or defaultTween
	local track = ctx.Track or function(conn)
		return conn
	end
	local FAST = ctx.FAST or TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local SMOOTH = ctx.SMOOTH or TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local playSound = ctx.PlaySound or function() end
	local makeIcon = ctx.MakeIcon or function(parent, image, size, color)
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Size = UDim2.fromOffset(size, size)
		img.Image = image
		img.ImageColor3 = color
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = parent
		return img
	end
	local chevronIcon = ctx.ChevronIcon or "rbxassetid://10709791437"

	local Lib = {}

	local function addStroke(obj, color, thickness, transparency)
		local st = Instance.new("UIStroke")
		st.Color = color or Theme.Stroke
		st.Thickness = thickness or 1
		st.Transparency = transparency or 0
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = obj
		return st
	end

	function Lib:CreateLabel(parent, text, order)
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = order or 1
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.new(1, 0, 0, 14)
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = string.upper(tostring(text or ""))
		lbl.TextColor3 = Theme.Muted
		lbl.TextSize = 10
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = parent
		return lbl
	end

	function Lib:CreateDivider(parent, order)
		local div = Instance.new("Frame")
		div.LayoutOrder = order or 1
		div.Size = UDim2.new(1, 0, 0, 1)
		div.BackgroundColor3 = Theme.Divider
		div.BorderSizePixel = 0
		div.Parent = parent
		if Registry and Registry.Divider then
			table.insert(Registry.Divider, div)
		end
		return div
	end

	function Lib:CreateParagraph(parent, title, content, order)
		local box = Instance.new("Frame")
		box.LayoutOrder = order or 1
		box.Size = UDim2.new(1, 0, 0, 0)
		box.AutomaticSize = Enum.AutomaticSize.Y
		box.BackgroundColor3 = Theme.Item
		box.BackgroundTransparency = 0.28
		box.BorderSizePixel = 0
		box.Parent = parent
		if Registry and Registry.Item then
			table.insert(Registry.Item, box)
		end
		addStroke(box, Theme.Stroke, 1)

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 8)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = box

		local lay = Instance.new("UIListLayout")
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 3)
		lay.Parent = box

		local tLbl = Instance.new("TextLabel")
		tLbl.LayoutOrder = 1
		tLbl.BackgroundTransparency = 1
		tLbl.Size = UDim2.new(1, 0, 0, 14)
		tLbl.Font = Enum.Font.GothamBold
		tLbl.Text = tostring(title or "")
		tLbl.TextColor3 = Theme.Text
		tLbl.TextSize = 12
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.Parent = box

		local cLbl = Instance.new("TextLabel")
		cLbl.LayoutOrder = 2
		cLbl.BackgroundTransparency = 1
		cLbl.Size = UDim2.new(1, 0, 0, 0)
		cLbl.AutomaticSize = Enum.AutomaticSize.Y
		cLbl.Font = Enum.Font.Gotham
		cLbl.Text = tostring(content or "")
		cLbl.TextColor3 = Theme.SubText
		cLbl.TextSize = 11
		cLbl.TextWrapped = true
		cLbl.TextXAlignment = Enum.TextXAlignment.Left
		cLbl.Parent = box

		return {
			SetTitle = function(newTitle)
				tLbl.Text = tostring(newTitle or "")
			end,
			SetContent = function(newContent)
				cLbl.Text = tostring(newContent or "")
			end,
			Frame = box,
		}
	end

	function Lib:CreateStatRow(parent, label, initialValue, order)
		local row = Instance.new("Frame")
		row.LayoutOrder = order or 1
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = Theme.Item
		row.BackgroundTransparency = 0.28
		row.BorderSizePixel = 0
		row.Parent = parent
		if Registry and Registry.Item then
			table.insert(Registry.Item, row)
		end
		addStroke(row, Theme.Stroke, 1)

		local kLbl = Instance.new("TextLabel")
		kLbl.BackgroundTransparency = 1
		kLbl.Position = UDim2.fromOffset(10, 0)
		kLbl.Size = UDim2.new(0.45, 0, 1, 0)
		kLbl.Font = Enum.Font.GothamMedium
		kLbl.Text = tostring(label or "")
		kLbl.TextColor3 = Theme.SubText
		kLbl.TextSize = 12
		kLbl.TextXAlignment = Enum.TextXAlignment.Left
		kLbl.Parent = row

		local vLbl = Instance.new("TextLabel")
		vLbl.BackgroundTransparency = 1
		vLbl.Position = UDim2.new(0.45, 0, 0, 0)
		vLbl.Size = UDim2.new(0.55, -10, 1, 0)
		vLbl.Font = Enum.Font.GothamBold
		vLbl.Text = tostring(initialValue or "")
		vLbl.TextColor3 = Theme.Text
		vLbl.TextSize = 12
		vLbl.TextXAlignment = Enum.TextXAlignment.Right
		vLbl.Parent = row

		return vLbl
	end

	function Lib:CreateButton(parent, text, order, onClick)
		local btn = Instance.new("TextButton")
		btn.LayoutOrder = order or 1
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = Theme.Item
		btn.BackgroundTransparency = 0.28
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.GothamSemibold
		btn.Text = tostring(text or "Button")
		btn.TextColor3 = Theme.Text
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = parent
		if Registry and Registry.Item then
			table.insert(Registry.Item, btn)
		end
		addStroke(btn, Theme.Stroke, 1)

		btn.MouseEnter:Connect(function()
			playSound("Scroll")
			tween(btn, FAST, { BackgroundColor3 = Theme.ItemHover })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, FAST, { BackgroundColor3 = Theme.Item })
		end)
		btn.MouseButton1Click:Connect(function()
			playSound("Click")
			if onClick then
				onClick()
			end
		end)

		return btn
	end

	function Lib:CreateToggle(parent, text, defaultState, order, onChange)
		local state = defaultState == true

		local btn = Instance.new("TextButton")
		btn.LayoutOrder = order or 1
		btn.Size = UDim2.new(1, 0, 0, 32)
		btn.BackgroundColor3 = Theme.Item
		btn.BackgroundTransparency = 0.28
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Parent = parent
		if Registry and Registry.Item then
			table.insert(Registry.Item, btn)
		end
		addStroke(btn, Theme.Stroke, 1)

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -56, 1, 0)
		lbl.Font = Enum.Font.GothamMedium
		lbl.Text = tostring(text or "Toggle")
		lbl.TextColor3 = state and Theme.Text or Theme.SubText
		lbl.TextSize = 12
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = btn

		local trackFrame = Instance.new("Frame")
		trackFrame.AnchorPoint = Vector2.new(1, 0.5)
		trackFrame.Position = UDim2.new(1, -10, 0.5, 0)
		trackFrame.Size = UDim2.fromOffset(34, 16)
		trackFrame.BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(40, 40, 52)
		trackFrame.BorderSizePixel = 0
		trackFrame.Parent = btn

		local trackStroke = addStroke(trackFrame, Theme.Stroke, 1)
		trackStroke.Transparency = state and 0.4 or 0

		local knob = Instance.new("Frame")
		knob.AnchorPoint = Vector2.new(0, 0.5)
		knob.Position = state and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		knob.Size = UDim2.fromOffset(12, 12)
		knob.BackgroundColor3 = Theme.Text
		knob.BorderSizePixel = 0
		knob.Parent = trackFrame

		local function render(animated)
			local targetBg = state and Theme.Accent or Color3.fromRGB(40, 40, 52)
			local targetPos = state and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			local targetText = state and Theme.Text or Theme.SubText
			if animated then
				tween(trackFrame, FAST, { BackgroundColor3 = targetBg })
				tween(knob, FAST, { Position = targetPos })
				tween(lbl, FAST, { TextColor3 = targetText })
			else
				trackFrame.BackgroundColor3 = targetBg
				knob.Position = targetPos
				lbl.TextColor3 = targetText
			end
			trackStroke.Transparency = state and 0.4 or 0
		end

		local function setState(newState, silent)
			state = newState == true
			render(true)
			if not silent and onChange then
				onChange(state)
			end
		end

		btn.MouseEnter:Connect(function()
			playSound("Scroll")
			tween(btn, FAST, { BackgroundColor3 = Theme.ItemHover })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, FAST, { BackgroundColor3 = Theme.Item })
		end)
		btn.MouseButton1Click:Connect(function()
			playSound("Click")
			setState(not state, false)
		end)

		return {
			Get = function()
				return state
			end,
			Set = function(v, silent)
				setState(v, silent)
			end,
			RefreshTheme = function()
				render(false)
			end,
			Frame = btn,
		}
	end

	function Lib:CreateSlider(parent, label, minVal, maxVal, defaultVal, suffix, order, onChange, decimals)
		minVal = tonumber(minVal) or 0
		maxVal = tonumber(maxVal) or 100
		defaultVal = math.clamp(tonumber(defaultVal) or minVal, minVal, maxVal)
		suffix = tostring(suffix or "")
		decimals = tonumber(decimals) or 0

		local function formatVal(v)
			if decimals > 0 then
				return string.format("%." .. decimals .. "f%s", v, suffix)
			end
			return tostring(math.round(v)) .. suffix
		end

		local currentVal = defaultVal

		local holder = Instance.new("Frame")
		holder.LayoutOrder = order or 1
		holder.Size = UDim2.new(1, 0, 0, 34)
		holder.BackgroundTransparency = 1
		holder.Parent = parent

		local nameLbl = Instance.new("TextLabel")
		nameLbl.BackgroundTransparency = 1
		nameLbl.Size = UDim2.new(0.66, 0, 0, 16)
		nameLbl.Font = Enum.Font.GothamMedium
		nameLbl.Text = tostring(label or "Slider")
		nameLbl.TextColor3 = Theme.SubText
		nameLbl.TextSize = 11
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Parent = holder

		local valLbl = Instance.new("TextLabel")
		valLbl.BackgroundTransparency = 1
		valLbl.Position = UDim2.new(0.66, 0, 0, 0)
		valLbl.Size = UDim2.new(0.34, 0, 0, 16)
		valLbl.Font = Enum.Font.GothamBold
		valLbl.Text = formatVal(defaultVal)
		valLbl.TextColor3 = Theme.Text
		valLbl.TextSize = 11
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.Parent = holder

		local trackFrame = Instance.new("Frame")
		trackFrame.Position = UDim2.fromOffset(0, 22)
		trackFrame.Size = UDim2.new(1, 0, 0, 5)
		trackFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
		trackFrame.BorderSizePixel = 0
		trackFrame.Parent = holder

		local range = math.max(0.0001, maxVal - minVal)
		local ratio = math.clamp((defaultVal - minVal) / range, 0, 1)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		fill.BorderSizePixel = 0
		fill.Parent = trackFrame
		bindAccent(fill, "BackgroundColor3")

		local knob = Instance.new("Frame")
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
		knob.Size = UDim2.fromOffset(8, 12)
		knob.BackgroundColor3 = Theme.Text
		knob.BorderSizePixel = 0
		knob.Parent = trackFrame

		local draggingSlider = false
		local function updateFromX(x)
			local rel = math.clamp((x - trackFrame.AbsolutePosition.X) / math.max(1, trackFrame.AbsoluteSize.X), 0, 1)
			local rawVal = minVal + range * rel
			if decimals > 0 then
				local mult = 10 ^ decimals
				rawVal = math.round(rawVal * mult) / mult
			end
			currentVal = rawVal
			fill.Size = UDim2.new(rel, 0, 1, 0)
			knob.Position = UDim2.new(rel, 0, 0.5, 0)
			valLbl.Text = formatVal(rawVal)
			if onChange then
				onChange(rawVal)
			end
		end

		local hitbox = Instance.new("TextButton")
		hitbox.BackgroundTransparency = 1
		hitbox.Position = UDim2.fromOffset(0, 14)
		hitbox.Size = UDim2.new(1, 0, 0, 18)
		hitbox.Text = ""
		hitbox.Parent = holder

		hitbox.MouseEnter:Connect(function()
			playSound("Scroll")
		end)

		hitbox.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				playSound("Click")
				draggingSlider = true
				updateFromX(input.Position.X)
			end
		end)

		track(UserInputService.InputChanged:Connect(function(input)
			if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end))

		track(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = false
			end
		end))

		local function setValue(newVal, silent)
			local clamped = math.clamp(tonumber(newVal) or minVal, minVal, maxVal)
			currentVal = clamped
			local r = math.clamp((clamped - minVal) / range, 0, 1)
			fill.Size = UDim2.new(r, 0, 1, 0)
			knob.Position = UDim2.new(r, 0, 0.5, 0)
			valLbl.Text = formatVal(clamped)
			if not silent and onChange then
				onChange(clamped)
			end
		end

		return {
			Get = function()
				return currentVal
			end,
			Set = setValue,
			Frame = holder,
		}
	end

	function Lib:CreateTextBox(parent, label, placeholder, defaultText, order, onSubmit, clearOnFocus)
		local holder = Instance.new("Frame")
		holder.LayoutOrder = order or 1
		holder.Size = UDim2.new(1, 0, 0, label and 50 or 30)
		holder.BackgroundTransparency = 1
		holder.Parent = parent

		local boxY = 0
		if label and label ~= "" then
			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, 0, 0, 16)
			lbl.Font = Enum.Font.GothamMedium
			lbl.Text = tostring(label)
			lbl.TextColor3 = Theme.SubText
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = holder
			boxY = 20
		end

		local wrap = Instance.new("Frame")
		wrap.Position = UDim2.fromOffset(0, boxY)
		wrap.Size = UDim2.new(1, 0, 0, 30)
		wrap.BackgroundColor3 = Theme.Item
		wrap.BackgroundTransparency = 0.28
		wrap.BorderSizePixel = 0
		wrap.Parent = holder
		if Registry and Registry.Item then
			table.insert(Registry.Item, wrap)
		end

		local stroke = addStroke(wrap, Theme.Stroke, 1)

		local tb = Instance.new("TextBox")
		tb.BackgroundTransparency = 1
		tb.Position = UDim2.fromOffset(10, 0)
		tb.Size = UDim2.new(1, -20, 1, 0)
		tb.Font = Enum.Font.Gotham
		tb.PlaceholderText = tostring(placeholder or "Enter text...")
		tb.PlaceholderColor3 = Theme.Muted
		tb.Text = tostring(defaultText or "")
		tb.TextColor3 = Theme.Text
		tb.TextSize = 12
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.ClearTextOnFocus = clearOnFocus == true
		tb.ClipsDescendants = true
		tb.Parent = wrap

		tb.MouseEnter:Connect(function()
			playSound("Scroll")
		end)

		tb.Focused:Connect(function()
			playSound("Click")
			tween(stroke, FAST, { Color = Theme.Accent })
		end)

		tb.FocusLost:Connect(function(enterPressed)
			tween(stroke, FAST, { Color = Theme.Stroke })
			if onSubmit then
				onSubmit(tb.Text, enterPressed)
			end
		end)

		return {
			Get = function()
				return tb.Text
			end,
			Set = function(val, silent)
				tb.Text = tostring(val or "")
				if not silent and onSubmit then
					onSubmit(tb.Text, false)
				end
			end,
			TextBox = tb,
			Frame = holder,
		}
	end

	function Lib:CreateDropdown(parent, label, options, defaultOption, order, onChange)
		options = options or {}
		local selected = defaultOption or options[1] or "None"
		local isOpen = false

		local container = Instance.new("Frame")
		container.LayoutOrder = order or 1
		container.Size = UDim2.new(1, 0, 0, 0)
		container.AutomaticSize = Enum.AutomaticSize.Y
		container.BackgroundTransparency = 1
		container.Parent = parent

		local cLay = Instance.new("UIListLayout")
		cLay.SortOrder = Enum.SortOrder.LayoutOrder
		cLay.Padding = UDim.new(0, 4)
		cLay.Parent = container

		local headerBtn = Instance.new("TextButton")
		headerBtn.LayoutOrder = 1
		headerBtn.Size = UDim2.new(1, 0, 0, 32)
		headerBtn.BackgroundColor3 = Theme.Item
		headerBtn.BackgroundTransparency = 0.28
		headerBtn.BorderSizePixel = 0
		headerBtn.Text = ""
		headerBtn.AutoButtonColor = false
		headerBtn.Parent = container
		if Registry and Registry.Item then
			table.insert(Registry.Item, headerBtn)
		end
		addStroke(headerBtn, Theme.Stroke, 1)

		local kLbl = Instance.new("TextLabel")
		kLbl.BackgroundTransparency = 1
		kLbl.Position = UDim2.fromOffset(10, 0)
		kLbl.Size = UDim2.new(0.5, 0, 1, 0)
		kLbl.Font = Enum.Font.GothamMedium
		kLbl.Text = tostring(label or "Select")
		kLbl.TextColor3 = Theme.SubText
		kLbl.TextSize = 12
		kLbl.TextXAlignment = Enum.TextXAlignment.Left
		kLbl.Parent = headerBtn

		local vLbl = Instance.new("TextLabel")
		vLbl.BackgroundTransparency = 1
		vLbl.Position = UDim2.new(0.45, 0, 0, 0)
		vLbl.Size = UDim2.new(0.55, -28, 1, 0)
		vLbl.Font = Enum.Font.GothamBold
		vLbl.Text = tostring(selected)
		vLbl.TextColor3 = Theme.Text
		vLbl.TextSize = 11
		vLbl.TextTruncate = Enum.TextTruncate.AtEnd
		vLbl.TextXAlignment = Enum.TextXAlignment.Right
		vLbl.Parent = headerBtn

		local arrow = makeIcon(headerBtn, chevronIcon, 12, Theme.Muted)
		arrow.AnchorPoint = Vector2.new(1, 0.5)
		arrow.Position = UDim2.new(1, -10, 0.5, 0)

		local listFrame = Instance.new("Frame")
		listFrame.LayoutOrder = 2
		listFrame.Size = UDim2.new(1, 0, 0, 0)
		listFrame.AutomaticSize = Enum.AutomaticSize.Y
		listFrame.BackgroundColor3 = Theme.Drawer
		listFrame.BackgroundTransparency = 0.25
		listFrame.BorderSizePixel = 0
		listFrame.Visible = false
		listFrame.Parent = container
		if Registry and Registry.Drawer then
			table.insert(Registry.Drawer, listFrame)
		end
		addStroke(listFrame, Theme.Stroke, 1)

		local lLay = Instance.new("UIListLayout")
		lLay.SortOrder = Enum.SortOrder.LayoutOrder
		lLay.Parent = listFrame

		local function rebuildOptions(newOpts)
			for _, child in ipairs(listFrame:GetChildren()) do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end

			for i, opt in ipairs(newOpts) do
				local oBtn = Instance.new("TextButton")
				oBtn.LayoutOrder = i
				oBtn.Size = UDim2.new(1, 0, 0, 26)
				oBtn.BackgroundColor3 = Theme.ItemHover
				oBtn.BackgroundTransparency = 1
				oBtn.BorderSizePixel = 0
				oBtn.Font = Enum.Font.GothamMedium
				oBtn.Text = "  " .. tostring(opt)
				oBtn.TextColor3 = (opt == selected) and Theme.Accent or Theme.SubText
				oBtn.TextSize = 11
				oBtn.TextXAlignment = Enum.TextXAlignment.Left
				oBtn.AutoButtonColor = false
				oBtn.Parent = listFrame

				oBtn.MouseEnter:Connect(function()
					playSound("Scroll")
					tween(oBtn, FAST, { BackgroundTransparency = 0.4, TextColor3 = Theme.Text })
				end)
				oBtn.MouseLeave:Connect(function()
					tween(oBtn, FAST, { BackgroundTransparency = 1, TextColor3 = (opt == selected) and Theme.Accent or Theme.SubText })
				end)
				oBtn.MouseButton1Click:Connect(function()
					playSound("Click")
					selected = opt
					vLbl.Text = tostring(opt)
					isOpen = false
					listFrame.Visible = false
					tween(arrow, FAST, { Rotation = 0, ImageColor3 = Theme.Muted })
					rebuildOptions(options)
					if onChange then
						onChange(opt)
					end
				end)
			end
		end

		rebuildOptions(options)

		headerBtn.MouseEnter:Connect(function()
			playSound("Scroll")
			tween(headerBtn, FAST, { BackgroundColor3 = Theme.ItemHover })
		end)
		headerBtn.MouseLeave:Connect(function()
			tween(headerBtn, FAST, { BackgroundColor3 = Theme.Item })
		end)
		headerBtn.MouseButton1Click:Connect(function()
			playSound("Click")
			isOpen = not isOpen
			listFrame.Visible = isOpen
			tween(arrow, FAST, { Rotation = isOpen and 90 or 0, ImageColor3 = isOpen and Theme.Accent or Theme.Muted })
		end)

		return {
			Get = function()
				return selected
			end,
			Set = function(val, silent)
				selected = val
				vLbl.Text = tostring(val)
				rebuildOptions(options)
				if not silent and onChange then
					onChange(val)
				end
			end,
			SetOptions = function(newOpts)
				options = newOpts or {}
				rebuildOptions(options)
			end,
			Frame = container,
		}
	end

	function Lib:CreateKeybind(parent, label, defaultKey, order, onKeyChanged)
		local currentKey = defaultKey or Enum.KeyCode.Unknown
		local listening = false

		local btn = Instance.new("TextButton")
		btn.LayoutOrder = order or 1
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = Theme.Item
		btn.BackgroundTransparency = 0.28
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Parent = parent
		if Registry and Registry.Item then
			table.insert(Registry.Item, btn)
		end
		local stroke = addStroke(btn, Theme.Stroke, 1)

		local kLbl = Instance.new("TextLabel")
		kLbl.BackgroundTransparency = 1
		kLbl.Position = UDim2.fromOffset(10, 0)
		kLbl.Size = UDim2.new(0.6, 0, 1, 0)
		kLbl.Font = Enum.Font.GothamMedium
		kLbl.Text = tostring(label or "Keybind")
		kLbl.TextColor3 = Theme.SubText
		kLbl.TextSize = 12
		kLbl.TextXAlignment = Enum.TextXAlignment.Left
		kLbl.Parent = btn

		local vLbl = Instance.new("TextLabel")
		vLbl.BackgroundTransparency = 1
		vLbl.Position = UDim2.new(0.6, 0, 0, 0)
		vLbl.Size = UDim2.new(0.4, -10, 1, 0)
		vLbl.Font = Enum.Font.GothamBold
		vLbl.Text = currentKey.Name
		vLbl.TextColor3 = Theme.Text
		vLbl.TextSize = 11
		vLbl.TextXAlignment = Enum.TextXAlignment.Right
		vLbl.Parent = btn

		btn.MouseEnter:Connect(function()
			playSound("Scroll")
			tween(btn, FAST, { BackgroundColor3 = Theme.ItemHover })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, FAST, { BackgroundColor3 = Theme.Item })
		end)
		btn.MouseButton1Click:Connect(function()
			playSound("Click")
			listening = true
			vLbl.Text = "..."
			tween(stroke, FAST, { Color = Theme.Accent })
		end)

		track(UserInputService.InputBegan:Connect(function(input, gp)
			if not listening or gp then
				return
			end
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape then
					currentKey = Enum.KeyCode.Unknown
				else
					currentKey = input.KeyCode
				end
				listening = false
				vLbl.Text = currentKey.Name
				tween(stroke, FAST, { Color = Theme.Stroke })
				playSound("Click")
				if onKeyChanged then
					onKeyChanged(currentKey)
				end
			end
		end))

		return {
			Get = function()
				return currentKey
			end,
			Set = function(key)
				currentKey = key or Enum.KeyCode.Unknown
				vLbl.Text = currentKey.Name
			end,
			Frame = btn,
		}
	end

	function Lib:CreateSection(parent, title, iconAsset, order, defaultOpen)
		local isOpen = defaultOpen == true

		local holder = Instance.new("Frame")
		holder.LayoutOrder = order or 1
		holder.Size = UDim2.new(1, 0, 0, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.BackgroundTransparency = 1
		holder.Parent = parent

		local hLay = Instance.new("UIListLayout")
		hLay.SortOrder = Enum.SortOrder.LayoutOrder
		hLay.Parent = holder

		local row = Instance.new("TextButton")
		row.LayoutOrder = 1
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = Theme.ItemHover
		row.BackgroundTransparency = isOpen and 0.35 or 1
		row.BorderSizePixel = 0
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = holder

		local indicator = Instance.new("Frame")
		indicator.AnchorPoint = Vector2.new(0, 0.5)
		indicator.Position = UDim2.new(0, 0, 0.5, 0)
		indicator.Size = UDim2.fromOffset(3, 18)
		indicator.BorderSizePixel = 0
		indicator.Visible = isOpen
		indicator.Parent = row
		bindAccent(indicator, "BackgroundColor3")

		local icon = nil
		if iconAsset then
			icon = makeIcon(row, iconAsset, 16, isOpen and Theme.Text or Theme.SubText)
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 14, 0.5, 0)
		end

		local titleLbl = Instance.new("TextLabel")
		titleLbl.BackgroundTransparency = 1
		titleLbl.Position = UDim2.fromOffset(icon and 38 or 16, 0)
		titleLbl.Size = UDim2.new(1, icon and -72 or -50, 1, 0)
		titleLbl.Font = Enum.Font.GothamMedium
		titleLbl.Text = tostring(title or "Section")
		titleLbl.TextColor3 = Theme.Text
		titleLbl.TextSize = 13
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.Parent = row

		local arrow = makeIcon(row, chevronIcon, 14, isOpen and Theme.Text or Theme.Muted)
		arrow.AnchorPoint = Vector2.new(1, 0.5)
		arrow.Position = UDim2.new(1, -12, 0.5, 0)
		arrow.Rotation = isOpen and 90 or 0

		local drawer = Instance.new("Frame")
		drawer.LayoutOrder = 2
		drawer.Size = UDim2.new(1, 0, 0, 0)
		drawer.AutomaticSize = Enum.AutomaticSize.Y
		drawer.BackgroundColor3 = Theme.Drawer
		drawer.BackgroundTransparency = 0.3
		drawer.BorderSizePixel = 0
		drawer.Visible = isOpen
		drawer.Parent = holder
		if Registry and Registry.Drawer then
			table.insert(Registry.Drawer, drawer)
		end

		local dLay = Instance.new("UIListLayout")
		dLay.SortOrder = Enum.SortOrder.LayoutOrder
		dLay.Padding = UDim.new(0, 6)
		dLay.Parent = drawer

		local dPad = Instance.new("UIPadding")
		dPad.PaddingTop = UDim.new(0, 8)
		dPad.PaddingBottom = UDim.new(0, 10)
		dPad.PaddingLeft = UDim.new(0, 12)
		dPad.PaddingRight = UDim.new(0, 12)
		dPad.Parent = drawer

		row.MouseEnter:Connect(function()
			playSound("Scroll")
			if not isOpen then
				tween(row, FAST, { BackgroundTransparency = 0.35 })
				if icon then
					tween(icon, FAST, { ImageColor3 = Theme.Text })
				end
				tween(arrow, FAST, { ImageColor3 = Theme.Text })
			end
		end)
		row.MouseLeave:Connect(function()
			if not isOpen then
				tween(row, FAST, { BackgroundTransparency = 1 })
				if icon then
					tween(icon, FAST, { ImageColor3 = Theme.SubText })
				end
				tween(arrow, FAST, { ImageColor3 = Theme.Muted })
			end
		end)
		row.MouseButton1Click:Connect(function()
			playSound("Click")
			isOpen = not isOpen
			drawer.Visible = isOpen
			indicator.Visible = isOpen
			tween(row, FAST, { BackgroundTransparency = isOpen and 0.35 or 1 })
			if icon then
				tween(icon, FAST, { ImageColor3 = isOpen and Theme.Text or Theme.SubText })
			end
			tween(arrow, SMOOTH, {
				Rotation = isOpen and 90 or 0,
				ImageColor3 = isOpen and Theme.Text or Theme.Muted,
			})
		end)

		local nextOrder = 0
		local function takeOrder(explicitOrder)
			if explicitOrder ~= nil then
				nextOrder = math.max(nextOrder, explicitOrder)
				return explicitOrder
			end
			nextOrder += 1
			return nextOrder
		end

		local SectionAPI = {
			Holder = holder,
			Row = row,
			Content = drawer,
		}

		function SectionAPI:SetOpen(state)
			isOpen = state == true
			drawer.Visible = isOpen
			indicator.Visible = isOpen
			arrow.Rotation = isOpen and 90 or 0
		end

		function SectionAPI:AddLabel(text, o)
			return Lib:CreateLabel(drawer, text, takeOrder(o))
		end

		function SectionAPI:AddDivider(o)
			return Lib:CreateDivider(drawer, takeOrder(o))
		end

		function SectionAPI:AddParagraph(pTitle, pContent, o)
			return Lib:CreateParagraph(drawer, pTitle, pContent, takeOrder(o))
		end

		function SectionAPI:AddStatRow(sLabel, initialValue, o)
			return Lib:CreateStatRow(drawer, sLabel, initialValue, takeOrder(o))
		end

		function SectionAPI:AddButton(bText, callback, o)
			return Lib:CreateButton(drawer, bText, takeOrder(o), callback)
		end

		function SectionAPI:AddToggle(tText, defaultState, callback, o)
			return Lib:CreateToggle(drawer, tText, defaultState, takeOrder(o), callback)
		end

		function SectionAPI:AddSlider(sLabel, minV, maxV, defaultV, suffix, callback, decimals, o)
			return Lib:CreateSlider(drawer, sLabel, minV, maxV, defaultV, suffix, takeOrder(o), callback, decimals)
		end

		function SectionAPI:AddTextBox(tbLabel, placeholder, defaultText, callback, clearOnFocus, o)
			return Lib:CreateTextBox(drawer, tbLabel, placeholder, defaultText, takeOrder(o), callback, clearOnFocus)
		end

		function SectionAPI:AddDropdown(dLabel, options, defaultOption, callback, o)
			return Lib:CreateDropdown(drawer, dLabel, options, defaultOption, takeOrder(o), callback)
		end

		function SectionAPI:AddKeybind(kLabel, defaultKey, callback, o)
			return Lib:CreateKeybind(drawer, kLabel, defaultKey, takeOrder(o), callback)
		end

		return SectionAPI
	end

	return Lib
end

return UILibrary
