local Config = {
	Enabled = true,
	ShowBoxes = true,
	ShowLines = true,
	ShowNames = true,
	ShowHeadCircle = true,
	BoxSize = Vector2.new(60, 110),
	HeadRadius = 5,
	LineThickness = 1,
	Distances = {
		Close = 20,
		Medium = 50,
		Far = 100,
	},
	Colors = {
		VeryClose = Color3.fromRGB(255, 255, 255),
		Close = Color3.fromRGB(255, 100, 100),
		Medium = Color3.fromRGB(255, 255, 0),
		Far = Color3.fromRGB(0, 255, 0),
	},
	Assets = {
		CircleTexture = "", -- np. "rbxassetid://123456789"
		LineTexture = "",   -- np. "rbxassetid://987654321"
	},
}

return Config