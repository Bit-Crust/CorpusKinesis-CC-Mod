function BeamSwordMelee(actor)
	local gun = ToAHuman(actor).EquippedItem
	if gun ~= nil then
		local gun = ToHDFirearm(gun)
		local magSwitchName = "Magazine Sword"
		if gun.Magazine == nil or (gun.Magazine ~= nil and gun.Magazine.PresetName ~= magSwitchName) then
			gun:SetNextMagazineName(magSwitchName)
			gun:Reload()
		end
	end
end

function BeamSwordDigger(actor)
	local gun = ToAHuman(actor).EquippedItem
	if gun ~= nil then
		local gun = ToHDFirearm(gun)
		local magSwitchName = "Magazine Sword Digger"
		if gun.Magazine == nil or (gun.Magazine ~= nil and gun.Magazine.PresetName ~= magSwitchName) then
			gun:SetNextMagazineName(magSwitchName)
			gun:Reload()
		end
	end
end
