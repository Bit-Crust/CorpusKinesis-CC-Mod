function Create(self)
	self.userRange = 20;

	self.laserRange = self.Sharpness;

	if self.Mass == 1 then
		self.dotCol = "Red Laser Dot";
	elseif self.Mass == 2 then
		self.dotCol = "Blue Laser Dot";
	elseif self.Mass == 3 then
		self.dotCol = "Green Laser Dot";
	elseif self.Mass == 4 then
		self.dotCol = "Orange Laser Dot";
	elseif self.Mass == 5 then
		self.dotCol = "Cyan Laser Dot";
	elseif self.Mass == 6 then
		self.dotCol = "Purple Laser Dot";
	else
		self.dotCol = "Red Laser Dot";
	end

	local checkVect = Vector(-self.userRange, 0);
	local userID = SceneMan:CastMORay(self.Pos, checkVect, self.ID, -2, -1, false, 0);
	local baseUserID;

	if userID == 255 then
		checkVect.X = self.userRange;
		userID = SceneMan:CastMORay(self.Pos, checkVect, self.ID, -2, -1, false, 0);
	end

	if userID ~= 255 then
		baseUserID = MovableMan:GetRootMOID(userID);
		local user = MovableMan:GetMOFromID(baseUserID);

		if user:IsActor() then
			local strikePoint = Vector(0, 0);
			local lastPoint = Vector(0, 0);
			local dist = 0;
			local aimAngle = ToActor(user):GetAimAngle(true);

			checkVect.X = math.cos(aimAngle) * self.laserRange;
			checkVect.Y = math.sin(aimAngle) * self.laserRange * -1;
			dist = SceneMan:CastObstacleRay(self.Pos, checkVect, strikePoint, lastPoint, baseUserID, self.Team, -1, 0);

			if dist >= 0 then
				local point = CreateMOPixel(self.dotCol);
				point.Pos = strikePoint;
				MovableMan:AddParticle(point);
			end
		end
	end
	self.Lifetime = 1;
end
function Update(self) end
function Destroy(self) end
