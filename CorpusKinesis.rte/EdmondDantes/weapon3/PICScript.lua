function Create(self)
	self.chargeTimer = Timer();
	self.chargeTime = 1500;

	self.beamLength = 2000;
	self.detectionSkip = 5;
	self.chargePlayed = 0;

	self.effectSkip = 5;

	self.chargeParticlesMin = 1;
	self.chargeParticlesMax = 5;
	self.chargeParticleDist = 25;
	self.chargeParticleVel = -3;
end

function Update(self)
	if self:IsActivated() and self.Magazine ~= nil and self.Magazine.RoundCount > 0 then
		if self.chargePlayed == 0 then
			local cSoundFx = CreateAEmitter("Dantes Ion Charge Sound", "CorpusKinesis.rte");
			cSoundFx.Pos = self.MuzzlePos;
			MovableMan:AddParticle(cSoundFx);
			self.chargePlayed = 1;
		end

		if self.chargeTimer:IsPastSimMS(self.chargeTime) then
			self.chargeTimer:Reset();
			self.Magazine.RoundCount = self.Magazine.RoundCount - 1;
			local negativeNum = 1;
			if self.HFlipped then
				negativeNum = -1;
			end

			local hitPos = Vector(self.MuzzlePos.X, self.MuzzlePos.Y)
				+ Vector(self.beamLength * negativeNum, 0):RadRotate(self.RotAngle);
			local obRay = SceneMan:CastObstacleRay(
				self.MuzzlePos,
				Vector(self.beamLength * negativeNum, 0):RadRotate(self.RotAngle),
				Vector(0, 0),
				hitPos,
				255,
				self.Team,
				0,
				self.detectionSkip
			);

			local explosion = CreateAEmitter("Dantes Ion Hit Emitter", "CorpusKinesis.rte");
			explosion.Pos = hitPos;
			MovableMan:AddParticle(explosion);

			local soundFx = CreateAEmitter("Dantes Ion Fire Sound", "CorpusKinesis.rte");
			soundFx.Pos = self.MuzzlePos;
			MovableMan:AddParticle(soundFx);

			if SceneMan.SceneWrapsX then
				local effectAmount = SceneMan:ShortestDistance(self.MuzzlePos, hitPos, SceneMan.SceneWrapsX).Magnitude
					/ self.effectSkip;
				local moveDir = Vector(self.effectSkip * negativeNum, 0):RadRotate(self.RotAngle);
				local checkPos = Vector(self.MuzzlePos.X, self.MuzzlePos.Y);
				for i = 1, effectAmount do
					if checkPos.X > SceneMan.SceneWidth then
						checkPos = Vector(checkPos.X - SceneMan.SceneWidth, checkPos.Y);
					elseif checkPos.X < 0 then
						checkPos = Vector(SceneMan.SceneWidth + checkPos.X, checkPos.Y);
					end
					local beamEffect = CreateAEmitter("Dantes Ion Beam Emitter", "CorpusKinesis.rte");
					beamEffect.Pos = checkPos;
					MovableMan:AddParticle(beamEffect);
					checkPos = checkPos + moveDir;
				end
			else
				local effectAmount = SceneMan:ShortestDistance(self.MuzzlePos, hitPos, SceneMan.SceneWrapsX).Magnitude
					/ self.effectSkip;
				local moveDir = Vector(self.effectSkip * negativeNum, 0):RadRotate(self.RotAngle);
				local checkPos = Vector(self.MuzzlePos.X, self.MuzzlePos.Y);
				for i = 1, effectAmount do
					local beamEffect = CreateAEmitter("Dantes Ion Beam Emitter", "CorpusKinesis.rte");
					beamEffect.Pos = checkPos;
					MovableMan:AddParticle(beamEffect);
					checkPos = checkPos + moveDir;
				end
			end
		else
			local numOfChargeFx = self.chargeTimer.ElapsedSimTimeMS
					/ self.chargeTime
					* (self.chargeParticlesMax - self.chargeParticlesMin)
				+ self.chargeParticlesMin;
			for i = 1, numOfChargeFx do
				local chargeFx = CreateMOPixel("Dantes Ion Charge Spark", "CorpusKinesis.rte");
				chargeFx.Pos = self.MuzzlePos
					+ Vector(self.chargeParticleDist, 0):RadRotate(math.random() * (math.pi * 2));
				chargeFx.Vel = SceneMan
					:ShortestDistance(chargeFx.Pos, self.MuzzlePos, SceneMan.SceneWrapsX)
					:SetMagnitude(self.chargeParticleVel);
				chargeFx.Team = self.Team;
				MovableMan:AddParticle(chargeFx);
			end
		end
	else
		self.chargeTimer:Reset();
		self.chargePlayed = 0;
	end

	if self.Magazine ~= nil then
		self.lastMag = self.Magazine;
		self.lastAmmo = self.Magazine.RoundCount;
		self.dingSound = false;
		if self.Magazine.RoundCount <= 0 then
			self:Reload();
		end
	else
		if self.dingSound == false then
			if MovableMan:IsParticle(self.lastMag) then
				if self.HFlipped == false then
					self.negativeNum = 1;
				else
					self.negativeNum = -1;
				end
				self.lastMag.Sharpness = 1;
				self.lastMag.Vel = self.lastMag.Vel + Vector(-12 * self.negativeNum, 0):RadRotate(self.RotAngle);
			end
		end
		self.dingSound = true;
	end
end
