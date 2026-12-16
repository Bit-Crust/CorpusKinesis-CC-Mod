function Create(self)
	local d = CreateACrab("Volumen Hydrargyrum", "CorpusKinesis.rte");
	d.Pos = Vector(self.Pos.X, self.Pos.Y);
	d.Vel = Vector(0, 0);
	d.Team = self.Team;
	MovableMan:AddMO(d);
end
