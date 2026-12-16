function Create(self)
	self.reloadTimer = Timer();
	self.reloadDelay = 3000;
end

function Update(self)
	if self.reloadTimer:IsPastSimMS(self.reloadDelay) then
		self:Reload();
	end

	if self.FiredFrame then
		self.reloadTimer:Reset();
	end
end
