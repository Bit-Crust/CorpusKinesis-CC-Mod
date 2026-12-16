function Create(self)
	self.shootAngle = 4;

	self.aiAim = 0;

	self.partVel = 35;

	self.boostRecharge = 1000;

	self.boostImpulse = 50750;

	self.activated = false;

	self.boostTimer = nil;
	self.shootTimer = nil;
end

function Update(self)
	if not self.boostTimer or not self.shootTimer then
		self.boostTimer = Timer();
		self.shootTimer = Timer();
		self.boostTimer.ElapsedSimTimeMS = self.boostRecharge;
	end

	if self.boostTimer ~= nil and self.shootTimer ~= nil and self:IsActivated() and self.Magazine ~= nil then
		if self.shootTimer:IsPastSimMS(10) then
			local ang = 0;
			local flip = 1;
			local particle = "Diarmuid Energy Particle Clockwise";
			if self.HFlipped then
				particle = "Diarmuid Energy Particle CounterClockwise";
				ang = math.pi;
				flip = -1;
			end

			for i = 1, 4 do
				local effect = CreateMOPixel(particle, "CorpusKinesis.rte");
				if effect then
					local y = 2 + RangeRand(-1, 1);
					local off = Vector(18 * flip, y);

					local x = self.partVel;

					local v = Vector(x, 0);
					if self.HFlipped then
						v = Vector(-x, 0);
					end

					effect.Vel = self.Vel + v:RadRotate(self.RotAngle);

					effect.Team = self.Team;
					effect.IgnoresTeamHits = true;
					effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle);
					MovableMan:AddParticle(effect);
				end
			end

			for i = 1, 4 do
				local effect = CreateMOPixel("Diarmuid Energy Particle LightP", "CorpusKinesis.rte");
				if effect then
					local y = -2 + RangeRand(-0.5, 0.5);
					local off = Vector(20 * flip, y);

					local x = self.partVel;

					local v = Vector(x, 0);
					if self.HFlipped then
						v = Vector(-x, 0);
					end

					effect.Vel = self.Vel + v:RadRotate(self.RotAngle);

					effect.Team = self.Team;
					effect.IgnoresTeamHits = true;
					effect.Pos = Vector(self.Pos.X, self.Pos.Y) + off:RadRotate(self.RotAngle);
					MovableMan:AddParticle(effect);
				end
			end

			self.shootTimer:Reset();
		end

		if self.boostTimer:IsPastSimMS(self.boostRecharge) and not self.activated then
			local flip = 1;
			if self.HFlipped then
				flip = -1;
			end

			local actor = ToAHuman(MovableMan:GetMOFromID(self.RootID));

			local force = Vector(1750 * flip, 0):RadRotate(self.RotAngle);
			actor:AddImpulseForce(force, Vector(0, 0));

			if
				-1
				< SceneMan:CastObstacleRay(
					self.Pos,
					Vector(0, actor.Height / 4),
					Vector(),
					Vector(),
					actor.ID,
					actor.IgnoresWhichTeam,
					128,
					3
				)
			then
				actor:AddImpulseForce(Vector(500, 0):RadRotate(math.pi / 2), Vector(0, 0));
				actor.Status = 1;
			end

			local effect = CreateAEmitter("Diarmuid Boost Effect", "CorpusKinesis.rte");
			if effect then
				local turn = 0;
				if self.HFlipped then
					turn = math.pi;
				end

				effect.RotAngle = self.RotAngle + turn;
				effect.Vel = Vector(0, 0);
				effect.Pos = ToMovableObject(MovableMan:GetMOFromID(self.RootID)).Pos;
				effect:AddImpulseForce(
					Vector(-1 * (self.boostImpulse * flip), 0):RadRotate(self.RotAngle),
					Vector(0, 0)
				);
				MovableMan:AddParticle(effect);
			end

			self.boostTimer:Reset();
		end
		self.activated = true;
	else
		self.activated = false;
	end
end
