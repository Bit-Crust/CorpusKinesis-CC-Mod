-- So the actors aren't afraid of their own jetpacks.

function Update(self)
	if self.Vel.Magnitude < 15 then
		for i = 1, 2 do
			local Smoke = CreateMOSParticle("Small Smoke Ball 1", "Base.rte")
			Smoke.Pos = self.Pos
			Smoke.Vel = Vector(math.random(-5, 5), math.random(-5, 5))
			MovableMan:AddParticle(Smoke)
		end
		self.ToDelete = true
	end
end
