require("AI/NativeHumanAI");

function Create(self)
	self.mapWrapX = SceneMan.SceneWrapsX;

	self.garbTimer = Timer();

	self.dashTapTimer = Timer();
	self.alternate = true;

	self.AI = NativeHumanAI:Create(self);

	self.apx = {};
	self.apy = {};

	self.lastX = {};
	self.lastY = {};

	self.useFriction = 0.96;

	local px = self.Pos.X;
	local py = self.Pos.Y;
	for i = 0, 11 do
		self.apx[i] = px;
		self.apy[i] = py;
		self.lastX[i] = px;
		self.lastY[i] = py;
	end

	function self.drawCape()
		local drawVerts = {};
		for i = 0, 9 do
			drawVerts[i] = Vector(self.apx[i + 1] - self.apx[0], self.apy[i + 1] - self.apy[0]);
		end
		drawVerts[10] = Vector(0, 0);
		local startPos = Vector(self.apx[0], self.apy[0]);
		PrimitiveMan:DrawPolygonFillPrimitive(startPos, 21, drawVerts);
	end
end

function Update(self)
	local i = 11;
	while i > -1 do
		if i == 0 or i == 11 or (i == 2 and self.FGLeg) or (i == 9 and self.BGLeg) then
			if i == 0 or i == 11 then
				local useNum = math.max(i, 5);
				local usePos = self.Pos + Vector((-9 + useNum) * self.FlipFactor, 5):RadRotate(self.RotAngle);
				self.apx[i] = usePos.X;
				self.apy[i] = usePos.Y;
			end
			if i == 2 then
				local useNum = math.max(i, 5);
				local usePos = self.FGLeg.Pos;
				if self.HFlipped then
					usePos = self.BGLeg.Pos;
				end
				self.apx[i] = usePos.X - 3;
				self.apy[i] = usePos.Y;
			end
			if i == 9 then
				local useNum = math.max(i, 5);
				local usePos = self.BGLeg.Pos;
				if self.HFlipped then
					usePos = self.FGLeg.Pos;
				end
				self.apx[i] = usePos.X + 3;
				self.apy[i] = usePos.Y;
			end
		else
			local accX = 0;
			local accY = 0.05;

			local velX = self.apx[i] - self.lastX[i];
			local velY = self.apy[i] - self.lastY[i];

			local nextX = self.apx[i] + (velX + accX) * self.useFriction;
			local nextY = self.apy[i] + (velY + accY) * self.useFriction;

			self.lastX[i] = self.apx[i];
			self.lastY[i] = self.apy[i];

			self.apx[i] = nextX;
			self.apy[i] = nextY;
		end

		local j = 0;

		while j < 2 do
			if i < 11 then
				local cableLength = 4;

				if i == 5 then
					cableLength = 15;
				end

				local diffX = self.apx[i + 1] - self.apx[i];
				local diffY = self.apy[i + 1] - self.apy[i];
				local d = math.sqrt(math.abs((diffX * diffX) + (diffY * diffY)));
				local dmin = math.max(d, 0.000001);

				local difference = (cableLength - d) / dmin;

				local useSpring = 0.4;

				local translateX = diffX * useSpring * difference * self.useFriction;
				local translateY = diffY * useSpring * difference * self.useFriction;

				self.apx[i + 1] = self.apx[i + 1] + translateX;
				self.apy[i + 1] = self.apy[i + 1] + translateY;
				self.apx[i + 1] = self.apx[i + 1] - translateX;
				self.apy[i + 1] = self.apy[i + 1] - translateY;

				local diffX = self.apx[i] - self.apx[i + 1];
				local diffY = self.apy[i] - self.apy[i + 1];
				local d = math.sqrt(math.abs((diffX * diffX) + (diffY * diffY)));
				local dmin = math.max(d, 0.000001);

				local difference = (cableLength - d) / dmin;
				local useSpring = 0.45;

				local translateX = diffX * useSpring * difference * self.useFriction;
				local translateY = diffY * useSpring * difference * self.useFriction;

				local nextX = self.apx[i] + translateX;
				local nextY = self.apy[i] + translateY;
				self.apx[i] = nextX;
				self.apy[i] = nextY;

				local nextX = self.apx[i + 1] - translateX;
				local nextY = self.apy[i + 1] - translateY;
				self.apx[i + 1] = nextX;
				self.apy[i + 1] = nextY;
			end
			j = j + 1;
		end
		i = i - 1;
	end

	self.drawCape();

	local health = self.Health;

	if health > 0 then
		self:ClearForces();
		if self.Head then
			if self.Head then
				self.Head:ClearForces();
			end
		end
		if self.FGArm then
			if self.FGArm then
				self.FGArm:ClearForces();
			end
		end
		if self.BGArm then
			if self.BGArm then
				self.BGArm:ClearForces();
			end
		end
		if self.FGLeg then
			if self.FGLeg then
				self.FGLeg:ClearForces();
			end
		end
		if self.BGLeg then
			if self.BGLeg then
				self.BGLeg:ClearForces();
			end
		end
		if self.RotAngle < 1.05 then
			self.AngularVel = self.AngularVel * 0.95;
		end
		if self.RotAngle > -1.05 then
			self.AngularVel = self.AngularVel * 0.95;
		end

		if self.RotAngle > 1.05 then
			self.AngularVel = self.AngularVel * 1.02;
		end
		if self.RotAngle < -1.05 then
			self.AngularVel = self.AngularVel * 1.02;
		end

		local terrCheck = Vector(0, 0);
		local ray = SceneMan:CastStrengthRay(self.Pos, Vector(0, 5), 0, terrCheck, 1, 0, true);
		if ray == true then
			self.Vel.X = self.Vel.X * 0.97;
		else
		end

		local terrCheck = Vector(0, 0);
		local ray = SceneMan:CastStrengthRay(self.Pos, Vector(0, 5), 0, terrCheck, 1, 0, true);
		if ray == true then
			local landOnFeet = 6;
			self.Vel.Y = self.Vel.Y - landOnFeet;
		else
		end

		self:MoveOutOfTerrain(-20);

		if self.FGLeg then
			local terrCheck = Vector(0, 0);
			local ray = SceneMan:CastStrengthRay(self.FGLeg.Pos, Vector(0, 25), 0, terrCheck, 1, 0, true);
			if ray == true then
				local ownCont = self:GetController();
				if ownCont:IsState(Controller.PRESS_RIGHT) then
					if self.dashTapTimer:IsPastSimMS(250) then
						self.dashTapTimer:Reset();
					else
						self.RotAngle = -0.01;
						self.Vel.Y = self.Vel.Y - 3;
						self.Vel.X = 14;

						self:ClearForces();
						if self.Head then
							if self.Head then
								self.Head:ClearForces();
							end
						end
						if self.FGArm then
							if self.FGArm then
								self.FGArm:ClearForces();
							end
						end
						if self.BGArm then
							if self.BGArm then
								self.BGArm:ClearForces();
							end
						end
						if self.FGLeg then
							if self.FGLeg then
								self.FGLeg:ClearForces();
							end
						end
						if self.BGLeg then
							if self.BGLeg then
								self.BGLeg:ClearForces();
							end
						end
					end
				end

				local ownCont = self:GetController();
				if ownCont:IsState(Controller.PRESS_LEFT) then
					if self.dashTapTimer:IsPastSimMS(250) then
						self.dashTapTimer:Reset();
					else
						self.RotAngle = 0.01;
						self.Vel.Y = self.Vel.Y - 3;
						self.Vel.X = -14;

						self:ClearForces();
						if self.Head then
							if self.Head then
								self.Head:ClearForces();
							end
						end
						if self.FGArm then
							if self.FGArm then
								self.FGArm:ClearForces();
							end
						end
						if self.BGArm then
							if self.BGArm then
								self.BGArm:ClearForces();
							end
						end
						if self.FGLeg then
							if self.FGLeg then
								self.FGLeg:ClearForces();
							end
						end
						if self.BGLeg then
							if self.BGLeg then
								self.BGLeg:ClearForces();
							end
						end
					end
				end
			end
		end

		if self.garbTimer:IsPastSimMS(1000 - (100 - health) * 3) then
			self.garbTimer:Reset();
			if health < 100 then
				self.Health = health + 1;
			end
		end
	end
end

function UpdateAI(self)
	self.AI:Update(self);
end
