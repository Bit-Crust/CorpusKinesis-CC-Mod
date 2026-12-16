function Create(self)
	local D = CreateAHuman("normalsoilder")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 100, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X - 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X - 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local D = CreateAHuman("normalsoilder")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 100, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X - 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X - 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local D = CreateAHuman("normalsoilder")
	D.Pos = Vector(self.Pos.X, self.Pos.Y)
	D.Vel = Vector(0, 0)
	D.Team = self.Team
	MovableMan:AddMO(D)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 100, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X + 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X - 50, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team
	MovableMan:AddMO(C)
	local C = CreateAHuman("normalsoilder")
	C.Pos = Vector(self.Pos.X - 150, self.Pos.Y)
	C.Vel = Vector(0, 0)
	C.Team = self.Team

	local F = CreateAHuman("elite1")
	F.Pos = Vector(self.Pos.X - 100, self.Pos.Y)
	F.Vel = Vector(0, 0)
	F.Team = self.Team
	MovableMan:AddMO(F)
	local F = CreateAHuman("elite2")
	F.Pos = Vector(self.Pos.X - 100, self.Pos.Y)
	F.Vel = Vector(0, 0)
	F.Team = self.Team
	MovableMan:AddMO(F)
end
