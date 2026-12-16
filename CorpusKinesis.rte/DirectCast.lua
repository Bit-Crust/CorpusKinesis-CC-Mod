function Create(self)
	self.Pos.Y = self.Pos.Y + self:GetAltitude(0, 0) - 150
	self.unloadTimer = Timer()
	--self.mana = 200;
end

function Update(self)
	if self.unloadTimer:IsPastSimMS(1000) then
		while self:HasObjectInGroup("Scrolls") == true do
			for i = 1, 70 do
				local name, cost = SpellGet(i)
				cost = math.max(cost, 1)
				--print(name);
				if self:HasObject(name .. " Scroll") then
					self:RemoveInventoryItem(name .. " Scroll")
					--print(self:HasObject("Empty Spell Trap"));
					if self:HasObject("Empty Spell Trap") then
						self:RemoveInventoryItem("Empty Spell Trap")
						local mine = CreateMOSRotating("Spell Mine")
						mine.Pos = self.Pos
						mine.Vel = self.Vel + Vector(math.random() * 10, 0):RadRotate(math.random() * 2 * math.pi)
						mine.Sharpness = self.Team * 100 + i
						MovableMan:AddParticle(mine)
					else
						--for j = 1, math.max(math.floor(self.mana / cost), 1), 1 do
						SpellCast(i, self, self.Pos, self.Pos, math.random() * 2 * math.pi, self.Team)
						--end
					end
				end
			end
		end
		self:GibThis()
		--self.Pos.Y = self.Pos.Y - 10;
	end
end

function Destroy(self)
	ActivityMan:GetActivity():ReportDeath(self.Team, -1)
end
