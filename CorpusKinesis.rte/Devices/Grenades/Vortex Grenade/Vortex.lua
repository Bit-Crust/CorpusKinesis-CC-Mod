function Create(self) end

function Destroy(self) end

function Update(self)
	for actor in MovableMan.Particles do
		if actor.PresetName == "ESD6 Vortex Particle" then
			local diff = math.sqrt(math.pow((actor.Pos.X - self.Pos.X), 2) + math.pow((actor.Pos.Y - self.Pos.Y), 2))
			if diff < 50 then
				diff = 50
			end
			if diff < 500 then
				local diffx = actor.Pos.X - self.Pos.X
				local diffy = actor.Pos.Y - self.Pos.Y
				local ang = math.atan2(diffy, diffx)
				actor.Vel.Y = actor.Vel.Y - ((150 / math.pow(diff, 1)) * math.sin(ang))
				actor.Vel.X = actor.Vel.X - ((150 / math.pow(diff, 1)) * math.cos(ang))
			end
		end
	end
	for actor in MovableMan.Actors do
		local diff = math.sqrt(math.pow((actor.Pos.X - self.Pos.X), 2) + math.pow((actor.Pos.Y - self.Pos.Y), 2))
		if diff < 30 then
			diff = 30
		end
		if diff < 220 and (actor.PinStrength <= 0) then
			local diffx = actor.Pos.X - self.Pos.X
			local diffy = actor.Pos.Y - self.Pos.Y
			local ang = math.atan2(diffy, diffx)
			actor.Vel.Y = actor.Vel.Y - (220 / diff * math.sin(ang))
			actor.Vel.X = actor.Vel.X - (220 / diff * math.cos(ang))
			--         if diff < 35 then
			--            actor:GibThis()
			--         end
		end
	end
	for item in MovableMan.Items do
		local diff = math.sqrt(math.pow((item.Pos.X - self.Pos.X), 2) + math.pow((item.Pos.Y - self.Pos.Y), 2))
		if diff < 30 then
			diff = 30
		end
		if diff < 220 then
			local diffx = item.Pos.X - self.Pos.X
			local diffy = item.Pos.Y - self.Pos.Y
			local ang = math.atan2(diffy, diffx)
			item.Vel.Y = item.Vel.Y - (200 / diff * math.sin(ang))
			item.Vel.X = item.Vel.X - (200 / diff * math.cos(ang))
		end
	end
end
