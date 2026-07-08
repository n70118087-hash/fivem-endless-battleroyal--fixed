fx_version 'cerulean'
game 'gta5'

author 'Bila'
description 'Battle Royale Cayo Perico'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/locales.lua'
}

client_scripts {
    'client/editable_client.lua',
    'client/client.lua'
}

server_scripts {
server_script 'server/sv_utils.lua'
    'server/editable_server.lua',
    'server/server.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory'
}