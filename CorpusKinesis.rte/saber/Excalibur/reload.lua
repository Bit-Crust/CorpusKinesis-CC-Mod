function Create(self)
	self.ReloadTimer = Timer()
	self.ReloadDelay = 3000
end

function Update(self)
	if self.ReloadTimer:IsPastSimMS(self.ReloadDelay) then
		self:Reload()
	end

	if self.FiredFrame then
		self.ReloadTimer:Reset()
	end
end
