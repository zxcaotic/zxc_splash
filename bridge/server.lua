-- Server bridge. Open on purpose. The script needs no framework; this is the place to connect it to yours.
Bridge = {}

-- Return false and this player stays dry, for example while on duty. driver is nil when it was traffic.
function Bridge.canSoak(victim, driver) return true end

-- Runs after a player got wet: stress, a fine for the driver, a line in your log... driver is nil when it was traffic.
-- Other resources can listen to the same thing:   AddEventHandler('zxc_splash:soaked', function(victim, driver) end)
function Bridge.onSoaked(victim, driver) end
