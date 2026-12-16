function Create(self)
	self.i = 1;
	if self.PresetName == "Diarmuid Energy Particle CounterClockwise" then
		self.i = -1;
	end

	self.j = 1;
	if self.HFlipped then
		self.j = -1;
	end

	self.turnRate = 6;
end

function Update(self)
	if self.Age > 20 then
		self.Vel = Vector(self.Vel.X, self.Vel.Y):DegRotate(self.i * self.j * self.turnRate);
	end
end
