function Create(self)
	self.origMass = self.Mass;
	self.lastVel = 0;

	self.resetTimer = Timer();
	self.thrown = false;

	self.stuck = false;
	self.target = nil;
	self.sAngle = self.rotAngle;
	self.tsAngle = 0;

	self.sPos = Vector(0, 0);
	self.sPosX = 0;
	self.sPosY = 0;

	self.equip = false;

	self.negNum = 1;
	if self.HFlipped == true then
		self.negNum = -1;
	else
		self.negNum = 1;
	end

	self.spinNum = math.random(11, 13) * 0.1;
end

function Update(self)
	if self.ToDelete == true then
		self.stuck = false;
		self.target = nil;
	end

	if self.HFlipped == true then
		self.negNum = -1;
	else
		self.negNum = 1;
	end

	if self.ID == self.RootID then
		self.equip = false;

		if self:IsActivated() then
			if self.stuck == true and self.target and self.target.ID ~= 255 then
				self.PinStrength = 1000;
				self.AngularVel = 0;
				self.Vel = Vector(0, 0);

				self.Pos = self.target.Pos
					- Vector(self.sPosX, self.sPosY):RadRotate(self.target.RotAngle - self.tsAngle);
				self.rotAngle = self.sAngle + (self.target.RotAngle - self.tsAngle);

				self.resetTimer:Reset();
			else
				self.PinStrength = 0;

				self.stuck = false;
				self.target = nil;

				if self.Vel.Magnitude > 5 then
					self.resetTimer:Reset();

					self.AngularVel = -self.Vel.Magnitude * self.spinNum * self.negNum;

					self.Mass = self.origMass + math.sqrt(self.lastVel);
					local velNum = math.sqrt(self.Vel.Magnitude + 1);

					local moCheck = SceneMan:CastMORay(
						self.Pos,
						Vector(math.floor(self.Radius + velNum) * self.negNum, 0):RadRotate(self.RotAngle),
						self.ID,
						self.Team,
						0,
						true,
						0
					);
					if moCheck ~= 255 then
						local mo = MovableMan:GetMOFromID(MovableMan:GetMOFromID(moCheck).ID);
						if mo and mo.Team ~= self.Team and mo.PresetName ~= self.PresetName then
							self.target = ToMOSRotating(mo);
							self.stuck = true;

							self.sAngle = self.RotAngle;
							self.tsAngle = mo.RotAngle;

							self.sPosX = (mo.Pos.X - self.Pos.X) * 0.7;
							self.sPosY = (mo.Pos.Y - self.Pos.Y) * 0.7;

							self.Pos = mo.Pos - Vector(self.sPosX, self.sPosY);
							local velBonus = math.floor(math.sqrt(self.Vel.Magnitude) * 0.6);

							for i = 1, velBonus do
								local part = CreateMOPixel("Kiritsugu Particle Knife 1", "CorpusKinesis.rte");
								part.Pos = self.Pos - Vector(2, 0):RadRotate(self.RotAngle) * self.negNum;

								part.Vel = (mo.Pos - part.Pos):SetMagnitude(25)
									+ Vector(25 + velBonus, 0):RadRotate(self.RotAngle):SetMagnitude(30) * self.negNum;

								part.Sharpness = part.Sharpness + i;
								part.Team = self.Team;
								part.IgnoresTeamHits = true;

								MovableMan:AddParticle(part);
							end

							local actor = MovableMan:GetMOFromID(mo.RootID);
							if IsActor(actor) then
								local damage = 100 / (math.abs(actor.Mass) / 2 + 1);
								ToActor(actor).Health = ToActor(actor).Health - damage;
								actor.Vel = actor.Vel + self.Vel / (math.abs(actor.Mass) / 10 + 1);
							end

							mo.Vel = mo.Vel + self.Vel / (math.abs(actor.Mass) / 10 + 1);

							self.Mass = self.origMass;
						end
					end
				else
					if self.resetTimer:IsPastSimMS(1000) then
						self:Deactivate();
						self.target = nil;
						self.Team = -2;
					end
				end
			end
		else
			self.resetTimer:Reset();
		end
	else
		if self.equip == false then
			local sfx = CreateAEmitter("Kiritsugu Knife Draw", "CorpusKinesis.rte");
			sfx.Pos = self.Pos;
			MovableMan:AddParticle(sfx);

			self.equip = true;
		end

		self.stuck = false;
		self.target = nil;

		self.RotAngle = self.RotAngle + 1 * self.negNum;

		self.thrown = false;
		self.Mass = self.origMass;
	end

	self.lastVel = self.Vel.Magnitude;
end

function Destroy(self)
	self.stuck = false;
	self.target = nil;
end
