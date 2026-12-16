function Create(self)
	self.timer = Timer()
end

function Update(self)
	self.Vel = self.Vel / 0.555
	if self.timer:IsPastSimMS(14000) then
		self:GibThis()
	end
	for particle in MovableMan.Particles do
		local dist = SceneMan:ShortestDistance(self.Pos, particle.Pos, true)
		if dist.Magnitude < 120 then
			if SceneMan:CastNotMaterialRay(self.Pos, dist, 0, 3, false) < 0 then
				self.shot = particle
				self.shot.Vel = self.shot.Vel / 1.8
			end
		end
	end
end
