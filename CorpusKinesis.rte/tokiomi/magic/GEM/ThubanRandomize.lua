function Create(self)
	local nade = CreateAEmitter("Tokiomi Grenade " .. math.random(1, 4), "CorpusKinesis.rte");
	nade.Pos = self.Pos;
	nade.Vel = self.Vel;
	nade.AngularVel = math.random(-5000, 5000) / 4213;
	nade.Team = self.Team;
	nade.IgnoresTeamHits = true;
	nade.RotAngle = math.random() * (math.pi * 2);
	MovableMan:AddMO(nade);
	self.ToDelete = true;
end
