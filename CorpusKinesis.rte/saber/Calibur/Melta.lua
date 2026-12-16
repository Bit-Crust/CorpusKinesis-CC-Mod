function Create(self)
	self.fireTimer = Timer();
	self.negatore = 1;
	self.fired = false;

	self.damageParNum = 5;
	self.digParNum = 10;

	self.fireDelay = 25;

	self.beamLength = 500;
	self.beamSpacing = 5;

	self.beamAmount = math.ceil(self.beamLength / self.beamSpacing);

	self.beamEffectSpacing = 5;
end

function Update(self)
	if self.HFlipped == false then
		self.negatore = 1;
	else
		self.negatore = -1;
	end

	if self:IsActivated() then
		if self.Magazine ~= nil and self.Magazine.RoundCount > 0 then
			if MovableMan:IsParticle(self.beamSound) then
				self.beamSound.ToDelete = false;
				self.beamSound.ToSettle = false;
				self.beamSound.PinStrength = 1000;
				self.beamSound.Pos = self.MuzzlePos;
				self.beamSound:EnableEmission(true);
			else
				self.beamSound = CreateAEmitter("Altria Melta Gun Sound Beam", "CorpusKinesis.rte");
				self.beamSound.Pos = self.MuzzlePos;
				MovableMan:AddParticle(self.beamSound);
			end

			if self.fired == false then
				local soundFx = CreateAEmitter("Altria Melta Gun Sound Burst", "CorpusKinesis.rte");
				soundFx.Pos = self.MuzzlePos;
				MovableMan:AddParticle(soundFx);
			end

			if self.fireTimer:IsPastSimMS(self.fireDelay) then
				self.fireTimer:Reset();

				local effectPar = CreateMOPixel(
					"Altria Melta Gun Effect Particle " .. math.ceil(math.random() * 4), "CorpusKinesis.rte"
				);
				effectPar.Pos = self.MuzzlePos;
				MovableMan:AddParticle(effectPar);

				local rayHit = false;
				local laserPointVectorA = self.MuzzlePos;
				local laserPointVectorB = self.MuzzlePos;
				local rayLengthA = 0;
				local rayLengthB = 0;

				for i = 1, self.beamAmount do
					rayLengthB = rayLengthA;
					rayLengthA = (i / self.beamAmount) * self.beamLength;
					local checkPos = self.MuzzlePos + Vector(rayLengthA * self.negatore, 0):RadRotate(self.RotAngle);
					laserPointVectorB = laserPointVectorA;
					laserPointVectorA = checkPos;
					if SceneMan:GetTerrMatter(checkPos.X, checkPos.Y) ~= 0 then
						rayHit = true;
						break;
					else
						local checkMOPix = SceneMan:GetMOIDPixel(checkPos.X, checkPos.Y);
						if checkMOPix ~= 255 and checkMOPix ~= self.RootID then
							rayHit = true;
							break;
						end
					end
				end

				local beamEffectAmount = math.ceil(rayLengthB / self.beamEffectSpacing);

				for i = 1, beamEffectAmount do
					local effectPar = CreateMOPixel(
						"Particle Space Marine Melta Gun Beam Effect "
							.. math.ceil((((i / beamEffectAmount) * rayLengthB) / self.beamLength) * 10)
					);
					effectPar.Pos = self.MuzzlePos
						+ Vector((i / beamEffectAmount) * rayLengthB * self.negatore, 0):RadRotate(self.RotAngle);
					MovableMan:AddParticle(effectPar);
				end

				if rayHit == true then
					for i = 1, self.damageParNum do
						local damagePar = CreateMOPixel("Altria Particle Melta Gun Damage", "CorpusKinesis.rte");
						damagePar.Pos = laserPointVectorB;
						damagePar.Vel = Vector(15, 0):RadRotate(math.random() * (math.pi * 2));
						damagePar:SetWhichMOToNotHit(MovableMan:GetMOFromID(self.RootID), -1);
						MovableMan:AddParticle(damagePar);
					end
					for i = 1, self.digParNum do
						local digPar = CreateMOPixel("Altria Melta Terrain Destroyer", "CorpusKinesis.rte");
						digPar.Pos = laserPointVectorB;
						digPar.Vel = Vector(10, 0):RadRotate(math.random() * (math.pi * 2));
						digPar:SetWhichMOToNotHit(MovableMan:GetMOFromID(self.RootID), -1);
						MovableMan:AddParticle(digPar);
					end
					local effectPar = CreateMOPixel("Altria Particle Melta Gun Splash Effect", "CorpusKinesis.rte");
					effectPar.Pos = laserPointVectorB;
					MovableMan:AddParticle(effectPar);
				end
			end
		else
			if MovableMan:IsParticle(self.beamSound) then
				self.beamSound:EnableEmission(true);
				self.beamSound.ToDelete = true;
				self.beamSound = nil;
			end
		end
		self.fired = true;
	else
		self.fired = false;
		if MovableMan:IsParticle(self.beamSound) then
			self.beamSound:EnableEmission(true);
			self.beamSound.ToDelete = true;
			self.beamSound = nil;
		end
	end
end

function Destroy(self)
	if MovableMan:IsParticle(self.beamSound) then
		self.beamSound.ToDelete = true;
	end
end
