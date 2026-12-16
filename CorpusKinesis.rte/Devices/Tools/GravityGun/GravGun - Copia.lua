function Create(self)
	for actor in MovableMan.Actors do
		if math.abs(actor.Pos.X - self.Pos.X) < 10 and math.abs(actor.Pos.Y - self.Pos.Y) < 30 then
			self.owner = actor
		end
	end
	if self.owner ~= nil and self.owner.pbc == nil then
		self.owner.pbc = self
		self.checkTimer = Timer()
		self.drainTimer = Timer()
		self.timer = Timer()
		self.Vel = Vector(0, 0)
		for i = 1, MovableMan:GetMOIDCount() - 1, 1 do
			local gun = MovableMan:GetMOFromID(i)
			if gun.PresetName == "B6 Gravity Gun" then
				if
					math.abs(gun.Pos.X - self.Pos.X) < 50
					and math.abs(gun.Pos.Y - self.Pos.Y) < 50
					and gun.PresetName == "B6 Gravity Gun"
				then
					self.gun = gun
					--self.owner = MovableMan:GetMOFromID(gun.RootID);
				end
			end
		end
	else
		self:GibThis()
	end
end

function Destroy(self) end

function Update(self)
	if not self.owner:HasObject("B6 Gravity Gun") then
		self.owner.pbc = nil
		self:GibThis()
	end

	--Checks whether the user is holding the fire button.
	if self.owner:GetController():IsState(Controller.WEAPON_FIRE) then
		if self.gun == nil then
			self:GibThis()
		end

		--This wtf code aligns the shot infront of the gun somehow. Srsly those Lua guys are fudge nuclear scientist.
		if self.checkTimer:IsPastSimMS(15) then
			local theta = ToActor(self.owner):GetAimAngle(true)
			self.Pos = self.gun.Pos + Vector(math.cos(theta) * 30, math.sin(theta) * -30) --The numbers are the range. Change both of them to increase/decrease.

			for actor in MovableMan.Actors do
				if actor.GetsHitByMOs == true then
					if (actor.Pos - self.Pos).Magnitude < 20 and (actor.PinStrength <= 0) then
						actor.Pos = self.Pos
						actor.Vel.X = 0
						actor.Vel.Y = 0
						--actor.PinStrength = 0;
						--actor:SetControllerMode(Controller.CIM_DISABLED, -1); --This disables the actors AI.
						--actor.RotAngle = 180; --This makes the dude go upside down
						--actor.AngularVel = 10; --This makes the fella spin
						actor:SetWhichMOToNotHit(self.owner, 1000)
					end
				end
			end

			for iteme in MovableMan.Items do
				--if (iteme.GetsHitByMOs == true) then
				if (iteme.Pos - self.Pos).Magnitude < 20 and iteme.PinStrength <= 0 then
					iteme.Pos = self.Pos
					iteme.Vel.X = 0
					iteme.Vel.Y = 0
					--iteme.AngularVel = 6;
					iteme:SetWhichMOToNotHit(self.owner, 1000)
				end
				--end
			end

			for particle in MovableMan.Particles do
				if (particle.ClassName == "MOSRotating") or (particle.ClassName == "AEmitter") then
					if (particle.Pos - self.Pos).Magnitude < 25 and (particle.PinStrength <= 0) then
						particle.Pos = self.Pos
						particle.Vel.X = 0
						particle.Vel.Y = 0
						particle:SetWhichMOToNotHit(self.owner, 1000)
					end
				end
			end

			self.checkTimer:Reset()
		end
	else
		self.owner.pbc = nil

		if self.owner:GetController():IsState(Controller.BODY_CROUCH) then
			local power = 20
			for actore in MovableMan.Actors do
				local distVec = self.Pos - actore.Pos
				if distVec.Magnitude < power and (actore.PinStrength <= 0) then
					local theta = ToActor(self.owner):GetAimAngle(true)
					actore.Vel = Vector(math.cos(theta), -1 * math.sin(theta)):SetMagnitude(30) --Number is the firing speed
					actore:SetWhichMOToNotHit(self.owner, 1000)
				end
			end
			local power2 = 20
			for itemo in MovableMan.Items do
				local distVec = self.Pos - itemo.Pos
				if distVec.Magnitude < power2 and (itemo.PinStrength <= 0) then
					local theta = ToActor(self.owner):GetAimAngle(true)
					itemo.Vel = Vector(math.cos(theta), -1 * math.sin(theta)):SetMagnitude(20) --Number is the firing speed
					itemo:SetWhichMOToNotHit(self.owner, 1000)
				end
			end
			local power3 = 30
			for particlo in MovableMan.Particles do
				local distVec = self.Pos - particlo.Pos
				if distVec.Magnitude < power3 and (particlo.PinStrength <= 0) then
					local theta = ToActor(self.owner):GetAimAngle(true)
					particlo.Vel = Vector(math.cos(theta), -1 * math.sin(theta)):SetMagnitude(30) --Number is the firing speed
					particlo:SetWhichMOToNotHit(self.owner, 1000)
				end
			end
			self:GibThis()
		end
		--Note, upon gibbing I've rigged the firing sound on the GibSound of the ball.
		--So if you want to have the firing sound when you launch the payload, make it be the gibsound of the thing youre attaching this script to.
		self.Lifetime = 1
	end
end
