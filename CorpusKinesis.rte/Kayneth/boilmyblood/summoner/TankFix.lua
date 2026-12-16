function Update(self)
	if self:IsPlayerControlled() and UInputMan:KeyHeld(24) then
		self.RotAngle = self.RotAngle - 0.1;
		if self.AngularVel > 30 then
			self.AngularVel = self.AngularVel - 3;
		end
		if self.AngularVel < -30 then
			self.AngularVel = self.AngularVel + 3;
		end
	end

	if self:IsPlayerControlled() and UInputMan:KeyHeld(26) then
		self.RotAngle = self.RotAngle + 0.1;
		if self.AngularVel > 30 then
			self.AngularVel = self.AngularVel - 3;
		end
		if self.AngularVel < -30 then
			self.AngularVel = self.AngularVel + 3;
		end
	end
end
