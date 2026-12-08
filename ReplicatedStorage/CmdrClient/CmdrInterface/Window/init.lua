local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local v = { Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.Touch }

local color = Color3.fromRGB(255, 255, 255)
local color2 = Color3.fromRGB(255, 73, 73)
local color3 = Color3.fromRGB(255, 223, 93)

local LocalPlayer = Players.LocalPlayer

local function isPositionOutsideGui(position: Vector3, frame): boolean -- 1 equivalent call inferred from this helper
	local absolutePosition = frame.AbsolutePosition
	local absoluteSize = frame.AbsoluteSize
	return position.X < absolutePosition.X
		or position.X > absolutePosition.X + absoluteSize.X
		or position.Y < absolutePosition.Y
		or position.Y > absolutePosition.Y + absoluteSize.Y
end

local function buildAutoCompleteText(command, arg, p: string)
	local alias = command.Alias

	for _, argument in command.Arguments do
		local rawSegments = argument.RawSegments

		if argument == arg then
			rawSegments[#rawSegments] = p
		end

		local formatted = `{argument.Prefix}{table.concat(rawSegments, ",")}`

		if formatted:find(" ") or formatted == "" then
			formatted = ("%q"):format(formatted)
		end

		alias = `{alias} {formatted}`

		if argument == arg then
			break
		end
	end

	return alias
end

return function(state, object)
	local frame = state.Gui:WaitForChild("Frame")
	local v2 = {
		_entry = frame:WaitForChild("Entry"),
		_lineTemplate = frame:WaitForChild("Line"),
		_previousChatWindowEnabled = nil,
		_previousChatInputBarEnabled = nil,
		_previousChannelTabsEnabled = nil,
		_previousMouseBehavior = nil,
		_hasLostFocus = false,
		_valid = true,
		_errorText = nil,
		_historyState = nil,
		_pressCount = 0,
		_lastPressTime = 0
	}

	function v2:GetLabelText()
		return self._entry.TextLabel.Text
	end

	function v2:UpdateLabelText()
		local placeName = state._placeName
		self._entry.TextLabel.Text = `{LocalPlayer.Name}{(not placeName or placeName == "") and "" or `@{placeName}`}$`
	end

	function v2:UpdateWindowHeight()
		local uiListLayout = frame.UIListLayout
		local uiPadding = frame.UIPadding
		local v3 = uiListLayout.AbsoluteContentSize.Y + uiPadding.PaddingTop.Offset + uiPadding.PaddingBottom.Offset

		local x = frame.Size.X
		local v4 = math.clamp(v3, 0, 300)

		frame.Size = UDim2.new(x.Scale, x.Offset, 0, v4)
		frame.CanvasPosition = Vector2.new(0, v3)
		object:_updateContainerPosition()
	end

	function v2:_setEntryText(text: string)
		self._entry.TextBox.Text = text

		if self:IsVisible() then
			self._entry.TextBox.CursorPosition = #text + 1
			self:UpdateWindowHeight()
		end
	end

	function v2:GetEntryText()
		return self._entry.TextBox.Text:gsub("\t", "")
	end

	function v2:AddLine(p, options)
		local color4 = options or {}
		local v3 = tostring(p)

		local v4 = typeof(color4) == "Color3" and { Color = color4 } or color4

		if v3 == "" then
			self:UpdateWindowHeight()
			return
		end

		local clone = self._lineTemplate:Clone()
		clone.Text = state.Util.EmulateTabstops(v3, 8)
		clone.TextColor3 = v4.Color or clone.TextColor3
		clone.RichText = v4.RichText or false
		clone.Parent = frame
	end

	function v2:_setChatEnabled(flag: boolean)
		if flag then
			TextChatService.ChatWindowConfiguration.Enabled = self._previousChatWindowEnabled == nil
				or self._previousChatWindowEnabled

			TextChatService.ChatInputBarConfiguration.Enabled = self._previousChatInputBarEnabled == nil
				or self._previousChatInputBarEnabled

			TextChatService.ChannelTabsConfiguration.Enabled = self._previousChannelTabsEnabled == nil
				or self._previousChannelTabsEnabled
		else
			self._previousChatWindowEnabled = TextChatService.ChatWindowConfiguration.Enabled
			self._previousChatInputBarEnabled = TextChatService.ChatInputBarConfiguration.Enabled
			self._previousChannelTabsEnabled = TextChatService.ChannelTabsConfiguration.Enabled

			TextChatService.ChatWindowConfiguration.Enabled = false
			TextChatService.ChatInputBarConfiguration.Enabled = false
			TextChatService.ChannelTabsConfiguration.Enabled = false
		end
	end

	function v2:_setMouseUnlocked(flag: boolean)
		if flag then
			if not state._activationUnlocksMouse then
				return
			end

			self._previousMouseBehavior = UserInputService.MouseBehavior
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		else
			if not self._previousMouseBehavior then
				return
			end

			UserInputService.MouseBehavior = self._previousMouseBehavior
			self._previousMouseBehavior = nil
		end
	end

	function v2:SetVisible(visible: boolean)
		frame.Visible = visible

		if visible then
			self:_setChatEnabled(false)
			self:_setMouseUnlocked(true)

			self._entry.TextBox:CaptureFocus()
			self:_setEntryText("")
		else
			self:_setChatEnabled(true)
			self:_setMouseUnlocked(false)

			object:Hide()
			self._entry.TextBox:ReleaseFocus()
		end

		state.Toggled:Fire(visible)
	end

	function v2:IsVisible()
		return frame.Visible
	end

	function v2:Hide()
		self:SetVisible(false)
	end

	function v2:Show()
		self:SetVisible(true)
	end

	function v2:_setIsValidInput(valid: boolean, errorText: string?)
		local textBox = self._entry.TextBox
		local textColor = if valid then color else color2
		textBox.TextColor3 = textColor
		self._valid = valid
		self._errorText = errorText
	end

	function v2:HideInvalidState()
		self._entry.TextBox.TextColor3 = color
	end

	function v2:_traverseHistory(p: number)
		local history = state.Dispatcher:GetHistory()

		if not self._historyState then
			self._historyState = {
				Position = #history + 1,
				InitialText = self:GetEntryText()
			}
		end

		self._historyState.Position = math.clamp(self._historyState.Position + p, 1, #history + 1)
		local v3

		if self._historyState.Position == #history + 1 then
			v3 = self._historyState.InitialText
		else
			v3 = history[self._historyState.Position]
		end

		self:_setEntryText(v3)
	end

	function v2:_clearHistoryState()
		self._historyState = nil
	end

	function v2:_selectVertical(p: number)
		if object:IsVisible() and not self._historyState then
			object:Select(p)
		else
			self:_traverseHistory(p)
		end
	end

	function v2._processEntry(p: string)
		local trimString = state.Util.TrimString(p)

		if #trimString == 0 then
			return
		end

		v2:AddLine(`{v2:GetLabelText()} {trimString}`, color3)
		v2:AddLine(state.Dispatcher:EvaluateAndRun(trimString, LocalPlayer, { IsHuman = true }))
	end

	function v2:_loseFocus(flag: boolean)
		if self._hasLostFocus then
			return
		end

		local text = self._entry.TextBox.Text
		self:_clearHistoryState()

		if self:IsVisible() and GuiService.MenuIsOpen then
			self:Hide()
		end

		if flag then
			self._hasLostFocus = true

			if self._valid then
				self:_setEntryText("")
				self._processEntry(text)
			else
				self:AddLine(self._errorText, Color3.fromRGB(255, 153, 153))
			end

			self._hasLostFocus = false
		end
	end

	function v2:_handleActivationKey()
		if not state._enabled then
			return
		end

		local now = os.clock()

		if state._mashToEnable then
			self._pressCount = not (now - self._lastPressTime < 1) and 1 or self._pressCount + 1
			self._lastPressTime = now

			if self._pressCount >= 5 then
				self._pressCount = 0
				state._mashToEnable = false
				self:SetVisible(true)
			end
		else
			self:SetVisible(not self:IsVisible())
		end
	end

	function v2:_handleTabCompletion()
		local selectedItem = object:GetSelectedItem()
		local entryText = self:GetEntryText()

		if selectedItem and not (entryText:sub(#entryText, #entryText):match("%s") and object.LastItem) then
			local v3 = selectedItem[2]

			local command = object.Command
			local v4

			if command then
				if object.NumArgs == #command.ArgumentDefinitions then
					v4 = false
				else
					v4 = not object.IsPartial
				end

				v3 = buildAutoCompleteText(command, object.Arg, v3)
			else
				v4 = true
			end

			task.wait()
			self:_setEntryText(`{v3}{v4 and " " or ""}`)
		else
			task.wait()
			self:_setEntryText(entryText)
		end
	end

	function v2:_beginInput(data, flag: boolean)
		if GuiService.MenuIsOpen then
			self:Hide()
		end

		if flag and not self:IsVisible() then
			return
		end

		if table.find(state._activationKeys, data.KeyCode) then
			task.defer(self._handleActivationKey, self)
		elseif state._enabled then
			if not self:IsVisible() then
				return
			end

			if state._hideOnLostFocus and table.find(v, data.UserInputType) then
				if isPositionOutsideGui(data.Position, frame) then -- inferred equivalent call
					self:Hide()
				end
			elseif data.KeyCode == Enum.KeyCode.Escape then
				self:Hide()
			elseif data.KeyCode == Enum.KeyCode.Backspace and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				self:_setEntryText("")
			elseif data.KeyCode == Enum.KeyCode.Down then
				self:_selectVertical(1)
			elseif data.KeyCode == Enum.KeyCode.Up then
				self:_selectVertical(-1)
			elseif data.KeyCode == Enum.KeyCode.Return then
				task.wait()
				self:_setEntryText(self:GetEntryText():gsub("\n", ""):gsub("\r", ""))
			elseif data.KeyCode ~= Enum.KeyCode.Tab then
				self:_clearHistoryState()
			elseif self._entry.TextBox.IsFocused then
				self:_handleTabCompletion()
			else
				self._entry.TextBox:CaptureFocus()
			end
		elseif self:IsVisible() then
			self:Hide()
		end
	end

	function v2._handleArgumentAutoComplete(command, list, list2: string, flag: boolean, flag2: boolean)
		local v3, v4 = command:Validate()
		v2:_setIsValidInput(v3, `Validation errors: {v4 or ""}`)

		local argument = command:GetArgument(#list)

		if not argument then
			return
		end

		local v5 = {}
		local textSegmentInProgress = argument.TextSegmentInProgress
		local isPartial = false

		if argument.RawSegmentsAreAutocomplete then
			for i, rawSegment in ipairs(argument.RawSegments) do
				v5[i] = { rawSegment, rawSegment }
			end
		else
			local autocomplete, v6 = argument:GetAutocomplete()
			isPartial = (v6 or {}).IsPartial or false

			for i, v7 in ipairs(autocomplete) do
				v5[i] = { textSegmentInProgress, v7 }
			end
		end

		local v6, description

		if #textSegmentInProgress > 0 then
			v6, description = argument:Validate()
		else
			v6 = true
		end

		if not flag2 and v6 then
			v2:HideInvalidState()
		end

		local v7 = {
			at = flag2 and #list2 - #textSegmentInProgress + (flag and -1 or 0),
			prefix = #argument.RawSegments ~= 1 and "" or argument.Prefix,
			isLast = #command.Arguments == #command.ArgumentDefinitions and #textSegmentInProgress > 0,
			numArgs = #list,
			command = command,
			arg = argument,
			name = `{argument.Name}{argument.Required and "" or "?"}`,
			type = argument.Type.DisplayName,
			description = 0,
			invalid = 0,
			isPartial = 0
		}

		if v6 then
			description = argument.Object.Description
		end

		v7.description = description
		v7.invalid = not v6
		v7.isPartial = isPartial
		return object:Show(v5, v7)
	end

	function v2._handleCommandAutoComplete(value: string, p)
		v2:_setIsValidInput(true)

		local command = state.Registry:GetCommand(value)
		local v3 = nil

		if command and not command._isHidden then
			v3 = {
				command.Name,
				command.Name,
				options = { name = command.Name, description = command.Description }
			}

			local v4 = command.Args and command.Args[1]

			if type(v4) == "function" then
				v4 = v4(p)
			end

			if v4 and not v4.Optional and v4.Default == nil then
				v2:_setIsValidInput(false, "This command has required arguments.")
				v2:HideInvalidState()
			end
		else
			v2:_setIsValidInput(
				false,
				`{value} is not a valid command name. Use the help command to see all available commands.`
			)
		end

		local v4 = { v3 }

		for _, v5 in ipairs(state.Registry:GetCommandNames(true)) do
			if not (value:lower() == v5:lower():sub(1, #value) and (not v3 or v3[1] ~= v5)) then
				continue
			end

			local command2 = state.Registry:GetCommand(v5)
			v4[#v4 + 1] = {
				value,
				v5,
				options = { name = command2.Name, description = command2.Description }
			}
		end

		return object:Show(v4)
	end

	function v2._onTextChanged(value: string)
		local evaluate = state.Dispatcher:Evaluate(value, LocalPlayer, true)
		local splitString = state.Util.SplitString(value)
		local v3 = table.remove(splitString, 1)

		local v4 = value:sub(#value, #value):match("%s") ~= nil
		local v5

		if evaluate then
			splitString = state.Util.MashExcessArguments(splitString, #evaluate.Object.Args)
			v5 = #splitString == #evaluate.Object.Args
		else
			v5 = false
		end

		local v6 = v3 and #splitString > 0

		if v4 and not v5 then
			splitString[#splitString + 1] = ""
			v6 = true
		end

		if evaluate and v6 then
			v2._handleArgumentAutoComplete(evaluate, splitString, value, v4, v5)
			return
		end

		if v3 and #splitString == 0 then
			v2._handleCommandAutoComplete(v3, evaluate)
			return
		end

		v2:_setIsValidInput(false, "Use the help command to see all available commands.")
		object:Hide()
	end

	v2._entry.TextBox.FocusLost:Connect(function(flag: boolean)
		v2:_loseFocus(flag)
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		v2:_beginInput(input, gameProcessed)
	end)

	v2._entry.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
		frame.CanvasPosition = Vector2.new(0, frame.AbsoluteCanvasSize.Y)

		if v2._entry.TextBox.Text:match("\t") then
			v2._entry.TextBox.Text = v2._entry.TextBox.Text:gsub("\t", "")
		else
			v2._onTextChanged(v2._entry.TextBox.Text)
		end
	end)

	frame.ChildAdded:Connect(function()
		task.defer(v2.UpdateWindowHeight, v2)
	end)

	v2._lineTemplate.Parent = script

	return v2
end