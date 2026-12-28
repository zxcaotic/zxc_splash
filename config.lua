-- zxc Splash: every setting lives here. Texts are in locales/, code for your own framework is in bridge/.
Config = {}

-- File name in locales/ without .json. 'auto' follows setr zxc:locale / setr ox:locale, else English.
Config.Locale = 'auto'

-- Looks once after the start whether a newer version is out and says so in the server console. Nothing about your server is sent.
Config.VersionCheck = true

-- /splash switches the reaction of your own character off and on again; the water still comes. false = no command
Config.Command = 'splash'

-- When the roads are wet.
Config.Rain = {
    level = 0.1,            -- how hard it has to rain, 0.0 to 1.0
    after = 5,              -- minutes the roads stay wet after the rain
    always = false,         -- true = every road is always wet
    roof = true,            -- true = it is dry under bridges, in tunnels and in buildings
}

-- Cars of players.
Config.Car = {
    speed = 45,             -- km/h from which a car throws water
    full = 95,              -- km/h at which the wall of water is as high as it gets
    reach = 3.6,            -- metres beside the car in which people get wet
    pause = 1.5,            -- seconds until the same car can do it again
    motorbikes = true,      -- they throw less
    blocked = {},           -- models that never do it, for example { `police`, `ambulance` }
}

-- Traffic that nobody drives soaks players too. Costs nothing on a server without traffic.
Config.Traffic = {
    on = true,
    speed = 32,             -- km/h; the game's own drivers are slow in the rain
}

Config.People = {
    npc = true,             -- people of the game get wet too
    swear = true,           -- and say what they think of it
    bikes = true,           -- people on a motorbike or bicycle get wet too
}

-- What the character of a player does.
Config.Reaction = {
    on = true,              -- duck and shake the water off; false = players only get wet
    armed = false,          -- also with a gun in the hand
    pause = 20,             -- seconds until the same player reacts again. Wet is wet every time
    camera = 0.06,          -- a small shake of the camera, 0.0 = none
}

-- Moving ends the reaction at once. Nobody is held in place longer than this.
Config.Hold = 0.6           -- seconds

Config.Wet = {
    seconds = 90,           -- how long clothes stay dark
    drip = 8,               -- seconds water runs off
}

Config.Water = {
    low = 1.6,              -- size of the wall of water at Config.Car.speed
    high = 2.4,             -- and at Config.Car.full
    motorbike = 0.55,       -- share of that behind a motorbike
    seconds = 0.45,         -- how long a car throws water
    view = 90.0,            -- metres from which other players see and hear it
}

Config.Sound = {
    enabled = true,
    volume = 0.6,
    range = 45.0,           -- metres from which it can be heard
}

-- Places where nobody gets wet, for example the entrance of a hospital: { at = vector3(299.0, -584.0, 43.3), size = 30.0 }
Config.Safe = {}
