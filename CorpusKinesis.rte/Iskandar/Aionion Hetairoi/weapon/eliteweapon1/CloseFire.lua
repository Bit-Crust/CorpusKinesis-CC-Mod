function Create(self)
	self.closeFire = CreateAEmitter("Close Fire", "RTE.Ancients");
	self.closeFire.Pos = self.Pos;
	self.closeFire.Team = self.Team;
	self.closeFire.Vel = self.Vel;
	MovableMan:AddParticle(self.closeFire);
end
