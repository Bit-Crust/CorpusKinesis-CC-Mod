function Create(self)
	local D = CreateAHuman("Sola-Ui Nuada-Re Sophia-Ri", "CorpusKinesis.rte")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
end
