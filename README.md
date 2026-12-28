# zxc_splash

<p align="center">
  <a href="https://shop.zxcaotic.com"><img alt="Shop: shop.zxcaotic.com" src="https://img.shields.io/badge/shop-shop.zxcaotic.com-2b2b2b?style=for-the-badge"></a>
  <a href="https://github.com/zxcaotic/zxc_splash/releases/latest"><img alt="Download the latest release" src="https://img.shields.io/github/v/release/zxcaotic/zxc_splash?style=for-the-badge&label=download&color=6d9db5"></a>
  <a href="https://www.youtube.com/watch?v=hBDav_LYON4"><img alt="Watch the film on YouTube" src="https://img.shields.io/badge/showcase-youtube-c4302b?style=for-the-badge&logo=youtube&logoColor=white"></a>
  <a href="https://discord.gg/ZMy7gmz38y"><img alt="Discord" src="https://img.shields.io/badge/discord-join-5865F2?style=for-the-badge&logo=discord&logoColor=white"></a>
</p>

![zxc Splash: a car throws a wall of water over people at the kerb](docs/splash.gif)

It rains, somebody waits at the kerb, and a car comes by a little too fast. Everybody who stands there gets a wall of water, ducks, and shakes it off.

**Showcase:** [watch the film on YouTube](https://www.youtube.com/watch?v=hBDav_LYON4)

Free and open: every Lua file, the page and the texts can be read and changed.

## What it does

- **Happens by itself.** Drive past somebody at the kerb on a wet road with 45 km/h or more. There is no command and no key.
- **The faster the car, the higher the water.** It comes from the wheels on the side where people stand.
- **People react.** They duck and shake the water off. Moving ends it, and it never takes anybody out of an emote, a fight or a scene.
- **Clothes get wet**, turn darker and drip for a while.
- **Traffic does it too.** A bus of the game soaks you as well as a friend does.
- **People of the game get wet too**, and say what they think of it.
- **Everybody near sees and hears the same splash.**
- **Dry where it should be dry:** in dry weather, under bridges, in tunnels, behind walls and in the safe places you set.
- **No damage and no ragdoll.** It is a joke, not a weapon.
- **23 languages**, picked from `setr ox:locale` or set in the config.
- **Nothing to install besides the folder:** no item, no SQL, no library.
- **Update notice:** the server console tells you when a newer version is out. `Config.VersionCheck = false` turns it off.

## Install

1. Download `zxc_splash.zip` from the [latest release](https://github.com/zxcaotic/zxc_splash/releases/latest) and unpack it into your `resources` folder.
2. Add this line to `server.cfg`:

   ```cfg
   ensure zxc_splash
   ```

3. Restart the server.

It needs OneSync and server build 7290 or newer. If you use GitHub's green *Code* button instead, rename the folder from `zxc_splash-main` to `zxc_splash`.

To try it without rain, set `Config.Rain.always = true`.

## For players

`/splash` switches the reaction of your own character off and on again. The water still comes, and you still get wet.

## Settings

Everything is in [`config.lua`](config.lua), with a short note on every line:

| Part | What you decide there |
|---|---|
| `Config.Rain` | how hard it has to rain, how long roads stay wet, whether it is dry under a roof |
| `Config.Car` | from which speed, how far the water reaches, motorbikes, blocked models |
| `Config.Traffic`, `Config.People` | traffic, people of the game, what they say, people on bikes |
| `Config.Reaction`, `Config.Hold` | the reaction of players, with a gun in the hand or not, how often, camera shake |
| `Config.Wet`, `Config.Water` | how long clothes stay wet, size of the water, from how far others see it |
| `Config.Sound` | volume and range |
| `Config.Safe` | places where nobody gets wet |

## For developers

It asks no framework for anything, so it runs next to Qbox, QBCore, ESX or none of them. The places to connect it to yours are in [`bridge/`](bridge):

| Function | Side | What it is for |
|---|---|---|
| `Bridge.canReact()` | client | return `false` and the character does not react, for example while cuffed |
| `Bridge.canSoak(victim, driver)` | server | return `false` and this player stays dry |
| `Bridge.onSoaked(victim, driver)` | server | runs after somebody got wet: stress, a fine for the driver, a log |

| Export or event | Side | What it does |
|---|---|---|
| `exports.zxc_splash:soak(playerId)` | server | makes somebody wet without a car, for a fire hose or a bucket |
| `AddEventHandler('zxc_splash:soaked', function(victim, driver) end)` | server | somebody got wet; `driver` is `nil` when it was traffic |
| `exports.zxc_splash:isWet()` | client | `true` while your clothes are wet |

The server checks every splash: who drives the car, how fast it is, how far away people are, and how often it happens.

## What has been tried

The water, the wet clothes and the animations were tried in the game, and the film was shot with them in staged scenes. The finished script has been checked with simulated servers and several simulated players, not yet in the game. If something is wrong, please open an issue or tell us on Discord.

## Licence

You may use and change it on any server, also on one that earns money, and share it for free with the credit left in. You may not sell it or put it into something you sell. The full text is in [LICENSE](LICENSE).

## More from zxcaotic

This one is free, and so are [zxc_washme](https://github.com/zxcaotic/zxc_washme), writing on dirty cars with a finger, and [zxc_roundabout](https://github.com/zxcaotic/zxc_roundabout), a playground ride for you and your friends. If you like how they are made, have a look at our other scripts for Qbox, QBCore, ESX and standalone servers at **[shop.zxcaotic.com](https://shop.zxcaotic.com)**.

| [![zxc Sketchbook](docs/shop-sketchbook.webp)](https://shop.zxcaotic.com/package/zxc-sketchbook/) | [![zxc Skate](docs/shop-skate.webp)](https://shop.zxcaotic.com/package/zxc-skate/) | [![zxc Paper Plane](docs/shop-paperplane.webp)](https://shop.zxcaotic.com/package/zxc-paperplane/) |
|:---:|:---:|:---:|
| **[zxc Sketchbook](https://shop.zxcaotic.com/package/zxc-sketchbook/)**<br>A sketchbook your character really holds | **[zxc Skate](https://shop.zxcaotic.com/package/zxc-skate/)**<br>Real flips, grabs and grinds on the map you already have | **[zxc Paper Plane](https://shop.zxcaotic.com/package/zxc-paperplane/)**<br>Write a note, fold it, throw it. Somebody will find it |

Help, ideas and news: [Discord](https://discord.gg/ZMy7gmz38y)
