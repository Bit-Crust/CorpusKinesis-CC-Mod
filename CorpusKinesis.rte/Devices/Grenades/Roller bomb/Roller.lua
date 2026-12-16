function Create(self)
	self.Team = self.Sharpness
	self.Sharpness = 0

	self.rolldirect = -1
	if self.HFlipped == false then
		self.rolldirect = 1
	else
		self.rolldirect = 2
	end

	IgnoresTeamHits = true
end

function Update(self)
	self.ToSettle = false

	if self.rolldirect == 1 then
		self.AngularVel = math.max(-25, self.AngularVel - 5)
	elseif self.rolldirect == 2 then
		self.AngularVel = math.min(25, self.AngularVel + 5)
	end
	for actor in MovableMan.Actors do
		if actor.Team ~= self.Team then
			local distcheck = SceneMan:ShortestDistance(self.Pos, actor.Pos, true).Magnitude
			if distcheck < 30 then
				self:GibThis()
			end
		end
	end
	if self.Age >= 15000 then
		self.ToSettle = true
	end
	--[[
	local rayHitPos = Vector(0,0);
	--if (self.rolldirect == 2 and self.Vel.X < 0) or (self.rolldirect == 1 and self.Vel.X > 0) then
		if SceneMan:CastStrengthRay(self.Pos,Vector(0,(self.Radius+2)),0,rayHitPos,0,0,SceneMan.SceneWrapsX) == true then
			if self.Vel.Y > 0 then
				self.Vel = self.Vel:GetYFlipped(true);
				if self.Vel.Y > -10 then
					self.Vel.Y = -10;
				end
			end
		end
	--end
	]]
end
