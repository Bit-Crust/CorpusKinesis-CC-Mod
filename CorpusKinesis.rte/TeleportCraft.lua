function Create(self)
	self.Pos.Y = self.Pos.Y + self:GetAltitude(0, 0) - 30;
	self.unloadTimer = Timer();
end

function Update(self)
	if self.unloadTimer:IsPastSimMS(1000) then
		self:GibThis();
	end
end

function Destroy(self)
	ActivityMan:GetActivity():ReportDeath(self.Team, -1);
end
