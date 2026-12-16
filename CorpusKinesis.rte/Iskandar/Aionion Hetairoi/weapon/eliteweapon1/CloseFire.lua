function Create(self)
	self.closefire = CreateAEmitter("Close Fire", "RTE.Ancients")
	self.closefire.Pos = self.Pos
	self.closefire.Team = self.Team
	self.closefire.Vel = self.Vel
	MovableMan:AddParticle(self.closefire)
end
