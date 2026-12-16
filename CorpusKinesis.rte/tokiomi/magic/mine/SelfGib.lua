function Create(self)
	if not self:GetParent() then
		self:GibThis();
	end
	self.gonnaGib = false;
end

function Update(self)
	if self.gonnaGib == true then
		self:GibThis();
		self.gonnaGib = false;
	end
end

function OnDetach(self, exParent)
	self.gonnaGib = true;
end
