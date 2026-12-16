function Create(self)
	self.inaccuracy = 0;
	self.initialSharpness = self.Sharpness;
	self.terrainModifier = 0.01;
	self.objectModifier = 1;
end

function Update(self)
	local terrCheck = Vector(0, 0);
	if SceneMan:CastMORay(self.Pos, (self.Vel / 3), 0, 0, 0, true, self.inaccuracy) == 255 then
		self.Sharpness = self.initialSharpness * self.terrainModifier;
	else
		self.Sharpness = self.initialSharpness * self.objectModifier;
	end
end
