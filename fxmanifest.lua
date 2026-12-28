fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'zxc_splash'
author 'zxcaotic'
description 'A car that passes fast on a wet road throws a wall of water over everybody at the kerb'
version '1.0.0'

shared_scripts {
    'config.lua',
    'shared/locale.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/kit.lua',
    'client/water.lua',
    'client/react.lua',
    'client/drive.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
    'server/version.lua',
}

ui_page 'web/index.html'

files {
    'locales/*.json',
    'web/index.html',
    'web/style.css',
    'web/js/*.js',
    'web/sounds/*.ogg',
}

dependencies {
    '/onesync',
    '/server:7290',
}
