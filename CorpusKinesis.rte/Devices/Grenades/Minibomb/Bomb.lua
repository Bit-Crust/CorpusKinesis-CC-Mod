function Create(self)
	print("BB-1 planted!")
	--Make sure the green C-4 list exists.
	if bombListBB1 == nil then
		--If not, create it.
		bombListBB1 = {}
	end
	--Add this C-4 to the list.
	bombListBB1[#bombListBB1 + 1] = self
	if self.Sharpness ~= 255 then
		self.target = MovableMan:GetMOFromID(self.Sharpness)
		self.AttachedToMO = true
		self.stickposition = self.Pos - self.target.Pos
		if self.target.HFlipped == self.HFlipped then
			self.targetFlipped = false
		else
			self.targetFlipped = true
		end
		self.targetRot = self.target.RotAngle
		self.startRot = self.RotAngle
	else
		self.AttachedToMO = false
	end
	self.BoomOffset = Vector(10, 0)
end

function Update(self)
	if self.AttachedToMO then
		if self.target ~= nil and self.target.ID ~= 255 then
			self.Pos = self.target.Pos + self.target:RotateOffset(self.stickposition)
			self.RotAngle = self.startRot + (self.target.RotAngle - self.targetRot)
			self.PinStrength = 10000
			self.Vel = self.target.Vel --Vector(0,0);
			if self.targetFlipped then
				self.HFlipped = not self.target.HFlipped
			else
				self.HFlipped = self.target.HFlipped
			end
		else
			self.PinStrength = 0
			self.AttachedToMO = false
		end
	end
	if self.HFlipped then
		self.BoomOffset = Vector(-10, 0)
	else
		self.BoomOffset = Vector(10, 0)
	end
	self.BoomOffset:RadRotate(self.RotAngle)
	self.ToSettle = false
	self:NotResting()
end
function Destroy(self)
	local ExplChrg = CreateMOSRotating("Blast Bomb BB-1 Explosion", "OnLine.rte")
	if self.AttachedToMO then
		ExplChrg.Pos = self.Pos
	else
		ExplChrg.Pos = self.Pos + self.BoomOffset
	end
	MovableMan:AddParticle(ExplChrg)
	ExplChrg:GibThis()
end
