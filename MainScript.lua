if getgenv and getgenv()._XenoLoaderRunning then
	return
end
if getgenv then
	getgenv()._XenoLoaderRunning = true
end

-- Wklej bezpośredni link RAW do Module_Draw.lua (np. z GitHuba)
local DRAW_MODULE_URL = ""

local Config = loadstring([==[
local Config = {
	Enabled = true,
	ShowBoxes = true,
	ShowLines = true,
	ShowNames = true,
	ShowHeadCircle = true,
	BoxSize = Vector2.new(60, 110),
	HeadRadius = 5,
	LineThickness = 1,
	Distances = { Close = 20, Medium = 50, Far = 100 },
	Colors = {
		VeryClose = Color3.fromRGB(255, 255, 255),
		Close = Color3.fromRGB(255, 100, 100),
		Medium = Color3.fromRGB(255, 255, 0),
		Far = Color3.fromRGB(0, 255, 0),
	},
	Assets = { CircleTexture = "", LineTexture = "" },
}
return Config
]==])()

local DrawModule
if DRAW_MODULE_URL ~= "" and game.HttpGet then
	local ok, sourceOrErr = pcall(function()
		return game:HttpGet(DRAW_MODULE_URL)
	end)
	if ok and sourceOrErr then
		local fn = loadstring(sourceOrErr)
		if fn then
			DrawModule = fn()
		end
	end
end

if not DrawModule then
	DrawModule = loadstring([==[
		local Players = game:GetService("Players")
		local LocalPlayer = Players.LocalPlayer
		local Draw = {}
		Draw.__index = Draw

		local function resolveUiParent()
			local ok, hui = pcall(function() return gethui and gethui() end)
			return (ok and hui) or LocalPlayer:WaitForChild("PlayerGui", 10)
		end

		function Draw.new(config)
			local self = setmetatable({}, Draw)
			self.Config = config or {}
			local parent = resolveUiParent()
			if not parent then return nil end

			local oldGui = parent:FindFirstChild("XenoOverlayGui")
			if oldGui then oldGui:Destroy() end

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
			if self.Canvas then self.Canvas:ClearAllChildren() end
		end

		function Draw:Destroy()
			if self.Gui then self.Gui:Destroy() end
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
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(1, 0)
			corner.Parent = circle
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
			line.Parent = self.Canvas
		end

		return Draw
	]==])()
end

local ModuleMain = loadstring([==[
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local LocalPlayer = Players.LocalPlayer
	local ModuleMain = {}

	local function getColorByDistance(distance, cfg)
		local d, c = cfg.Distances, cfg.Colors
		if distance > d.Far then return c.Far end
		if distance > d.Medium then return c.Medium end
		if distance > d.Close then return c.Close end
		return c.VeryClose
	end

	local function getLocalRootPosition()
		local char = LocalPlayer.Character
		local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
		return (hrp and hrp:IsA("BasePart")) and hrp.Position or nil
	end

	function ModuleMain.Start(config, drawLib)
		local drawer = drawLib.new(config)
		if not drawer then return end

		local conn = RunService.RenderStepped:Connect(function()
			pcall(function()
				drawer:Clear()
				if not config.Enabled then return end

				local camera = workspace.CurrentCamera
				local localPos = getLocalRootPosition()
				if not camera or not localPos then return end

				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= LocalPlayer and player.Character then
						local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
						if rootPart and rootPart:IsA("BasePart") then
							local screenPos, onScreen = camera:WorldToViewportPoint(rootPart.Position)
							if onScreen and screenPos.Z > 0 then
								local distance = (localPos - rootPart.Position).Magnitude
								local color = getColorByDistance(distance, config)
								local pos2D = Vector2.new(screenPos.X, screenPos.Y)

								if config.ShowBoxes then
									drawer:Rectangle(pos2D, config.BoxSize, color)
								end
								if config.ShowLines then
									local bottomCenter = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y)
									drawer:Line(bottomCenter, pos2D, color, config.LineThickness)
								end
								if config.ShowNames then
									local info = string.format("%s | %d studs", player.Name, math.floor(distance))
									drawer:Text(pos2D - Vector2.new(0, (config.BoxSize.Y * 0.5) + 12), info, color, 14)
								end
								if config.ShowHeadCircle then
									local head = player.Character:FindFirstChild("Head")
									if head and head:IsA("BasePart") then
										local headPos, headOnScreen = camera:WorldToViewportPoint(head.Position)
										if headOnScreen and headPos.Z > 0 then
											drawer:Circle(Vector2.new(headPos.X, headPos.Y), config.HeadRadius, color)
										end
									end
								end
							end
						end
					end
				end
			end)
		end)

		return {
			Connection = conn,
			Drawer = drawer,
			Stop = function()
				if conn then conn:Disconnect() end
				drawer:Destroy()
			end,
		}
	end

	return ModuleMain
]==])()

if DrawModule and ModuleMain then
	getgenv()._XenoLoaderController = ModuleMain.Start(Config, DrawModule)
end