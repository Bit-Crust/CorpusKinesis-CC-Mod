function Create(self)
	self.gotId = self.Sharpness;
	self.bind = false;
	if IsActor(MovableMan:GetMOFromID(self.gotId)) then
		self.owner = ToActor(MovableMan:GetMOFromID(self.gotId));
		if IsActor(self.owner) then
			if ToActor(self.owner):NumberValueExists("Rebirth") ~= true then
				ToActor(self.owner):SetNumberValue("Rebirth", self.ID);
				self.bind = true;
			else
				self.ToDelete = true;
			end
		else
			self.ToDelete = true;
		end
	else
		self.ToDelete = true;
	end
	self.Sharpness = 0;
	self.chargeTimer = Timer();
	self.stage = 0;
	self.loc = Vector(0, 0);
end

function Update(self)
	if self.stage == 0 then
		if IsActor(self.owner) then
			self.targetX = self.owner.Pos.X;
			self.targetY = self.owner.Pos.Y;
		else
			self.loc.X = self.targetX;
			self.loc.Y = self.targetY;

			self.x1 = self.Pos.X + (self.loc.X - self.Pos.X + math.random(-1000, 1000)) * math.random();
			self.y1 = self.Pos.Y + (self.loc.Y - self.Pos.Y + math.random(-1000, 1000)) * math.random();
			self.x2 = self.Pos.X + (self.loc.X - self.Pos.X + math.random(-1000, 1000)) * math.random();
			self.y2 = self.Pos.Y + (self.loc.Y - self.Pos.Y + math.random(-1000, 1000)) * math.random();

			self.ax1 = self.Pos.X + (self.loc.X - self.Pos.X) + math.random(-400, 400) * math.random();
			self.ay1 = self.Pos.Y + (self.loc.Y - self.Pos.Y + math.random(-400, 400)) * math.random();
			self.ax2 = self.Pos.X + (self.loc.X - self.Pos.X + math.random(-400, 400)) * math.random();
			self.ay2 = self.Pos.Y + (self.loc.Y - self.Pos.Y + math.random(-400, 400)) * math.random();

			self.cx = 3 * (self.x1 - self.loc.X);
			self.bx = 3 * (self.x2 - self.x1) - self.cx;
			self.ax = self.Pos.X - self.loc.X - self.cx - self.bx;
			self.cy = 3 * (self.y1 - self.loc.Y);
			self.by = 3 * (self.y2 - self.y1) - self.cy;
			self.ay = self.Pos.Y - self.loc.Y - self.cy - self.by;

			self.acx = 3 * (self.ax1 - self.loc.X);
			self.abx = 3 * (self.ax2 - self.ax1) - self.acx;
			self.aax = self.Pos.X - self.loc.X - self.acx - self.abx;
			self.acy = 3 * (self.ay1 - self.loc.Y);
			self.aby = 3 * (self.ay2 - self.ay1) - self.acy;
			self.aay = self.Pos.Y - self.loc.Y - self.acy - self.aby;

			self.chargeTimer:Reset();
			self.stage = 1;
		end
	elseif self.stage == 1 then
		local frac = self.chargeTimer.ElapsedSimTimeMS * 0.00025;
		if frac <= 1 and frac >= 0 then
			local point = CreateMOSParticle("Tokiomi Magic Soul Particle", "CorpusKinesis.rte");
			point.Pos.X = ((self.ax * frac + self.bx) * frac + self.cx) * frac + self.loc.X;
			point.Pos.Y = ((self.ay * frac + self.by) * frac + self.cy) * frac + self.loc.Y;
			point.Vel = Vector(0, 0);
			MovableMan:AddParticle(point);
			local point = CreateMOSParticle("Tokiomi Magic Spirit Particle", "CorpusKinesis.rte");
			point.Pos.X = ((self.aax * frac + self.abx) * frac + self.acx) * frac + self.loc.X;
			point.Pos.Y = ((self.aay * frac + self.aby) * frac + self.acy) * frac + self.loc.Y;
			point.Vel = Vector(0, 0);
			MovableMan:AddParticle(point);
		end
		if self.chargeTimer:IsPastSimMS(5000) then
			local playedSound = CreateAEmitter("Ankh Sound Emitter");
			playedSound.Pos = self.Pos;
			MovableMan:AddParticle(playedSound);
			ActivityMan:GetActivity():ReportDeath(self.Team, -1);
			self:GibThis();
		end
	end
	if self.Health < 100 or self.WoundCount > 1 then
		local playedSound = CreateAEmitter("Scream Sound Emitter");
		playedSound.Pos = self.Pos;
		MovableMan:AddParticle(playedSound);
		self.ToDelete = true;
	end
end

function Destroy(self)
	ActivityMan:GetActivity():ReportDeath(self.Team, -1);
	if IsActor(self.owner) and self.bind == true then
		if ToActor(self.owner):NumberValueExists("Rebirth") == true then
			ToActor(self.owner):RemoveNumberValue("Rebirth");
		end
	end
end
