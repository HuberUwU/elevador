fx_version 'cerulean'
lua54 'yes'
game "gta5"

author 'Huber'
description 'Elevator Script'
version '1.0.0'

client_scripts {
    'client/config.lua', 'locales/**/*.*', 'src/rageui.lua',
    'src/rageui_nui.lua', 'client/classes/*.*', 'client/main.lua'
}

ui_page 'src/web/dist/index.html'

files {'src/web/dist/**/*'}

escrow_ignore {
    'client/classes/*.*',
    'client/*.lua',
    'locales/*.lua',
    'src/web/dist/**/*',
}