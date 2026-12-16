function Update(self)
	if self:IsActivated() and self.ID == self.RootID then
		local explosive = CreateMOSRotating("Rotating Warp Bomb")
		explosive.Pos = self.Pos
		explosive.Vel = self.Vel
		explosive.Sharpness = self.Team
		explosive.RotAngle = self.RotAngle
		MovableMan:AddParticle(explosive)
		self.ToDelete = true
	end
end
