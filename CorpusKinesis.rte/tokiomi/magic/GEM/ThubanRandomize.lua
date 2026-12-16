function Create(self)
	local nade = CreateAEmitter("CorpusKinesis.rte/Thuban Grenade " .. math.random(1, 4))
	nade.Pos = self.Pos
	nade.Vel = self.Vel
	nade.AngularVel = math.random(-5000, 5000) / 4213
	nade.Team = self.Team
	nade.IgnoresTeamHits = true
	nade.RotAngle = math.random() * (math.pi * 2)
	MovableMan:AddMO(nade)
	self.ToDelete = true
end
