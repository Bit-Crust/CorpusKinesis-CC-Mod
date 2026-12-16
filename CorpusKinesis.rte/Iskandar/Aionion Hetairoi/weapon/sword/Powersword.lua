function Create(self)
	self.num = 0;

	self.draw = true;
	self.windup = false;
	self.swing = false;
	self.cooldown = false;
	self.connect = false;
	self.bounced = false;
	self.lastAngle = 0;
	self.crits = 0;
	self.critsMax = 2;

	self.speed = 0.5;
	self.equipSound = CreateSoundContainer("Hetairoi Sword Equip", "CorpusKinesis.rte");
	self.swingSound = CreateSoundContainer("Hetairoi Sword Swing", "CorpusKinesis.rte");
	self.bounceSound = CreateSoundContainer("Hetairoi Sword Bounce", "CorpusKinesis.rte");
	self.swingTimer = Timer();
end

function OnAttach(self)
	self.equipSound:Play(self.Pos);
end

function OnDetach(self)
	self.equipSound:Play(self.Pos);
end

function Update(self)
	local parent = self:GetRootParent();
	if parent and IsAHuman(parent) then
		parent = ToAHuman(parent);
		local speed = self.speed;
		local pAngle = parent:GetAimAngle(false);
		local arc = self.lastAngle - pAngle;

		if self.Magazine then
			self.Magazine.Scale = 1;
			self.Scale = 0;
		end

		local rotAngle = -(-0.2 * (2 * math.pi) - math.sin(self.num) * 1.9 - arc);

		if self.cooldown == true then
			self.swing = false;
			local recoverTime = math.max(0, 275 - 15 * parent.Sharpness);
			if self.num > 2 * math.pi or self.swingTimer:IsPastSimMS(recoverTime) then
				self.cooldown = false;
				self.num = 0;
			else
				if not self.swingTimer:IsPastSimMS(55) then
					if self.bounced == false then
						self.num = self.num + 0.2 * math.sin(0.25 * self.swingTimer.ElapsedSimTimeMS);
					else
						self.num = self.num - 0.1 * (55 - self.swingTimer.ElapsedSimTimeMS);
					end
				end
			end
		elseif self.swing == true then
			self.windup = false;
			if self.connect == true or self.num > math.pi * 1.5 then
				self.cooldown = true;
				self.swingTimer:Reset();
			else
				self.num = self.num + speed;
				local velBonus = (parent.PrevVel.X * 0.2 - parent.AngularVel * 2) * parent.FlipFactor
					+ math.abs(parent.PrevVel.Y * 0.1);
				local traceVec = parent.Vel + Vector((35 + velBonus) * self.FlipFactor, 0):RadRotate(rotAngle - 0.3);
				local moid = SceneMan:CastMORay(self.MuzzlePos, traceVec, self.ID, self.Team, 0, false, 3);

				local part = CreateMOPixel("Hetairoi Particle Sword 1", "CorpusKinesis.rte");
				part.Pos = self.MuzzlePos;

				part.Vel = parent.Vel + Vector((85 + velBonus) * self.FlipFactor, 0):RadRotate(rotAngle - 0.3);

				part.Mass = 0.07 * RangeRand(0.75, 1.25);
				part.Sharpness = 120 * RangeRand(0.75, 1.25);

				part.Team = self.Team;
				part.IgnoresTeamHits = true;

				MovableMan:AddParticle(part);

				if moid ~= 255 and moid ~= 0 then
					for i = 0, 2 do
						local part = CreateMOPixel("Hetairoi Particle Sword 1", "CorpusKinesis.rte");
						part.Pos = SceneMan:GetLastRayHitPos();
						part.Vel = parent.Vel + Vector((85 + velBonus) * self.FlipFactor, 0):RadRotate(rotAngle - 0.3);
						part.Mass = 0.07 * RangeRand(0.75, 1.25);
						part.Sharpness = 120 * RangeRand(0.75, 1.25);
						part.Team = self.Team;
						part.IgnoresTeamHits = true;

						MovableMan:AddParticle(part);
					end
					local hitMO = MovableMan:GetMOFromID(moid);
					local root = MovableMan:GetMOFromID(hitMO.RootID);

					if hitMO and (MovableMan:IsActor(root)) then
						self.zapman = ToActor(root);
						self.zapman:SetAimAngle(math.random(math.pi / -2, math.pi / 2));
						self.zapman:FlashWhite(25);

						self.zapman:GetController():SetState(Controller.WEAPON_FIRE, false);

						local soundFx = CreateAEmitter("Hetairoi Lightning Impact", "CorpusKinesis.rte");
						soundFx.Pos = SceneMan:GetLastRayHitPos();
						MovableMan:AddParticle(soundFx);
					end

					local startVec = SceneMan:GetLastRayHitPos();
					local traceVec = Vector(7 * self.FlipFactor, 0):RadRotate(rotAngle - 0.3);
					local uStren = 75 + parent.Sharpness * 5;
					local hitVec = Vector();
					local sRay = SceneMan:CastStrengthRay(startVec, traceVec, uStren, hitVec, 2, 0, true);
					if sRay == true then
						local sRay2 = SceneMan:CastStrengthRay(startVec, traceVec, uStren + 25, hitVec, 2, 0, true);
						if sRay2 == true then
							self.num = self.num - speed * 2;
							self.bounceSound:Play(self.Pos);
							self.bounced = true;
						else
							self.num = self.num - speed * 0.065;
						end
						self.connect = true;
						self.swingTimer:Reset();
					end
				end
			end
		elseif self.windup == true then
			if self.num > math.pi * 0.5 then
				if parent:IsPlayerControlled() == false then
					self:Deactivate();
				end

				if self:IsActivated() then
					self.num = 0.5 * math.pi;
				else
					self.swingSound:Play(self.Pos);
					self.swing = true;
					self.connect = false;
					self.bounced = false;
					self.crits = 0;
				end
			else
				self.num = self.num + speed * 0.3;
			end
		elseif self:IsActivated() then
			self.windup = true;
		end

		local offset = Vector(0, 0);
		if self.windup ~= true and self.swing ~= true then
			offset = Vector(2, 3):RadRotate(-0.25 + math.sin(self.num) * 1.4);
			rotAngle = rotAngle - 0.9;
			self.Supportable = false;
		else
			offset = Vector(15, 1):RadRotate(-0.25 + math.sin(self.num) * 1.2);
			self.Supportable = true;
		end

		self.StanceOffset = offset;
		self.SharpStanceOffset = offset;
		self.InheritedRotAngleOffset = rotAngle;

		self.lastAngle = pAngle;
	else
		self.num = 0;

		self.draw = true;
		self.windup = false;
		self.swing = false;

		self.Scale = 1;
		if self.Magazine then
			self.Magazine.Scale = 0;
		end
	end
end
