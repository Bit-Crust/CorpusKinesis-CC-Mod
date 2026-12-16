function Update(self)
	self.gibRotAngle = self.RotAngle
end

function Destroy(self)
	local gib = CreateMOSRotating("Hybrid Grenade Gib", "Untitled.rte")
	if gib then
		gib.Pos = self.Pos
		gib.Vel = self.Vel
		gib.HFlipped = self.HFlipped
		gib.RotAngle = self.gibRotAngle
		gib.AngularVel = gib.AngularVel
		MovableMan:AddParticle(gib)
	end
end
