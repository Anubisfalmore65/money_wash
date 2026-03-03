fx_version 'cerulean'
game 'gta5'

author 'anubis'
description 'extended labs'
version '1.0.0'

this_is_a_map 'yes'

shared_script 'config.lua'

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

files {
    'stream/**'
}

data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'