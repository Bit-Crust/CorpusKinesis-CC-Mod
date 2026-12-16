function Create(self)
	self.mapWrapX = SceneMan.SceneWrapsX;
	self.switchTimer = Timer();
	self.fuelTimer = Timer();
	self.didSwitch = false;
	self.releasedFire = false;
	self.parentPlayer = 0;
	self.currentFuel = 0;

	self.switchTime = 230;
	self.switchOnDestroy = true;
	self.missileFuel = 1000;
	self.smartHome = true;
	self.turnSharpness = 0.75;

	self.halfPi = math.pi * 0.5;

	self.explodeTimer = Timer();

	local curDist = 10;
	for i = 1, MovableMan:GetMOIDCount() - 1 do
		local gun = MovableMan:GetMOFromID(i);
		if
			gun
			and gun.PresetName == "Dantes Stick"
			and gun.ClassName == "HDFirearm"
			and SceneMan:ShortestDistance(self.Pos, ToHDFirearm(gun).MuzzlePos, self.mapWrapX).Magnitude < curDist
		then
			self.actor = MovableMan:GetMOFromID(gun.RootID);
			if MovableMan:IsActor(self.actor) then
				self.parent = ToActor(self.actor);
				self.parentGun = ToHDFirearm(gun);
				self.currentFuel = self.missileFuel;
				self.Vel = self.parent.Vel + Vector(15, 0):RadRotate(self.parent:GetAimAngle(true));
				self.RotAngle = self.parent:GetAimAngle(true) - (self.HFlipped and math.pi or 0);
			end
		end
	end
end

function Update(self)
	if MovableMan:IsActor(self.parent) and self.parent:HasObject("Dantes Stick") then
		if self.fuelTimer:IsPastSimMS(100) then
			self.fuelTimer:Reset();
			self.currentFuel = self.currentFuel - 1;
		end

		if self.currentFuel <= 0 then
			self:GibThis();
		end

		if self.didSwitch == false then
			if self.switchTimer.ElapsedSimTimeMS < self.switchTime then
				if self.parent:GetController():IsState(Controller.WEAPON_FIRE) == false then
					self.releasedFire = true;
				end
			end

			if
				self.switchTimer.ElapsedSimTimeMS >= self.switchTime
				and self.releasedFire == false
				and self.parent:GetController():IsState(Controller.WEAPON_FIRE) == true
				and self.parent:IsPlayerControlled() == true
			then
				self:EnableEmission(true);

				self.controller = CreateACrab("Dantes Stick Remote Control", "CorpusKinesis.rte");
				self.controller.Team = self.parent.Team;
				self.controller.Pos = self.Pos;
				self.controller.HFlipped = self.parent.HFlipped;
				self.controller:SetAimAngle(self.parent:GetAimAngle(false));
				MovableMan:AddActor(self.controller);

				self.parentPlayer = self.parent:GetController().Player;
				ActivityMan:GetActivity():SwitchToActor(self.controller, self.parentPlayer, self.parent.Team);

				self.didSwitch = true;
				self.switchTimer:Reset();
			elseif self.switchTimer.ElapsedSimTimeMS >= self.switchTime and self.didSwitch == false then
				self:EnableEmission(true);

				if MovableMan:IsActor(self.target) then
					if self.smartHome == true then
						local targetPosition = self.target.Pos;

						if self.target.Vel.Magnitude > 5 then
							local time = SceneMan:ShortestDistance(self.Pos, self.target.Pos, self.mapWrapX).Magnitude
								/ self.Vel.Magnitude;

							local endPoint = Vector(self.target.Vel.Magnitude * time, 0):RadRotate(
								self.target.Vel.AbsRadAngle
							);
							local distance = endPoint.Magnitude;
							local dotSpacing = 5;
							local dots = distance / dotSpacing;

							for i = 1, dots do
								local checkPos = self.target.Pos
									+ Vector(endPoint.X, endPoint.Y):SetMagnitude((i / dots) * distance);
								if SceneMan.SceneWrapsX == true then
									if checkPos.X > SceneMan.SceneWidth then
										checkPos = Vector(checkPos.X - SceneMan.SceneWidth, checkPos.Y);
									elseif checkPos.X < 0 then
										checkPos = Vector(SceneMan.SceneWidth + checkPos.X, checkPos.Y);
									end
								end
								local terrCheck = SceneMan:GetTerrMatter(checkPos.X, checkPos.Y);
								if terrCheck == 0 then
									targetPosition = checkPos;
								else
									break;
								end
							end
						end

						local aimVector = SceneMan:ShortestDistance(self.Pos, targetPosition, self.mapWrapX);
						local angleCheck = ((aimVector.AbsRadAngle - self.Vel.AbsRadAngle) * self.turnSharpness);
						if math.abs(angleCheck) > self.halfPi then
							self.RotAngle = self.Vel.AbsRadAngle + (self.halfPi * -1) - (self.HFlipped and math.pi or 0);
						else
							self.RotAngle = aimVector.AbsRadAngle + angleCheck - (self.HFlipped and math.pi or 0);
						end
					else
						local aimVector = SceneMan:ShortestDistance(self.Pos, self.target.Pos, self.mapWrapX);
						self.RotAngle = aimVector.AbsRadAngle - (self.HFlipped and math.pi or 0);
					end
				end
			end
		elseif self.didSwitch == true then
			if MovableMan:IsActor(self.controller) and MovableMan:IsActor(self.parent) then
				if self.controller:IsPlayerControlled() == true then
					self.controller.Health = self.currentFuel;
					self.controller.Pos = self.Pos;
					self.RotAngle = self.controller:GetAimAngle(true) - (self.HFlipped and math.pi or 0);

					if self.switchTimer:IsPastSimMS(500) == true then
						if self.controller:GetController():IsState(Controller.WEAPON_FIRE) == false then
							self.releasedFire = true;
						end
					end

					if
						self.controller:GetController():IsState(Controller.WEAPON_FIRE)
						and self.releasedFire == true
					then
						if self.switchOnDestroy == true then
							ActivityMan:GetActivity():SwitchToActor(self.parent, self.parentPlayer, self.parent.Team);
						end
						self:GibThis();
						self.controller.ToDelete = true;
					end

					if self.controller:GetController():IsState(Controller.BODY_CROUCH) then
						self.didSwitch = false;
						ActivityMan:GetActivity():SwitchToActor(self.parent, self.parentPlayer, self.parent.Team);
						self.controller.ToDelete = true;
					end
				else
					self.didSwitch = false;
					self.controller.ToDelete = true;
				end
			else
				self:GibThis();
			end
		end
	else
		self:GibThis();
	end
	if self.explodeTimer:IsPastSimMS(600000) then
		self:GibThis();
	end
end

function Destroy(self)
	if MovableMan:IsActor(self.controller) and MovableMan:IsActor(self.parent) then
		if MovableMan:IsActor(self.parent) and self.switchOnDestroy == true then
			ActivityMan:GetActivity():SwitchToActor(self.parent, self.parentPlayer, self.parent.Team);
		end
		self.controller.ToDelete = true;
	end
end
