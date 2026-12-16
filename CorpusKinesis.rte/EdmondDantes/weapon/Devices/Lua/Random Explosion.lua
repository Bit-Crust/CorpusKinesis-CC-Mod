function Create(self)
	self.explodeTimer = Timer();
	self.explodeInterval = RangeRand(1000, 4000);
end

function Update(self)
	if self.explodeTimer:IsPastSimMS(self.explodeInterval) then
		self:GibThis();
	else
		self.ToSettle = false;
	end
end
