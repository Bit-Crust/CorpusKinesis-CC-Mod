function Create(self)
	for actor in MovableMan.Actors do
		if math.abs(actor.Pos.X - self.Pos.X) < 30 and math.abs(actor.Pos.Y - self.Pos.Y) < 30 then
			self.owner = actor;
		end
	end
	if self.owner ~= nil and self.owner.pbc == nil then
		self.owner.pbc = self;
		self.checkTimer = Timer();
		self.drainTimer = Timer();
		self.timer = Timer();
		self.Scale = 0.1;
		self.Vel = Vector(0, 0);
		for i = 1, MovableMan:GetMOIDCount() - 1, 1 do
			local gun = MovableMan:GetMOFromID(i);
			if gun.PresetName == "Dantes Black Flame" then
				if
					math.abs(gun.Pos.X - self.Pos.X) < 50
					and math.abs(gun.Pos.Y - self.Pos.Y) < 50
					and gun.PresetName == "Dantes Black Flame"
				then
					self.gun = gun;
				end
			end
		end
	else
		self:GibThis();
	end
end

function Destroy(self) end

function Update(self)
	if not self.owner:HasObject("Dantes Black Flame") then
		self.owner.pbc = nil;
		self:GibThis();
	end

	if self.owner:GetController():IsState(Controller.WEAPON_FIRE) then
		if self.gun == nil then
			self:GibThis();
		end
		if self.timer:IsPastSimMS(100) then
			if self.Scale < 1.0 then
				self.Scale = self.Scale + 0.05;
				self.timer:Reset();
			else
				self.Scale = 1.0;
			end
		end

		if self.checkTimer:IsPastSimMS(15) then
			local theta = ToActor(self.owner):GetAimAngle(true);
			self.Pos = self.gun.Pos + Vector(math.cos(theta) * 35, math.sin(theta) * -35);

			if self.owner ~= nil then
				for actor in MovableMan.Actors do
					if actor.ID ~= self.owner.ID then
						if (actor.Pos - self.Pos).Magnitude < (10 + (self.Scale * 7.5)) and self.Scale > 0.5 then
							if actor.Health > 1 and self.drainTimer:IsPastSimMS(20) then
								actor.Health = actor.Health - 2;
								self.drainTimer:Reset();
								if actor.Health <= 1 then
									actor:GibThis();
								end
							end
						end
					end
				end
			end

			local power = (50 * (2 + self.Scale));
			for particle in MovableMan.Particles do
				if particle.PresetName ~= nil and (particle.PinStrength <= 0) and (particle.HitsMOs == true) then
					if
						math.abs(particle.Pos.X - self.Pos.X) < power
						and math.abs(particle.Pos.Y - self.Pos.Y) < power
					then
						local distVec = self.Pos - particle.Pos;
						particle.Vel = particle.Vel + distVec:SetMagnitude(distVec.Magnitude / 40);
						particle:SetWhichMOToNotHit(self.owner, -1);
					end
				end
			end
			self.checkTimer:Reset();
		end
	else
		self.owner.pbc = nil;
		local power = (50 * (2 + self.Scale));
		for particle in MovableMan.Particles do
			local distVec = self.Pos - particle.Pos;
			if distVec.Magnitude < power and (particle.PinStrength <= 0) and (particle.HitsMOs == true) then
				local theta = ToActor(self.owner):GetAimAngle(true);
				particle.Vel = Vector(math.cos(theta), -1 * math.sin(theta)):SetMagnitude(450);
				particle:SetWhichMOToNotHit(self.owner, -1);
				particle.HitsMOs = true;
			end
		end
		self:GibThis();
	end
end
