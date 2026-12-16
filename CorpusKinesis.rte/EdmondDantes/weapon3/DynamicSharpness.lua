function Create(self)
	self.inaccuracy = 0 -- raise to reduce lag but decrease detection quality
	self.InitialSharpness = self.Sharpness --store original sharpness value
	self.TerrainModifier = 0.01 -- multiply the original sharpness by this for terrain penetration
	self.ObjectModifier = 1 --multiply the original sharpness by this for object penetration
end

function Update(self)
	local terrcheck = Vector(0, 0)
	if SceneMan:CastMORay(self.Pos, (self.Vel / 3), 0, 0, 0, true, self.inaccuracy) == 255 then
		self.Sharpness = self.InitialSharpness * self.TerrainModifier
	else
		self.Sharpness = self.InitialSharpness * self.ObjectModifier
	end
end
