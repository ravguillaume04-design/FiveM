fx_version 'cerulean'
game 'gta5'

name        'AutoFarm'
description 'Script autofarm blé → donuts avec menu NUI'
version     '1.1.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}

client_scripts {
    'client/main.lua',
    'client/movement.lua',
    'client/vehicle.lua',
    'client/farm.lua',
    'client/ui.lua',
    'client/menu.lua',
}
