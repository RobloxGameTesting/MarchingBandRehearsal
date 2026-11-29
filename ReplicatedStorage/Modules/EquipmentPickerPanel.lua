local GuiService = game:GetService("GuiService")
local RehearsalUI = require(script.Parent:WaitForChild("RehearsalUI"))
local EquipmentCatalog = require(script.Parent:WaitForChild("EquipmentCatalog"))
local EquipmentPreview = require(script.Parent:WaitForChild("EquipmentPreview"))

local function frame(parent, name) -- 4 equivalent calls inferred from this helper
	local frame2 = Instance.new("Frame")
	frame2.Name = name
	frame2.BackgroundTransparency = 1
	frame2.BorderSizePixel = 0
	frame2.Parent = parent
	return frame2
end

local function displayName(instrument) -- 1 equivalent call inferred from this helper
	return (instrument.Name:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2"):gsub("^%l", string.upper))
end

return {
	Create = function(self, callback, onActivated)
		local parent = frame(self, "ChooseEquipment") -- inferred equivalent call
		parent.Visible = false
		parent.AnchorPoint = Vector2.new(0.5, 0.5)
		parent.Position = UDim2.fromScale(0.5, 0.5)
		parent.SelectionGroup = true
		parent.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
		parent.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
		parent.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
		parent.SelectionBehaviorRight = Enum.SelectionBehavior.Stop

		local header = RehearsalUI.Kit("Header")
		header.Name = "Header"
		header.Size = UDim2.new(1, 0, 0, RehearsalUI.HeaderHeight)
		header.Title.Text = "Choose equipment"
		header.Icon.Image = "rbxassetid://97146358282033"
		header.Parent = parent
		RehearsalUI.BindButtonFeedback(header.Close)
		header.Close.Activated:Connect(onActivated)

		local body = RehearsalUI.Kit("Tile")
		body.Name = "Body"
		local v = RehearsalUI.HeaderHeight + RehearsalUI.Gap
		body.Position = UDim2.fromOffset(0, v)
		body.Size = UDim2.new(1, 0, 1, -v)
		body.Active = true
		body.Parent = parent

		local equipmentList = RehearsalUI.Kit("Scroll")
		equipmentList.Name = "EquipmentList"
		equipmentList.Position = UDim2.fromOffset(RehearsalUI.Pad, RehearsalUI.Pad)
		equipmentList.AutomaticCanvasSize = Enum.AutomaticSize.None
		equipmentList.ScrollingDirection = Enum.ScrollingDirection.Y
		equipmentList.Selectable = false
		equipmentList.UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		equipmentList.UIListLayout.Padding = UDim.new(0, 12)
		equipmentList.Parent = body

		local status = RehearsalUI.Kit("Caption")
		status.Name = "Status"
		status.Position = UDim2.new(0, RehearsalUI.Pad, 1, -RehearsalUI.Pad)
		status.AnchorPoint = Vector2.new(0, 1)
		status.Size = UDim2.new(1, -2 * RehearsalUI.Pad, 0, 32)
		status.Text = ""
		status.TextWrapped = true
		status.Visible = false
		status.Parent = body

		local v2 = {}
		local v3 = {}
		local v4 = nil
		local v5 = nil
		local v6 = false
		local v7 = false
		local v8 = false
		local selectedObject = nil

		local motion = RehearsalUI.Motion(parent, "Top", function()
			self.Enabled = false

			for _, v9 in v3 do
				if not v9.preview then
					continue
				end

				v9.preview:Destroy()
				v9.preview = nil
			end
		end)

		local function refreshPreviews()
			if v8 or not v6 then
				return
			end

			v8 = true
			task.defer(function()
				while v6 do
					local v9 = equipmentList.CanvasPosition.Y - RehearsalUI.Gap
					local v10 = equipmentList.CanvasPosition.Y + equipmentList.AbsoluteWindowSize.Y + RehearsalUI.Gap
					local count = 0
					local v11 = false

					for _, v12 in v3 do
						if v9 < v12.bottom and v12.top < v10 then
							if not v12.preview then
								if count < 1 then
									v12.preview = EquipmentPreview.mount(v12.host, v12.section, v12.tool)
									count += 1
								else
									v11 = true
								end
							end
						elseif v12.preview then
							v12.preview:Destroy()
							v12.preview = nil
						end
					end

					if not v11 then
						break
					end

					task.wait()
				end

				v8 = false
			end)
		end

		local function resize()
			local absoluteSize = self.AbsoluteSize

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
				return
			end

			local v9 = math.min(720, (math.max(1, absoluteSize.X - RehearsalUI.Pad * 2)))
			local v10 = math.min(540, (math.max(1, absoluteSize.Y - RehearsalUI.Pad * 2)))
			parent.Size = UDim2.fromOffset(v9, v10)
			local v11 = not status.Visible and 0 or status.Size.Y.Offset + RehearsalUI.Gap
			equipmentList.Size = UDim2.new(1, -2 * RehearsalUI.Pad, 1, -2 * RehearsalUI.Pad - v11)
			local v12 = math.max(1, v9 - 2 * RehearsalUI.Pad - equipmentList.ScrollBarThickness - RehearsalUI.Gap)
			local fillDirectionMaxCells = math.clamp(
				math.floor((v12 + RehearsalUI.Gap) / (100 + RehearsalUI.Gap)),
				1,
				5
			)
			local v13 = math.floor((v12 - RehearsalUI.Gap * (fillDirectionMaxCells - 1)) / fillDirectionMaxCells)
			local v14 = math.floor(v13 / 1.75) + 32 + 4
			local total = 0

			for _, v15 in v2 do
				local v16 = 22 + math.ceil(#v15.cards / fillDirectionMaxCells) * (v14 + RehearsalUI.Gap) - RehearsalUI.Gap
				v15.frame.Size = UDim2.fromOffset(v12, v16)
				v15.grid.CellSize = UDim2.fromOffset(v13, v14)
				v15.grid.FillDirectionMaxCells = fillDirectionMaxCells

				for k, card in v15.cards do
					card.top = total + 22 + math.floor((k - 1) / fillDirectionMaxCells) * (v14 + RehearsalUI.Gap)
					card.bottom = card.top + v14
				end

				total += v16 + 12
			end

			equipmentList.CanvasSize = UDim2.fromOffset(0, (math.max(0, total - 12)))

			if not v8 then
				if not v6 then
					return
				end

				v8 = true
				task.defer(function()
					while v6 do
						local v15 = equipmentList.CanvasPosition.Y - RehearsalUI.Gap
						local v16 = equipmentList.CanvasPosition.Y + equipmentList.AbsoluteWindowSize.Y + RehearsalUI.Gap
						local count = 0
						local v17 = false

						for _, v18 in v3 do
							if v15 < v18.bottom and v18.top < v16 then
								if not v18.preview then
									if count < 1 then
										v18.preview = EquipmentPreview.mount(v18.host, v18.section, v18.tool)
										count += 1
									else
										v17 = true
									end
								end
							elseif v18.preview then
								v18.preview:Destroy()
								v18.preview = nil
							end
						end

						if not v17 then
							break
						end

						task.wait()
					end

					v8 = false
				end)
			end
		end

		local function addSection(p, layoutOrder)
			local v9 = frame(equipmentList, p.Name) -- inferred equivalent call
			v9.LayoutOrder = layoutOrder
			local caption = RehearsalUI.Kit("Caption")
			caption.Name = "Caption"
			caption.Text = string.upper(p.Name)
			caption.Size = UDim2.new(1, 0, 0, 22 - RehearsalUI.Gap)
			caption.Parent = v9
			local parent2 = frame(v9, "Instruments") -- inferred equivalent call
			parent2.Position = UDim2.fromOffset(0, 22)
			parent2.Size = UDim2.new(1, 0, 1, -22)
			local uiGridLayout = Instance.new("UIGridLayout")
			uiGridLayout.CellPadding = UDim2.fromOffset(RehearsalUI.Gap, RehearsalUI.Gap)
			uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
			uiGridLayout.Parent = parent2
			local v10 = { frame = v9, grid = uiGridLayout, cards = {} }
			table.insert(v2, v10)

			for k, instrument in p.Instruments do
				local kit = RehearsalUI.Kit("Button")
				kit.Name = instrument.Name
				kit.LayoutOrder = k
				kit.Text = ""

				kit.BackgroundColor3 = Color3.new(1, 1, 1)
				kit.BackgroundTransparency = 0.93
				kit.Parent = parent2
				RehearsalUI.BindButtonFeedback(kit)
				RehearsalUI.SetSelected(kit, false)

				kit.InteractionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
				kit.SelectionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
				local host = frame(kit, "Preview") -- inferred equivalent call
				host.Position = UDim2.fromOffset(4, 4)
				host.Size = UDim2.new(1, -8, 1, -36)
				local label = RehearsalUI.Label(kit, "Label", displayName(instrument), 14, true) -- inferred equivalent call
				label.AnchorPoint = Vector2.new(0, 1)
				label.Position = UDim2.new(0, 6, 1, -2)
				label.Size = UDim2.new(1, -12, 0, 32)
				label.TextWrapped = true
				label.TextXAlignment = Enum.TextXAlignment.Center
				local v11 = {
					section = p.Name,
					tool = instrument,
					button = kit,
					host = host,
					top = 0,
					bottom = 0
				}
				table.insert(v10.cards, v11)
				table.insert(v3, v11)
				kit.Activated:Connect(function()
					if v6 and not v7 then
						callback(p.Name, instrument.Name)
					end
				end)
				kit.SelectionGained:Connect(function()
					local y = equipmentList.CanvasPosition.Y
					local v12 = y + equipmentList.AbsoluteWindowSize.Y

					if v11.top < y then
						equipmentList.CanvasPosition = Vector2.new(0, v11.top)
					elseif v12 < v11.bottom then
						equipmentList.CanvasPosition = Vector2.new(0, v11.bottom - equipmentList.AbsoluteWindowSize.Y)
					end
				end)
			end
		end

		local function refreshCatalog()
			local v9 = {}

			for _, v10 in EquipmentCatalog.GetSections() do
				if #v10.Instruments > 0 then
					table.insert(v9, v10)
				end
			end

			local v10 = #v2 == #v9

			for k, v11 in v9 do
				local v12 = v2[k]

				if v12 and v11.Name == v12.frame.Name and #v11.Instruments == #v12.cards then
					for k2, instrument in v11.Instruments do
						if instrument ~= v12.cards[k2].tool then
							v10 = false
							break
						end
					end

					if not v10 then
						break
					end
				else
					v10 = false
					break
				end
			end

			if v10 then
				return
			end

			for _, v11 in v2 do
				v11.frame:Destroy()
			end

			table.clear(v2)
			table.clear(v3)

			for k, v11 in v9 do
				addSection(v11, k)
			end
		end

		local v9 = {
			SetSelected = function(_, p, p2)
				v4 = p
				v5 = p2

				for _, v9 in v3 do
					RehearsalUI.SetSelected(v9.button, v9.section == p and v9.tool.Name == p2)
				end
			end,
			SetPending = function(self, p)
				v7 = p
				header.Title.Text = v7 and "Equipping…" or "Choose equipment"
			end,
			SetError = function(self, value)
				status.Text = value or ""
				status.Visible = status.Text ~= ""
				resize()
			end,
			SetOpen = function(self, interactable)
				if v6 == interactable then
					return
				end

				v6 = interactable
				parent.Interactable = interactable

				if interactable then
					selectedObject = GuiService.SelectedObject
					refreshCatalog()
					self:SetSelected(v4, v5)
					self:SetError(#v3 == 0 and "Equipment is still loading. Try opening the picker again." or "")
					motion(true)

					if RehearsalUI.InputKind() == "Gamepad" then
						local selectedObject2

						if v3[1] then
							selectedObject2 = v3[1].button
						else
							selectedObject2 = header.Close
						end

						GuiService.SelectedObject = selectedObject2
					end
				else
					if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(parent) then
						local selectedObject2

						if selectedObject and selectedObject:IsDescendantOf(game) then
							selectedObject2 = selectedObject
						end

						GuiService.SelectedObject = selectedObject2
					end

					motion(false)
					self:SetPending(false)
				end
			end
		}

		self:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		equipmentList:GetPropertyChangedSignal("CanvasPosition"):Connect(refreshPreviews)
		equipmentList:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(refreshPreviews)
		parent.Destroying:Once(function()
			v6 = false
		end)
		resize()
		return v9
	end
}