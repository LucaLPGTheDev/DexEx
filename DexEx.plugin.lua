--!strict
-- DexEx Studio Explorer
-- A Roblox Studio plugin for browsing the DataModel in projects you own.
-- Install: create a Plugin Script in Studio and paste this file's contents.

local Selection = game:GetService("Selection")

local TOOLBAR = plugin:CreateToolbar("DexEx")
local OPEN_BUTTON = TOOLBAR:CreateButton(
	"DexExExplorer",
	"Open the DexEx Studio Explorer",
	""
)
OPEN_BUTTON.ClickableWhenViewportHidden = true

local WIDGET_INFO = DockWidgetPluginGuiInfo.new(
	Enum.InitialDockState.Left,
	true,
	false,
	420,
	620,
	300,
	360
)

local widget = plugin:CreateDockWidgetPluginGui("DexEx_StudioExplorer_v1", WIDGET_INFO)
widget.Title = "DexEx Studio Explorer"
widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local COLORS = {
	background = Color3.fromRGB(24, 26, 31),
	panel = Color3.fromRGB(32, 35, 42),
	panel2 = Color3.fromRGB(40, 44, 53),
	text = Color3.fromRGB(235, 238, 244),
	muted = Color3.fromRGB(155, 163, 177),
	accent = Color3.fromRGB(91, 156, 245),
	border = Color3.fromRGB(58, 64, 76),
}

local function make(className: string, props: {[string]: any}, parent: Instance): Instance
	local object = Instance.new(className)
	for key, value in pairs(props) do
		(object :: any)[key] = value
	end
	object.Parent = parent
	return object
end

local root = make("Frame", {
	Name = "Root",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = COLORS.background,
	BorderSizePixel = 0,
}, widget) :: Frame

local header = make("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
}, root) :: Frame

make("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.new(1, -24, 1, 0),
	Font = Enum.Font.GothamBold,
	Text = "DEXEX  /  STUDIO EXPLORER",
	TextColor3 = COLORS.text,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local search = make("TextBox", {
	Name = "Search",
	Position = UDim2.fromOffset(10, 54),
	Size = UDim2.new(1, -20, 0, 34),
	BackgroundColor3 = COLORS.panel2,
	BorderSizePixel = 0,
	ClearTextOnFocus = false,
	Font = Enum.Font.Gotham,
	PlaceholderText = "Search instances by name or class...",
	PlaceholderColor3 = COLORS.muted,
	Text = "",
	TextColor3 = COLORS.text,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
}, root) :: TextBox
make("UICorner", {CornerRadius = UDim.new(0, 6)}, search)
make("UIPadding", {
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 8),
}, search)

local actions = make("Frame", {
	Position = UDim2.fromOffset(10, 96),
	Size = UDim2.new(1, -20, 0, 34),
	BackgroundTransparency = 1,
}, root) :: Frame

local function actionButton(label: string, xScale: number, widthScale: number): TextButton
	local button = make("TextButton", {
		Position = UDim2.new(xScale, 0, 0, 0),
		Size = UDim2.new(widthScale, -4, 1, 0),
		BackgroundColor3 = COLORS.panel2,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamSemibold,
		Text = label,
		TextColor3 = COLORS.text,
		TextSize = 11,
		AutoButtonColor = true,
	}, actions) :: TextButton
	make("UICorner", {CornerRadius = UDim.new(0, 6)}, button)
	return button
end

local refreshButton = actionButton("Refresh", 0, 0.25)
local expandButton = actionButton("Expand", 0.25, 0.25)
local collapseButton = actionButton("Collapse", 0.5, 0.25)
local selectButton = actionButton("Select", 0.75, 0.25)

local split = make("Frame", {
	Position = UDim2.fromOffset(10, 140),
	Size = UDim2.new(1, -20, 1, -150),
	BackgroundTransparency = 1,
}, root) :: Frame

local treePanel = make("Frame", {
	Size = UDim2.new(1, 0, 0.57, -5),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
}, split) :: Frame
make("UICorner", {CornerRadius = UDim.new(0, 6)}, treePanel)

local treeScroll = make("ScrollingFrame", {
	Name = "Tree",
	Position = UDim2.fromOffset(4, 4),
	Size = UDim2.new(1, -38, 1, -8),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, treePanel) :: ScrollingFrame

local treeLayout = make("UIListLayout", {
	Padding = UDim.new(0, 2),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, treeScroll) :: UIListLayout

local scrollRail = make("Frame", {
	Name = "ScrollControls",
	Position = UDim2.new(1, -30, 0, 4),
	Size = UDim2.new(0, 26, 1, -8),
	BackgroundTransparency = 1,
}, treePanel)

local function scrollButton(label: string, y: number): TextButton
	local button = make("TextButton", {
		Position = UDim2.new(0, 0, y, 0),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = COLORS.panel2,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = label,
		TextColor3 = COLORS.text,
		TextSize = 17,
	}, scrollRail) :: TextButton
	make("UICorner", {CornerRadius = UDim.new(0, 6)}, button)
	return button
end

local scrollUpButton = scrollButton("▲", 0)
local scrollDownButton = scrollButton("▼", 1)
scrollDownButton.AnchorPoint = Vector2.new(0, 1)

scrollUpButton.Activated:Connect(function()
	treeScroll.CanvasPosition = Vector2.new(0, math.max(0, treeScroll.CanvasPosition.Y - 160))
end)
scrollDownButton.Activated:Connect(function()
	local maxY = math.max(0, treeScroll.AbsoluteCanvasSize.Y - treeScroll.AbsoluteSize.Y)
	treeScroll.CanvasPosition = Vector2.new(0, math.min(maxY, treeScroll.CanvasPosition.Y + 160))
end)

local propertiesPanel = make("Frame", {
	Position = UDim2.new(0, 0, 0.57, 5),
	Size = UDim2.new(1, 0, 0.43, -5),
	BackgroundColor3 = COLORS.panel,
	BorderSizePixel = 0,
}, split) :: Frame
make("UICorner", {CornerRadius = UDim.new(0, 6)}, propertiesPanel)

make("TextLabel", {
	Position = UDim2.fromOffset(10, 6),
	Size = UDim2.new(1, -20, 0, 22),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "PROPERTIES",
	TextColor3 = COLORS.muted,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
}, propertiesPanel)

local propertiesScroll = make("ScrollingFrame", {
	Position = UDim2.fromOffset(8, 32),
	Size = UDim2.new(1, -16, 1, -40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 5,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.fromOffset(0, 0),
}, propertiesPanel) :: ScrollingFrame
make("UIListLayout", {
	Padding = UDim.new(0, 3),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, propertiesScroll)

local selectedInstance: Instance? = nil
local expanded: {[Instance]: boolean} = {}
local rowButtons: {[Instance]: TextButton} = {}
local MAX_ROWS = 2500

local function clearGui(container: Instance)
	for _, child in ipairs(container:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function displayProperties(target: Instance?)
	clearGui(propertiesScroll)
	if not target then
		make("TextLabel", {
			Size = UDim2.new(1, -4, 0, 28),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = "Select an instance to inspect it.",
			TextColor3 = COLORS.muted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, propertiesScroll)
		return
	end

	local function addProperty(name: string, value: string)
		local row = make("Frame", {
			Size = UDim2.new(1, -4, 0, 30),
			BackgroundColor3 = COLORS.panel2,
			BorderSizePixel = 0,
		}, propertiesScroll)
		make("UICorner", {CornerRadius = UDim.new(0, 4)}, row)
		make("TextLabel", {
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.new(0.38, -8, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamSemibold,
			Text = name,
			TextColor3 = COLORS.muted,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
		make("TextLabel", {
			Position = UDim2.new(0.38, 0, 0, 0),
			Size = UDim2.new(0.62, -8, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = value,
			TextColor3 = COLORS.text,
			TextSize = 10,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
	end

	addProperty("Name", target.Name)
	addProperty("ClassName", target.ClassName)
	addProperty("FullName", target:GetFullName())
	addProperty("Children", tostring(#target:GetChildren()))

	local ok, archivable = pcall(function()
		return target.Archivable
	end)
	if ok then
		addProperty("Archivable", tostring(archivable))
	end

	local attributes = target:GetAttributes()
	for name, value in pairs(attributes) do
		addProperty("Attribute: " .. name, tostring(value))
	end
end

local function selectInstance(target: Instance)
	selectedInstance = target
	Selection:Set({target})
	displayProperties(target)
	for instance, button in pairs(rowButtons) do
		button.BackgroundColor3 = if instance == target then COLORS.accent else COLORS.panel2
	end
end

local function makeRow_REMOVED(target: Instance, depth: number, order: number, filterText: string): boolean
	local nameMatches = string.find(string.lower(target.Name), filterText, 1, true) ~= nil
	local classMatches = string.find(string.lower(target.ClassName), filterText, 1, true) ~= nil
	local matches = filterText == "" or nameMatches or classMatches
	local descendants = target:GetChildren()
	local descendantMatches = false

	if filterText ~= "" then
		for _, child in ipairs(descendants) do
			if makeRow(child, depth + 1, order + 1, filterText) then
				descendantMatches = true
			end
		end
	end

	if not matches and not descendantMatches then
		return false
	end

	local row = make("Frame", {
		Size = UDim2.new(1, -4, 0, 25),
		BackgroundTransparency = 1,
		LayoutOrder = order,
	}, treeScroll)

	local indent = math.min(depth * 13, 130)
	local hasChildren = #descendants > 0
	local disclosure = make("TextButton", {
		Position = UDim2.fromOffset(indent, 0),
		Size = UDim2.fromOffset(22, 24),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = if hasChildren then (if expanded[target] or filterText ~= "" then "▾" else "▸") else "·",
		TextColor3 = COLORS.muted,
		TextSize = 12,
	}, row) :: TextButton

	local button = make("TextButton", {
		Position = UDim2.fromOffset(indent + 22, 0),
		Size = UDim2.new(1, -(indent + 24), 1, 0),
		BackgroundColor3 = if selectedInstance == target then COLORS.accent else COLORS.panel2,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		Text = target.Name .. "   ·   " .. target.ClassName,
		TextColor3 = COLORS.text,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row) :: TextButton
	make("UICorner", {CornerRadius = UDim.new(0, 4)}, button)
	make("UIPadding", {PaddingLeft = UDim.new(0, 7)}, button)

	button.Activated:Connect(function()
		selectInstance(target)
	end)

	disclosure.Activated:Connect(function()
		expanded[target] = not expanded[target]
		if filterText == "" then
			-- Rebuild from the current query after toggling a branch.
			task.defer(function()
				refreshButton:Activate()
			end)
		end
	end)

	rowButtons[target] = button
	return true
end

local function rebuildTree()
	clearGui(treeScroll)
	table.clear(rowButtons)

	local query = string.lower(search.Text)
	local rows = {} :: {{target: Instance, depth: number}}
	local scanned = 0

	local function collect(target: Instance, depth: number): boolean
		if scanned >= MAX_ROWS then
			return false
		end
		scanned += 1

		local nameMatches = string.find(string.lower(target.Name), query, 1, true) ~= nil
		local classMatches = string.find(string.lower(target.ClassName), query, 1, true) ~= nil
		local ownMatch = query == "" or nameMatches or classMatches
		local childMatches = false
		local children = target:GetChildren()

		if query == "" then
			if ownMatch then
				table.insert(rows, {target = target, depth = depth})
			end
			if expanded[target] then
				for _, child in ipairs(children) do
					collect(child, depth + 1)
				end
			end
			return ownMatch
		end

		local matchingChildren = {}
		for _, child in ipairs(children) do
			local before = #rows
			local childMatchesHere = collect(child, depth + 1)
			if childMatchesHere then
				childMatches = true
			end
		end

		if ownMatch or childMatches then
			table.insert(rows, 1, {target = target, depth = depth})
			return true
		end
		return false
	end

	-- Search builds the matching hierarchy; normal browsing follows expanded branches.
	collect(game, 0)

	for index, entry in ipairs(rows) do
		local target = entry.target
		local depth = entry.depth
		local children = target:GetChildren()
		local indent = math.min(depth * 13, 130)
		local row = make("Frame", {
			Size = UDim2.new(1, -4, 0, 30),
			BackgroundTransparency = 1,
			LayoutOrder = index,
		}, treeScroll)

		local disclosure = make("TextButton", {
			Position = UDim2.fromOffset(indent, 0),
			Size = UDim2.fromOffset(26, 29),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = if #children > 0 then (if expanded[target] or query ~= "" then "▾" else "▸") else "·",
			TextColor3 = COLORS.muted,
			TextSize = 14,
		}, row) :: TextButton

		local button = make("TextButton", {
			Position = UDim2.fromOffset(indent + 26, 0),
			Size = UDim2.new(1, -(indent + 28), 1, 0),
			BackgroundColor3 = if selectedInstance == target then COLORS.accent else COLORS.panel2,
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			Text = target.Name .. "   ·   " .. target.ClassName,
			TextColor3 = COLORS.text,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row) :: TextButton
		make("UICorner", {CornerRadius = UDim.new(0, 5)}, button)
		make("UIPadding", {PaddingLeft = UDim.new(0, 8)}, button)

		button.Activated:Connect(function()
			selectInstance(target)
		end)
		disclosure.Activated:Connect(function()
			expanded[target] = not expanded[target]
			rebuildTree()
		end)
		rowButtons[target] = button
	end

	if scanned >= MAX_ROWS then
		make("TextLabel", {
			Size = UDim2.new(1, -8, 0, 30),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = "Display limit reached. Refine your search.",
			TextColor3 = COLORS.muted,
			TextSize = 10,
		}, treeScroll)
	end
end

refreshButton.Activated:Connect(rebuildTree)

expandButton.Activated:Connect(function()
	local function expand(target: Instance, depth: number)
		if depth > 12 then return end
		expanded[target] = true
		for _, child in ipairs(target:GetChildren()) do
			expand(child, depth + 1)
		end
	end
	expand(game, 0)
	rebuildTree()
end)

collapseButton.Activated:Connect(function()
	table.clear(expanded)
	rebuildTree()
end)

selectButton.Activated:Connect(function()
	if selectedInstance and selectedInstance.Parent then
		Selection:Set({selectedInstance})
	end
end)

search:GetPropertyChangedSignal("Text"):Connect(rebuildTree)

Selection.SelectionChanged:Connect(function()
	local current = Selection:Get()
	if #current == 1 then
		selectedInstance = current[1]
		displayProperties(selectedInstance)
		for instance, button in pairs(rowButtons) do
			button.BackgroundColor3 = if instance == selectedInstance then COLORS.accent else COLORS.panel2
		end
	end
end)

OPEN_BUTTON.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

rebuildTree()
displayProperties(nil)
