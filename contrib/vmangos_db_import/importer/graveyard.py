#!/usr/bin/python3

import constants
import database as db
import json

def Import():
    f = open('WorldSafeLocs.json')
    # data doesnt exist in client any more 
    # get a data from a JSON export from the old DBC
    world_safe_locs = json.load(f)
    
    # update safe locs
    for wsl in world_safe_locs:
        if wsl['Continent'] <= constants.MaxMapId:
            upsert_query = db.UpsertQuery("world_safe_locs").values({
                "ID": wsl['ID'],
                "MapID": wsl['Continent'],
                "LocX": wsl['LocX'],
                "LocY": wsl['LocY'],
                "LocZ": wsl['LocZ'],
                "Facing": 0,
                "Comment": wsl['AreaName_Lang_enUS']
            })
            db.tri_world.upsert(upsert_query)
    
    # update graveyards
    vm_graveyards = db.vm_world.select_all(
        db.SelectQuery("game_graveyard_zone")
    )
    
    for vm_gy in vm_graveyards:
        match_wsl = None
        for wsl in world_safe_locs:
            if wsl['ID'] == vm_gy['id']:
                match_wsl = wsl
                break

        if match_wsl != None and match_wsl['Continent'] <= constants.MaxMapId:
            upsert_query = db.UpsertQuery("graveyard_zone").values({
                'ID': vm_gy['id'],
                'GhostZone': vm_gy.get('ghost_zone') or vm_gy.get('ghost_loc') or 0,
                'Faction': vm_gy['faction'],
                'Comment': match_wsl['AreaName_Lang_enUS']
            })
            db.tri_world.upsert(upsert_query)
    
    f.close()