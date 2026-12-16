function Create(self)
	self.lifeTimer = Timer();
end

function Update(self)
	if self.lifeTimer:IsPastSimMS(5000) then
		local velFactor = GetPPM() * TimerMan.DeltaTimeSecs;
		local checkVect = self.Vel * velFactor;

		local i = 0;

		while i < 42 do
			local e = CreateMOPixel("Grenade Fragment Gray", "Base.rte");
			e.Vel = Vector(math.random(5, 90), 0):RadRotate(math.random() * (math.pi * 2));
			e.Pos = self.Pos;
			e.Team = self.Team;
			e.IgnoresTeamHits = true;
			MovableMan:AddMO(e);
			i = i + 1;
		end

		local j = 0;

		while j < 38 do
			local k = CreateMOPixel("Grenade Fragment Yellow", "Base.rte");
			k.Vel = Vector(math.random(5, 100), 0):RadRotate(math.random() * (math.pi * 2));
			k.Pos = self.Pos;
			k.Team = self.Team;
			k.IgnoresTeamHits = true;
			MovableMan:AddMO(k);
			j = j + 1;
		end

		local n = 0;

		while n < 11 do
			local m = CreateMOPixel("Tokiomi Glow Particle 1", "CorpusKinesis.rte");
			m.Vel = Vector(math.random(15, 48), 0):RadRotate(math.random() * (math.pi * 2));
			m.Pos = self.Pos;
			m.Team = self.Team;
			m.IgnoresTeamHits = true;
			MovableMan:AddMO(m);
			n = n + 1;
		end

		local p = 0;

		while p < 17 do
			local q = CreateMOPixel("Glow Particle Yellow Small", "Base.rte");
			q.Vel = Vector(math.random(5, 45), 0):RadRotate(math.random() * (math.pi * 2));
			q.Pos = self.Pos;
			q.Team = self.Team;
			q.IgnoresTeamHits = true;
			MovableMan:AddMO(q);
			p = p + 1;
		end

		local q = 0;

		while q < 14 do
			local r = CreateMOPixel("Tokiomi Glow Particle 1", "CorpusKinesis.rte");
			r.Vel = Vector(math.random(15, 48), 0):RadRotate(math.random() * (math.pi * 2));
			r.Pos = self.Pos;
			r.Team = self.Team;
			r.IgnoresTeamHits = true;
			MovableMan:AddMO(r);
			q = q + 1;
		end

		local s = 0;

		while s < 50 do
			local t = CreateMOPixel("Air Blast", "Base.rte");
			t.Vel = Vector(math.random(75, 120), 0):RadRotate(math.random() * (math.pi * 2));
			t.Pos = self.Pos;
			t.Lifetime = 30;
			t.Team = self.Team;
			t.IgnoresTeamHits = true;
			MovableMan:AddMO(t);
			s = s + 1;
		end

		self:GibThis();
	end
end
