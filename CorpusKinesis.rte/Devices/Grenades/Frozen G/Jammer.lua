function Create(self) end

function Destroy(self)
	local curdist = 120
	for actore in MovableMan.Actors do
		local avgx = actore.Pos.X - self.Pos.X
		local avgy = actore.Pos.Y - self.Pos.Y
		local dist = math.sqrt(avgx ^ 2 + avgy ^ 2)
		if dist < curdist then
			actore:SetControllerMode(Controller.CIM_AI, -1) --Reset AI back to normal.
		end
	end
end

function Update(self)
	self.Vel.X = 0
	self.Vel.Y = 0
	local curdist = 110
	for actor in MovableMan.Actors do
		local avgx = actor.Pos.X - self.Pos.X
		local avgy = actor.Pos.Y - self.Pos.Y
		local dist = math.sqrt(avgx ^ 2 + avgy ^ 2)
		if (dist < curdist) and (actor.PinStrength <= 0) then
			--actor:SetAimAngle(math.random(math.pi/-2, math.pi/2)); --This code flips the actors aim randomly.
			actor:SetControllerMode(Controller.CIM_DISABLED, -1) --This disables the actor.
		end
	end
end
