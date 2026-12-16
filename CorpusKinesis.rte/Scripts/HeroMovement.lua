local function clearAllForces(self)
	self:ClearForces();
	if self.Head then
		self.Head:ClearForces();
	end
	if self.FGArm then
		self.FGArm:ClearForces();
	end
	if self.BGArm then
		self.BGArm:ClearForces();
	end
	if self.FGLeg then
		self.FGLeg:ClearForces();
	end
	if self.BGLeg then
		self.BGLeg:ClearForces();
	end
end

local function isGrounded(pos, reach)
	return SceneMan:CastStrengthRay(pos, Vector(0, reach), 0, Vector(), 1, 0, true);
end

local function dash(self, direction)
	if self.dashTapTimer:IsPastSimMS(250) then
		self.dashTapTimer:Reset();
	else
		self.RotAngle = -0.01 * direction;
		self.Vel.Y = self.Vel.Y - 3;
		self.Vel.X = 14 * direction;
		clearAllForces(self);
	end
end

function Create(self)
	self.regenTimer = Timer();
	self.dashTapTimer = Timer();
end

function Update(self)
	local health = self.Health;

	if health > 0 then
		clearAllForces(self);

		if self.RotAngle < 1.05 then
			self.AngularVel = self.AngularVel * 0.95;
		end
		if self.RotAngle > -1.05 then
			self.AngularVel = self.AngularVel * 0.95;
		end
		if math.abs(self.RotAngle) > 1.05 then
			self.AngularVel = self.AngularVel * 1.02;
		end

		if isGrounded(self.Pos, 5) then
			self.Vel.X = self.Vel.X * 0.97;
			self.Vel.Y = self.Vel.Y - 6;
		end

		self:MoveOutOfTerrain(-20);

		if self.FGLeg and isGrounded(self.FGLeg.Pos, 25) then
			local controller = self:GetController();
			if controller:IsState(Controller.PRESS_RIGHT) then
				dash(self, 1);
			end
			if controller:IsState(Controller.PRESS_LEFT) then
				dash(self, -1);
			end
		end

		if self.regenTimer:IsPastSimMS(1000 - (100 - health) * 3) then
			self.regenTimer:Reset();
			if health < 100 then
				self.Health = health + 1;
			end
		end
	end
end
