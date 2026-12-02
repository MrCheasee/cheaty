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
	if not config or not drawLib then return end

	local drawer = drawLib.new(config)
	if not drawer then return end

	local connection = RunService.RenderStepped:Connect(function()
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
		Connection = connection,
		Drawer = drawer,
		Stop = function()
			if connection then connection:Disconnect() end
			drawer:Destroy()
		end,
	}
end

return ModuleMain