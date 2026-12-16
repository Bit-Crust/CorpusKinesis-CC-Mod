local function drawAimEffect(self, rotation, pos)
	for i = 1, #self.aimEffect - 1 do
		local v1 = (self.aimEffect[i] + self.effectOffset):RadRotate(rotation);
		local v2 = (self.aimEffect[i + 1] + self.effectOffset):RadRotate(rotation);
		PrimitiveMan:DrawLinePrimitive(v1 + pos, v2 + pos, 120);
	end
end

function Create(self)
	self.scanTimer = Timer();
	self.scanTime = 25;

	self.startScanTimer = Timer();
	self.startScanTime = 200;

	self.scanRange = 1750;
	self.scanSpacing = 5;

	self.fireVel = 15;

	self.startFire = false;
	self.startScan = false;

	self.aimEffect = {
		Vector(0, 5),
		Vector(5, 0),
		Vector(10, 5),
		Vector(10, 6),
		Vector(5, 1),
		Vector(0, 6),
		Vector(1, 6),
		Vector(5, 2),
		Vector(9, 6),
	};
	self.effectTimer = Timer();
	self.effectRotPerSec = 1;
	self.effectOffset = Vector(-6, -14);
end

function Update(self)
	local turnThing = self.effectTimer.ElapsedSimTimeMS / 1000;
	if self.effectTimer:IsPastSimMS(1000) then
		self.effectTimer:Reset();
		turnThing = turnThing - math.floor(turnThing);
	end
	self.effectAngle = math.pi * 2 * turnThing;

	if self.Magazine ~= nil and self.Magazine.RoundCount > 0 then
		if self:IsActivated() then
			if self.startFire then
				if self.startScanTimer:IsPastSimMS(self.startScanTime) then
					if not self.startScan then
						self.startScan = true;
						self.scanTimer:Reset();

						local sfx = CreateAEmitter("Cu Chulainn Aim SFX Emitter", "CorpusKinesis.rte");
						sfx.Pos = self.Pos;
						MovableMan:AddParticle(sfx);
					end

					local negativeNum = 1;
					if self.HFlipped then
						negativeNum = -1;
					end
					local mo = SceneMan:CastMORay(
						self.MuzzlePos,
						Vector(self.scanRange * negativeNum, 0):RadRotate(self.RotAngle),
						self.RootID,
						self.Team,
						0,
						false,
						self.scanSpacing
					);
					if mo ~= 255 then
						local actor = MovableMan:GetMOFromID(MovableMan:GetMOFromID(mo).RootID);
						if MovableMan:IsActor(actor) then
							if self.maybeTarget == nil then
								self.maybeTarget = actor.UniqueID;
								self.target = nil;
								self.scanTimer:Reset();
							else
								if self.maybeTarget == actor.UniqueID then
									if self.scanTimer:IsPastSimMS(self.scanTime) then
										if self.target == nil then
											self.target = self.maybeTarget;
											self.targetActor = actor;

											local sfx = CreateAEmitter("Cu Chulainn Lock SFX Emitter", "CorpusKinesis.rte");
											sfx.Pos = self.Pos;
											MovableMan:AddParticle(sfx);
										end
									else
										for i = 1, 4 do
											local angle = self.effectAngle + (math.pi * 0.5 * i);
											local sOffset = Vector(
												0,
												(
														100
														- 100
															* math.min(
																1,
																(self.scanTimer.ElapsedSimTimeMS / self.scanTime)
															)
													)
											):RadRotate(angle);
											drawAimEffect(self, angle + math.pi, sOffset + actor.Pos);
										end
									end
								else
									self.scanTimer:Reset();
									self.maybeTarget = actor.UniqueID;
									self.target = nil;
									self.targetActor = nil;
								end
							end
						else
							if self.target == nil then
								self.scanTimer:Reset();
								self.maybeTarget = nil;
								self.targetActor = nil;
							end
						end
					else
						if self.target == nil then
							self.scanTimer:Reset();
							self.maybeTarget = nil;
							self.targetActor = nil;
						end
					end
				end

				if self.targetActor ~= nil then
					if MovableMan:IsActor(self.targetActor) then
						for i = 1, 4 do
							local angle = self.effectAngle + (math.pi * 0.5 * i);
							local sOffset = Vector(
								0,
								(100 - 100 * math.min(1, (self.scanTimer.ElapsedSimTimeMS / self.scanTime)))
							):RadRotate(angle);
							drawAimEffect(self, angle + math.pi, sOffset + self.targetActor.Pos);
						end
					else
						self.scanTimer:Reset();
						self.maybeTarget = nil;
						self.target = nil;
						self.targetActor = nil;
					end
				end
			else
				self.startScanTimer:Reset();
				self.startScan = false;
				self.maybeTarget = nil;
				self.target = nil;
				self.targetActor = nil;
			end
			self.startFire = true;
		else
			if self.startFire then
				local negativeNum = 1;
				if self.HFlipped then
					negativeNum = -1;
				end

				local missile = "";

				if self.Sharpness == 0 then
					missile = CreateAEmitter("Cu Chulainn HEAP Active", "CorpusKinesis.rte");
				else
					missile = CreateAEmitter("Cu Chulainn Frag Active", "CorpusKinesis.rte");
				end

				missile.Pos = self.MuzzlePos;
				missile.Vel = self.Vel + Vector(self.fireVel * negativeNum, 0):RadRotate(self.RotAngle);
				missile.RotAngle = missile.Vel.AbsRadAngle;
				missile.Team = self.Team;
				missile.IgnoresTeamHits = true;
				if self.target ~= nil then
					missile.Sharpness = self.target;
				end
				MovableMan:AddParticle(missile);

				local sfx = CreateAEmitter("Cu Chulainn Fire SFX Emitter", "CorpusKinesis.rte");
				sfx.Pos = self.Pos;
				MovableMan:AddParticle(sfx);

				local backblast = CreateAEmitter("Cu Chulainn Missile Backblast", "CorpusKinesis.rte");
				backblast.Pos = self.Pos + Vector(-16 * negativeNum, 0):RadRotate(self.RotAngle);
				backblast.Vel = self.Vel + Vector(-5 * negativeNum, 0):RadRotate(self.RotAngle);
				MovableMan:AddParticle(backblast);

				self.Magazine.RoundCount = self.Magazine.RoundCount - 1;

				if self.Magazine.RoundCount <= 0 then
					self:Reload();
				end
			end
			self.startFire = false;
		end
	end
end
