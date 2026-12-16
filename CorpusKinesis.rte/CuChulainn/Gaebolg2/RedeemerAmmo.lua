function RedeemerHEAP(actor)
	local gun = ToAHuman(actor).EquippedItem
	if gun ~= nil then
		gun.Sharpness = 1
		ToHDFirearm(gun):Reload()
	end
end

function RedeemerFrag(actor)
	local gun = ToAHuman(actor).EquippedItem
	if gun ~= nil then
		gun.Sharpness = 1
		ToHDFirearm(gun):Reload()
	end
end
