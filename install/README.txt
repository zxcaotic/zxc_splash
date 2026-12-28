zxc Splash

1. Copy the folder zxc_splash into your resources. Keep its name.
2. Add this line to server.cfg:   ensure zxc_splash
3. Restart the server. When it rains, drive past somebody at the kerb with 45 km/h or more.

To try it without rain, set Config.Rain.always = true in config.lua.

Players:   /splash   switch the reaction of your own character off and on again

There is no framework, no item, no SQL and no library to set up. Every setting is explained in config.lua.

For other scripts:
  server   exports.zxc_splash:soak(playerId)                                   make somebody wet without a car
  server   AddEventHandler('zxc_splash:soaked', function(victim, driver) end)   driver is nil when it was traffic
  client   exports.zxc_splash:isWet()                                          true while your clothes are wet
bridge/server.lua is the place for your own rules: who stays dry, and what happens after somebody got wet.
