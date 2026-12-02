local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Draw = {}
Draw.__index = Draw

local function resolveUiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui
	end
	return LocalPlayer:WaitForChild("PlayerGui", 10)
end

function Draw.new(config)
	local self = setmetatable({}, Draw)
	self.Config = config or {}

	local parent = resolveUiParent()
	if not parent then
		return nil
	end

	local oldGui = parent:FindFirstChild("XenoOverlayGui")
	if oldGui then
		oldGui:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "XenoOverlayGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent

	local canvas = Instance.new("Frame")
	canvas.Name = "Canvas"
	canvas.Size = UDim2.fromScale(1, 1)
	canvas.BackgroundTransparency = 1
	canvas.Parent = gui

	self.Gui = gui
	self.Canvas = canvas
	return self
end

function Draw:Clear()
	if self.Canvas then
		self.Canvas:ClearAllChildren()
	end
end

function Draw:Destroy()
	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
		self.Canvas = nil
	end
end

function Draw:Rectangle(centerPos, size, color)
	if not self.Canvas then return end
	local rect = Instance.new("Frame")
	rect.BackgroundColor3 = color
	rect.BackgroundTransparency = 0.65
	rect.BorderSizePixel = 0
	rect.AnchorPoint = Vector2.new(0.5, 0.5)
	rect.Position = UDim2.fromOffset(centerPos.X, centerPos.Y)
	rect.Size = UDim2.fromOffset(size.X, size.Y)
	rect.Parent = self.Canvas
end

function Draw:Text(centerPos, textStr, color, textSize)
	if not self.Canvas then return end
	local label = Instance.new("TextLabel")
	label.Text = textStr
	label.TextColor3 = color
	label.TextSize = textSize or 14
	label.Font = Enum.Font.SourceSansBold
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromOffset(centerPos.X, centerPos.Y)
	label.Size = UDim2.fromOffset(240, (textSize or 14) + 6)
	label.Parent = self.Canvas
end

function Draw:Circle(centerPos, radius, color)
	if not self.Canvas then return end
	local circle = Instance.new("Frame")
	circle.BackgroundColor3 = color
	circle.BorderSizePixel = 0
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromOffset(centerPos.X, centerPos.Y)
	circle.Size = UDim2.fromOffset(radius * 2, radius * 2)

	local tex = self.Config.Assets and self.Config.Assets.CircleTexture
	if tex and tex ~= "" then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = tex
		img.Parent = circle
	else
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = circle
	end

	circle.Parent = self.Canvas
end

function Draw:Line(startPos, endPos, color, thickness)
	if not self.Canvas then return end
	local delta = endPos - startPos
	local length = delta.Magnitude
	if length <= 0 then return end

	local midPoint = (startPos + endPos) * 0.5
	local angleDeg = math.deg(math.atan2(delta.Y, delta.X))

	local line = Instance.new("Frame")
	line.BackgroundColor3 = color
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.fromOffset(midPoint.X, midPoint.Y)
	line.Size = UDim2.fromOffset(length, thickness or 1)
	line.Rotation = angleDeg

	local tex = self.Config.Assets and self.Config.Assets.LineTexture
	if tex and tex ~= "" then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = tex
		img.Parent = line
	end

	line.Parent = self.Canvas
end

return Draw