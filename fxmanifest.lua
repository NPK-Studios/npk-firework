fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'NPKStudios [www.npkstudios.pl]'
description 'Usable firework items'

dependencies {
    'npk-bridge',
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@npk-bridge/imports.lua',
    'shared/config.lua',
}

client_scripts {
    'modules/**/client.lua',
}

server_scripts {
    'modules/**/server.lua',
}

ui_page 'web/index.html'

files {
    'locales/*.json',
    'web/index.html',
    'web/text.html',
    'web/fonts/*.ttf',
    'web/sounds/*.ogg',
    'stream/npk_newyear.ytyp',
}

data_file 'DLC_ITYP_REQUEST' 'stream/npk_newyear.ytyp'

escrow_ignore {
    'shared/config.lua',
}
