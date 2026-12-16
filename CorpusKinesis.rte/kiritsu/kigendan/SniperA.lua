function Create(self)
	self.bipodOffset = Vector(1, 8);
	self.pinDepth = 2;
	self.bipodStanceOffset = Vector(19, -8);

	self.originalName = self.PresetName;
	self.recoil = 0;
	self.recoilRot = 0;
	self.shootTimer = Timer();
	self.sharpRange = self.SharpLength;
	self.pinnedPos = self.Pos + self:RotateOffset(self.bipodOffset);
	self.pinnedFlipped = self.HFlipped;
	self.pickedUp = false;
	self.ageCheck = 0;
	self.clicked = false;
end

function Update(self)
	if self.ageCheck + 100 < self.Age then
		self.PresetName = self.originalName;
	end
	self.ageCheck = self.Age;
	local negatore = 1;
	if self.HFlipped then
		negatore = -1;
	end
	if self.RotAngle < 0 then
		self.RotAngle = self.RotAngle + math.pi * 2;
	else
		if self.RotAngle > math.pi * 2 then
			self.RotAngle = self.RotAngle - math.pi * 2;
		end
	end
	local pinStrength = 0;
	if self.PresetName == self.originalName .. " (Pinned)" then
		local strikePoint = Vector(0, 0);
		local lastPoint = Vector(0, 0);
		pinStrength = SceneMan:CastStrengthSumRay(self.pinnedPos, self.pinnedPos + Vector(-1, self.pinDepth), 0, 0)
			+ SceneMan:CastStrengthSumRay(self.pinnedPos, self.pinnedPos + Vector(0, self.pinDepth), 0, 0)
			+ SceneMan:CastStrengthSumRay(self.pinnedPos, self.pinnedPos + Vector(1, self.pinDepth), 0, 0);
		if pinStrength < 10 * self.pinDepth + self.recoil * 10 * self.pinDepth then
			self.PresetName = self.originalName;
		end
	end

	self.recoil = self.recoil * 0.99;
	self.recoilRot = self.recoilRot * 0.95;
	local recoilReduction = 0.1;
	local user = nil;
	for parent in MovableMan.Actors do
		if parent.ID == self.RootID then
			user = ToAHuman(parent);
			break;
		end
	end
	if user ~= nil then
		local aim = ToAHuman(user):GetAimAngle(false);
		ToAHuman(user):SetAimAngle(aim + self.recoil * 0.0015 * negatore);
		local armCount = 0;
		local armLength = 0;
		if user.FGArm ~= nil then
			recoilReduction = recoilReduction + user.FGArm.Mass;
			armCount = armCount + 1;
			armLength = user.FGArm.Diameter;
		end
		if user.BGArm ~= nil then
			recoilReduction = recoilReduction + user.BGArm.Mass;
			armCount = armCount + 1;
			armLength = math.max(user.BGArm.Diameter, armLength);
		end
		armLength = armLength + user.Diameter;
		local strikePoint = Vector(0, 0);
		local lastPoint = Vector(0, 0);

		local dist = SceneMan:CastObstacleRay(
			self.Pos + self:RotateOffset(self.bipodOffset),
			Vector(0, user.Height * 0.5),
			strikePoint,
			lastPoint,
			user.ID,
			self.Team,
			-1,
			0
		);
		if dist < 0 then
			dist = user.Height * 0.5;
		end

		if self.pickedUp == false then
			if self.HFlipped ~= self.pinnedFlipped then
				self.PresetName = self.originalName;
			end
		end
		if self.PresetName == self.originalName .. " (Pinned)" then
			local pinnedNegatore = 1;
			if user.HFlipped ~= self.pinnedFlipped then
				self:Deactivate();
				user:GetController():SetState(Controller.AIM_SHARP, false);
				pinnedNegatore = -1;
			end
			self.HFlipped = self.pinnedFlipped;
			if
				SceneMan:ShortestDistance(
					self.Pos + self:RotateOffset(self.bipodOffset),
					self.pinnedPos,
					SceneMan.SceneWrapsX
				).Magnitude > self.Diameter * 2
			then
				self.PresetName = self.originalName;
			else
				if self.RotAngle > math.pi * 0.25 and self.RotAngle < math.pi then
					self.RotAngle = math.pi * 0.25;
				else
					if self.RotAngle > math.pi * 0.25 and self.RotAngle < math.pi * 1.75 then
						self.RotAngle = math.pi * 1.75;
					end
				end
				self.RotAngle = self.RotAngle * pinnedNegatore + self.recoilRot * negatore * 0.1;
				self.Pos = self.pinnedPos - self:RotateOffset(self.bipodOffset);
				self.Vel = Vector(0, 0);
				user.Pos = self.Pos - self:RotateOffset(self.bipodStanceOffset);
				user.Vel = Vector(0, 0);
				local altitude = user:GetAltitude(user.Height, 0);
				if altitude >= user.Height * 0.5 then
					if self.pickedUp == false then
						self.PresetName = self.originalName;
					else
						user:GetController():SetState(Controller.WEAPON_DROP, true);
					end
				end
			end
		end
		if self.Sharpness == 2 then
			if self.PresetName == self.originalName then
				self.PresetName = self.originalName .. " (Pinned)";
				local strikePoint = Vector(0, 0);
				local lastPoint = Vector(0, 0);
				local dist = SceneMan:CastObstacleRay(
					self.Pos + self:RotateOffset(self.bipodOffset),
					Vector(0, self.pinDepth),
					strikePoint,
					lastPoint,
					user.ID,
					self.Team,
					-1,
					0
				);
				if dist >= 0 then
					self.pinnedPos = self.Pos + self:RotateOffset(self.bipodOffset) + Vector(0, dist);
				end
				self.pinnedFlipped = self.HFlipped;
			else
				self.PresetName = self.originalName;
			end
			self.Sharpness = 1;
		end
		self.pickedUp = true;
	else
		self.pickedUp = false;
		self.recoilRot = 0;
		if self.PresetName == self.originalName .. " (Pinned)" then
			self.HFlipped = self.pinnedFlipped;
			self.Pos = self.pinnedPos - self:RotateOffset(self.bipodOffset);
		end
	end
end

function Destroy(self) end
