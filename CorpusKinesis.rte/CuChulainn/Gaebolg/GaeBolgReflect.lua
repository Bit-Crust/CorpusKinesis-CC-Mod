function Create(self)
	local actor = MovableMan:GetMOFromID(self.RootID);
	if MovableMan:IsActor(actor) then
		self.parent = ToActor(actor);
	end

	self.reflectTimer = Timer();
	self.blockAngle = self.RotAngle;
	self.randBlock = 1;

	self.hitNum = 0;

	self.rechargeTimer = Timer();
	self.ammoCounter = 50;

	self.Magazine.RoundCount = self.ammoCounter;

	self.angleModifier = 0;
	self.spinTimer = Timer();
	self.stanceSave = self.StanceOffset;

	self.stanceAngle = 0;

	function self.getStanceAng(target)
		if self.HFlipped then
			self.stanceAngle = 0.25 + SceneMan:ShortestDistance(self.Pos, target.Pos, true).AbsRadAngle + math.pi;
		else
			self.stanceAngle = 0.25 + SceneMan:ShortestDistance(self.Pos, target.Pos, true).AbsRadAngle;
		end
	end
end

function Update(self)
	if MovableMan:IsActor(self.parent) and self.RootID == self.parent.ID then
		if self.Magazine ~= nil then
			if self.HFlipped then
				self.negatore = 1;
			else
				self.negatore = -1;
			end

			if not self.reflectTimer:IsPastSimMS(310 - (20 * self.parent.Sharpness)) then
				local blockAng = self.blockAngle;

				if not self.reflectTimer:IsPastSimMS(35) then
					local rand = math.random(0, 4);
					if rand == 1 then
						self.Magazine.Frame = 9;
					elseif rand == 2 then
						self.Magazine.Frame = 4;
					elseif rand == 3 then
						self.Magazine.Frame = 11;
					elseif rand == 4 then
						self.Magazine.Frame = 12;
					else
						self.Magazine.Frame = 4;
					end
					self.blockAngle = blockAng * 1.01;
				elseif not self.reflectTimer:IsPastSimMS(55) then
					self.Magazine.Frame = 5;
					self.blockAngle = blockAng * 0.999;
				elseif not self.reflectTimer:IsPastSimMS(95) then
					self.Magazine.Frame = 5;
					self.blockAngle = blockAng * 0.995;
				elseif not self.reflectTimer:IsPastSimMS(120) then
					self.Magazine.Frame = 6;
					self.blockAngle = blockAng * 0.99;
				elseif not self.reflectTimer:IsPastSimMS(155) then
					self.Magazine.Frame = 7;
					self.blockAngle = blockAng * 0.98;
				elseif not self.reflectTimer:IsPastSimMS(210) then
					self.Magazine.Frame = 8;
					self.blockAngle = blockAng * 0.97;
				elseif not self.reflectTimer:IsPastSimMS(260) then
					self.Magazine.Frame = 9;
					self.blockAngle = blockAng * 0.95;
				end

				self.RotAngle = self.blockAngle;
			else
				self.Magazine.Frame = math.random(0, 3);

				local blockAng = self.blockAngle;
				if blockAng ~= 0 then
					if blockAng > math.pi then
						blockAng = blockAng - math.pi;
					elseif blockAng < -math.pi then
						blockAng = blockAng + math.pi;
					end

					if math.abs(self.blockAngle) < (math.pi * 0.5) then
						self.blockAngle = blockAng * 0.8;
					else
						self.blockAngle = blockAng * 1.1;

						if math.abs(self.blockAngle) >= math.pi then
							self.blockAngle = 0;
						end
					end

					if self.blockAngle < -0.08 and self.blockAngle > 0.08 then
						local rand = math.random(0, 4);
						if rand < 2 then
							self.Magazine.Frame = 14;
						else
							self.Magazine.Frame = 15;
						end
					else
						self.Magazine.Frame = 16;
					end

					if self.blockAngle > -0.03 and self.blockAngle < 0.03 then
						self.blockAngle = 0;
					end
					self.RotAngle = self.RotAngle + blockAng;
				end

				local angle = self.RotAngle;

				if self.parent:GetController():IsState(13) then
					self.RotAngle = angle - 0.05 * self.negatore;
					self.Pos = self.Pos + Vector(0, -3 * self.negatore):RadRotate(self.parent:GetAimAngle(true));
				else
					self.RotAngle = angle - 0.55 * self.negatore;
				end
			end

			if self:IsActivated() then
				self.rechargeTimer:Reset();

				local angMod = 0;

				if
					self.spinTimer:IsPastSimMS(535 - (20 * self.parent.Sharpness))
					and self.reflectTimer:IsPastSimMS(350)
					and self.blockAngle == 0
				then
					angMod = self.angleModifier;

					if angMod == 0 then
						local soundFx = CreateAEmitter("Fate Blade Deflect", "CorpusKinesis.rte");
						soundFx.Pos = self.Pos;
						MovableMan:AddParticle(soundFx);
					end

					local posNeg;
					if self.randBlock > 0 then
						posNeg = 1;
					else
						posNeg = -1;
					end

					self.angleModifier = angMod - 0.27 * posNeg;

					local rand = math.random(0, 4);
					if rand < 2 then
						self.Magazine.Frame = 14;
					else
						self.Magazine.Frame = 15;
					end

					if posNeg == 1 then
						if angMod <= -(math.pi * 2) then
							self.angleModifier = 0;
							angMod = 0;
							self.spinTimer:Reset();
						end
					else
						if angMod >= (math.pi * 2) then
							self.angleModifier = 0;
							angMod = 0;
							self.spinTimer:Reset();
						end
					end
				end

				local angle = self.RotAngle;
				self.RotAngle = angle - angMod * self.negatore;
				self.Pos = self.Pos + Vector(angMod * 0.5 * self.negatore, 0):RadRotate(self.RotAngle);

				if self.ammoCounter > 1 then
					for particle in MovableMan:GetMOsInRadius(self.Pos, 50, self.Team) do
						if particle.HitsMOs == true then
							if particle.PresetName == "Fate Blade Killing B" and particle.Team ~= self.Team then
								if self.ammoCounter > 1 then
									self.getStanceAng(particle);
									local getPos = Vector(-11, -3):RadRotate(self.stanceAngle);
									local angle = SceneMan:ShortestDistance(getPos, particle.Pos, true).AbsRadAngle;

									self.reflectTimer:Reset();
									self.randBlock = math.random(-5, 5);

									self.blockAngle = angle - self.randBlock * 0.4;

									local soundFx = CreateAEmitter("Fate Blade Clash", "CorpusKinesis.rte");
									soundFx.Pos = particle.Pos;
									soundFx.RotAngle = self.RotAngle + math.pi;
									MovableMan:AddParticle(soundFx);

									local strikePoint = Vector(0, -1);
									self.parent:AddAbsForce(particle.Vel * 0.5, strikePoint);
									self.parent.Vel = self.parent.Vel * 0.85;
									self.reflectTimer:Reset();
									particle.Pos.Y = particle.Pos.Y - 50000;
									particle.ToDelete = true;
									self.ammoCounter = self.ammoCounter - 1;
								end
							end

							if particle.PresetName == "Fate Blade Killing C" and particle.Team ~= self.Team then
								if self.ammoCounter > 1 then
									self.getStanceAng(particle);
									local getPos = Vector(-11, -3):RadRotate(self.stanceAngle);
									local angle = SceneMan:ShortestDistance(getPos, particle.Pos, true).AbsRadAngle;

									self.reflectTimer:Reset();
									self.blockAngle = angle;

									local soundFx = CreateAEmitter("Fate Blade Clash", "CorpusKinesis.rte");
									soundFx.Pos = particle.Pos;
									soundFx.RotAngle = self.RotAngle + math.pi;
									MovableMan:AddParticle(soundFx);

									local strikePoint = Vector(0, -1);
									self.parent:AddAbsForce(particle.Vel * 0.2, strikePoint);
									self.parent.Vel = self.parent.Vel * 0.85;
									self.reflectTimer:Reset();

									particle.Pos.Y = particle.Pos.Y - 50000;
									particle.ToDelete = true;

									self.ammoCounter = self.ammoCounter - 0.25;
								end
							end

							if particle.PresetName == "Lightning Particle Null" and particle.Team ~= self.Team then
								particle.ToDelete = true;

								if self.ammoCounter > 1 then
									self.ammoCounter = self.ammoCounter - 0.2;
								end
							end
							if
								particle.ClassName == "MOPixel"
								and particle.Vel:MagnitudeIsGreaterThan(30)
								and particle.PresetName ~= "Fate Blade Killing B"
							then
								if self.ammoCounter > 1 then
									local moid = SceneMan:CastMORay(
										particle.Pos,
										particle.Vel * 1.5,
										particle.ID,
										particle.Team,
										0,
										false,
										3
									);
									if moid ~= 255 and moid ~= 0 then
										local hitMO = MovableMan:GetMOFromID(moid);
										local root = MovableMan:GetMOFromID(hitMO.RootID);

										if hitMO and (MovableMan:IsActor(root)) then
											self.getStanceAng(particle);
											local getPos = Vector(-11, -3):RadRotate(self.stanceAngle);
											local angle =
												SceneMan:ShortestDistance(getPos, particle.Pos, true).AbsRadAngle;

											self.reflectTimer:Reset();
											self.randBlock = math.random(-5, 5);

											self.blockAngle = angle - (self.randBlock * 0.4 * -1 * self.negatore);
											self.blockDiff = self.blockAngle - self.RotAngle;

											local rand = math.random(0, 1);
											if rand == 1 then
												self.Magazine.Frame = 12;
											else
												self.Magazine.Frame = 11;
											end

											local rand = math.random(-27, 27);

											local uPos = particle.Pos;
											local soundFx = CreateAEmitter("Fate Blade Swing", "CorpusKinesis.rte");
											if rand > 15 or rand < -15 then
												soundFx = CreateAEmitter("Fate Blade Deflect", "CorpusKinesis.rte");
											end
											soundFx.PinStrength = 1000;
											soundFx.Pos = uPos;
											MovableMan:AddParticle(soundFx);

											particle.Vel = Vector(particle.Vel.Magnitude, rand):RadRotate(
												self.parent:GetAimAngle(true)
											);
											particle:SetWhichMOToNotHit(self.parent, -1);
											particle.Team = self.Team;
											particle.IgnoresTeamHits = true;

											local strikePoint = Vector(0, -1);
											self.parent:AddAbsForce(particle.Vel * 0.5, strikePoint);

											self.ammoCounter = self.ammoCounter - 1;
										end
									end
								end
							end
						end
					end

					if self.reflectTimer:IsPastSimMS(410 - (20 * self.parent.Sharpness)) then
						local rayL = 0;
						local vect = Vector(18, 0);

						vect = Vector(-17 * self.negatore, -17);

						vect = vect:RadRotate(self.RotAngle);

						rayL = SceneMan:CastObstacleRay(
							Vector(self.Pos.X, self.Pos.Y),
							vect,
							Vector(0, 0),
							Vector(0, 0),
							self.parent.ID,
							self.Team,
							0,
							1
						);

						if rayL > 0 then
							local moid = SceneMan:CastMORay(self.Pos, vect, self.parent.ID, self.Team, 0, false, 0);
							if moid ~= 255 and moid ~= 0 then
								local hitMO = MovableMan:GetMOFromID(moid);
								local root = MovableMan:GetMOFromID(hitMO.RootID);

								if hitMO and not (MovableMan:IsActor(root) and ToActor(root).Health < 0) then
									if self.ammoCounter > 1 then
										self.ammoCounter = self.ammoCounter - 1;
									end

									local i = 0;
									while i < 2 do
										local burn2 = CreateMOPixel("Fate Blade Killing B", "CorpusKinesis.rte");
										burn2.Vel = vect * 0.5;
										burn2.Pos = SceneMan:GetLastRayHitPos();
										burn2.Team = self.Team;
										burn2.IgnoresTeamHits = true;
										MovableMan:AddParticle(burn2);
										i = i + 1;
									end

									if MovableMan:IsActor(root) then
										self.parent:SetWhichMOToNotHit(root, 349);
										root:SetWhichMOToNotHit(self.parent, 349);
									end
								end

								local part = CreateAEmitter("Fate Blade Ground Impact", "CorpusKinesis.rte");
								part.Pos = SceneMan:GetLastRayHitPos();
								MovableMan:AddParticle(part);

								if hitMO and MovableMan:IsActor(root) and ToActor(root).Health > 0 then
									self.getStanceAng(root);
									local getPos = Vector(11, -3):RadRotate(self.stanceAngle);
									local angle = SceneMan:ShortestDistance(getPos, root.Pos, true).AbsRadAngle;

									self.randBlock = math.random(-5, 5);

									self.blockAngle = angle + (self.randBlock * 0.4 * self.negatore);

									local dist2 = SceneMan:ShortestDistance(part.Pos, hitMO.Pos, true);
									local angle2 = SceneMan:ShortestDistance(part.Pos, hitMO.Pos, true).AbsRadAngle;

									if dist2 ~= 0 then
										vect = Vector(18, 0):RadRotate(angle2);
									end
									local soundFx = CreateAEmitter("Fate Blade Impact", "CorpusKinesis.rte");
									soundFx.Pos = SceneMan:GetLastRayHitPos();
									MovableMan:AddParticle(soundFx);

									self.hitNum = self.hitNum + 1;

									if self.hitNum < 3 then
										local burn2 = CreateMOPixel("Fate Blade Killing B", "CorpusKinesis.rte");
										burn2.Vel = vect * 0.5;
										burn2.Pos = SceneMan:GetLastRayHitPos();
										burn2.Team = self.Team;
										burn2.IgnoresTeamHits = true;
										MovableMan:AddParticle(burn2);
									else
										local i = 0;
										while i < 6 do
											local burn2 = CreateMOPixel("Fate Blade Killing B", "CorpusKinesis.rte");
											burn2.Vel = vect * 0.5;
											burn2.Pos = SceneMan:GetLastRayHitPos();
											burn2.Team = self.Team;
											burn2.IgnoresTeamHits = true;
											MovableMan:AddParticle(burn2);
											i = i + 1;
										end
										self.randBlock = self.randBlock * -1;
										self.ammoCounter = self.ammoCounter + 3;
										self.hitNum = 0;
										self.reflectTimer:Reset();

										local soundFx = CreateAEmitter("Fate Blade Swing", "CorpusKinesis.rte");
										soundFx.Pos = self.Pos;
										MovableMan:AddParticle(soundFx);

										local rand = math.random(0, 4);
										if rand == 1 then
											self.Magazine.Frame = 9;
										elseif rand == 2 then
											self.Magazine.Frame = 10;
										elseif rand == 3 then
											self.Magazine.Frame = 11;
										elseif rand == 4 then
											self.Magazine.Frame = 12;
										else
											self.Magazine.Frame = 4;
										end

										local part1 = 90 / root.Mass;
										ToActor(root).Health = ToActor(root).Health - part1;

										self.parent:SetWhichMOToNotHit(root, 219);
										root:SetWhichMOToNotHit(self.parent, 219);

										local vect3 = Vector(-26, 0);
										vect3 = Vector(-26 * self.negatore, 0);

										root:AddAbsForce(vect3 * 6 * root.Mass, SceneMan:GetLastRayHitPos());
									end
								end
							else
								local part = CreateAEmitter("Fate Blade Ground Impact", "CorpusKinesis.rte");

								part.Pos = SceneMan:GetLastRayHitPos();
								MovableMan:AddParticle(part);

								local burn = CreateMOPixel("Fate Blade Killing A", "CorpusKinesis.rte");
								burn.Vel = vect * 0.5;
								burn.Pos = SceneMan:GetLastRayHitPos();
								burn.Team = self.Team;
								burn.IgnoresTeamHits = true;
								MovableMan:AddParticle(burn);
							end
						end
					else
						self.hitNum = 0;
					end
				else
					if self.ammoCounter > 1 and not self.reflectTimer:IsPastSimMS(40) then
						self.ammoCounter = self.ammoCounter - 0.35;
						local rayL = 0;
						local vect = Vector(18, 0);

						vect = Vector(-18 * self.negatore, -18);

						vect = vect:RadRotate(self.RotAngle);

						rayL = SceneMan:CastObstacleRay(
							Vector(self.Pos.X, self.Pos.Y),
							vect,
							Vector(0, 0),
							Vector(0, 0),
							self.parent.ID,
							self.Team,
							0,
							1
						);

						if rayL > 0 then
							local part = CreateAEmitter("Fate Blade Ground Impact", "CorpusKinesis.rte");

							part.Pos = SceneMan:GetLastRayHitPos();
							MovableMan:AddParticle(part);

							local burn = CreateMOPixel("Fate Blade Killing C", "CorpusKinesis.rte");
							burn.Vel = vect * 0.5;
							burn.Pos = SceneMan:GetLastRayHitPos();
							burn.Team = self.Team;
							burn.IgnoresTeamHits = true;
							MovableMan:AddParticle(burn);
						end
					end
				end
			else
				local sharpness = self.parent.Sharpness;
				if self.rechargeTimer:IsPastSimMS(65 - sharpness * 5) and self.ammoCounter < sharpness * 25 then
					self.rechargeTimer:Reset();
					self.ammoCounter = self.ammoCounter + 1;
					self.angleModifier = 0;
					self.hitNum = 0;
				end
			end

			self.Magazine.RoundCount = self.ammoCounter;

			if not self.reflectTimer:IsPastSimMS(70) then
				local offset = Vector(11, -3):RadRotate(self.blockAngle);
				self.StanceOffset = offset;
				self.SharpStanceOffset = offset;
			else
				local offset = self.stanceSave;
				self.StanceOffset = offset;
				self.SharpStanceOffset = offset;
			end
		end
	else
		local actor = MovableMan:GetMOFromID(self.RootID);
		if MovableMan:IsActor(actor) then
			self.parent = ToActor(actor);
		end

		self.Magazine.Frame = 13;
	end

	self.Magazine.RotAngle = self.RotAngle;
end
