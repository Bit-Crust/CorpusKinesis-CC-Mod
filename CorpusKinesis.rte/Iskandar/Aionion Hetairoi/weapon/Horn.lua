function Create(self)
	local D = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 100, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X - 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X - 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local D = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 100, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X - 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X - 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local D = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 100, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X + 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X - 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("Hetairoi Soldier", "CorpusKinesis.rte")
	C.Pos = Vector(self.Pos.X - 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team

	local F = CreateAHuman("Hetairoi Champion", "CorpusKinesis.rte")
	F.Pos = Vector(self.Pos.X - 100, self.Pos.Y)
	F.Vel = Vector(0, 0)
	F.Team = self.Team
	MovableMan:AddMO(F)
	local F = CreateAHuman("Hetairoi Lancer", "CorpusKinesis.rte")
	F.Pos = Vector(self.Pos.X - 100, self.Pos.Y)
	F.Vel = Vector(0, 0)
	F.Team = self.Team
	MovableMan:AddMO(F)
end
