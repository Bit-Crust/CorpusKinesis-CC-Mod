-------------------------------------------------------------
--                    KEY BINDINGS                         --
-------------------------------------------------------------
-- Keys are arranged in alphabetic order: A=1,B=2,C=3 etc. --
--           Most other keys are inaccessible!             --
--     To change the key, type "BindSlomoButton()" into    --
--        console and press ENTER, then press a key.       --
-------------------------------------------------------------

-- Slow/Reset time button.
SlomoBttn = 6

Slomo3Bttn = 27

function BindSlomoButton()
	slomoBttn = UInputMan:WhichKeyHeld()
end
