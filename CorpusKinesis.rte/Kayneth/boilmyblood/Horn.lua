function Create(self)
	local D = CreateACrab("Volumen Hydrargyrum", "CorpusKinesis.rte")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
end
