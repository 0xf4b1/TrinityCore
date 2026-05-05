#!/usr/bin/python3

import constants
import database as db

next_entry_guid = 750000
imported_entry_guids = []

def uint32_to_int32(uint32_value):
    if uint32_value <= 2147483647:
        return uint32_value
    else:
        return uint32_value - 4294967296

def Import():
    global next_entry_guid
    next_go_row = db.tri_world.get_row_raw("SELECT MAX(guid) FROM gameobject")
    if next_go_row[0] is not None:
        next_entry_guid = next_go_row[0] + 1
    
    # clean_templates_check_vmangos()
    # clean_entries_check_vmangos()
    import_templates_vmangos()
    import_entries_vmangos()
    #remove_duplicate_entries()
    update_instance_info()

    
def clean_templates_check_vmangos():
    db.tri_world.chunk_raw(
        "SELECT entry, type, displayId, name FROM gameobject_template LIMIT %s OFFSET %s",
        500,
        _handle_clean_template_row
    )

def _handle_clean_template_row(row):
    dest_obj_query = ("SELECT entry, type, displayId, name FROM gameobject_template "
                    "WHERE entry = %s LIMIT 1")
    
    delete_src_obj_entity_queries = [
        ("DELETE FROM gameobject_addon WHERE guid = %s"),
        ("DELETE FROM game_event_gameobject WHERE guid = %s"),
        ("DELETE FROM game_event_gameobject_quest WHERE id = %s"),
        ("DELETE FROM gameobject WHERE guid = %s"),
    ]
    
    delete_src_queries = [
        ("DELETE FROM gameobject_questender WHERE id = %s"),
        ("DELETE FROM gameobject_questitem WHERE GameObjectEntry = %s"),
        ("DELETE FROM gameobject_queststarter WHERE id = %s"),
        ("DELETE FROM gameobject_loot_template WHERE entry = %s"),
        ("DELETE FROM gameobject_template_locale WHERE entry = %s"),
        ("DELETE FROM gameobject_template_addon WHERE entry = %s"),
        ("DELETE FROM gameobject_template WHERE entry = %s")
    ]
    
    match = db.vm_world.get_rows_raw(dest_obj_query, (row[0],))
            
    if len(match) == 0:
        entities = db.tri_world.get_rows_raw("SELECT guid FROM gameobject WHERE id = %s", (row[0],))
        for entity in entities:
            db.tri_world.execute_many_raw(delete_src_obj_entity_queries, (entity[0],))
            
        db.tri_world.execute_many_raw(delete_src_queries, (row[0],))
        return -1

    return 0

def entry_bg_ignorable(entry_id, map_id):
    # ignore entries in bg's, TC spawns them differently to vm.
    return (map_id in constants.BgMaps) and (entry_id not in [2413, 112192]) 

def clean_entries_check_vmangos():
    db.tri_world.chunk_raw(
        "SELECT guid, id, map, position_x, position_y, position_z FROM gameobject LIMIT %s OFFSET %s",
        500,
        _handle_clean_entry_row
    )
    
def _handle_clean_entry_row(row):

    delete_src_obj_entity_queries = [
        ("DELETE FROM gameobject_addon WHERE guid = %s"),
        ("DELETE FROM game_event_gameobject WHERE guid = %s"),
        ("DELETE FROM game_event_gameobject_quest WHERE id = %s"),
        ("DELETE FROM gameobject WHERE guid = %s"),
    ]
    
    match = db.vm_world.select_one(
        db.SelectQuery("gameobject").where(
            db.GroupCondition("AND").condition(
                'id', '=', row[1]
            ).condition(
                'map', '=', row[2]
            ).condition(
                'position_x', 'BETWEEN', [row[3] - 0.01, row[3] + 0.01]
            ).condition(
                'position_y', 'BETWEEN', [row[4] - 0.01, row[4] + 0.01]
            ).condition(
                'position_z', 'BETWEEN', [row[5] - 0.01, row[5] + 0.01]
            )
        )
    )
    
    ignorable = entry_bg_ignorable(row[1], row[2])

    if match == None or ignorable:
        db.tri_world.execute_many_raw(delete_src_obj_entity_queries, (row[0],))
        return -1
    
    return 0
        
def import_templates_vmangos():
    db.vm_world.chunk(
        db.SelectQuery("gameobject_template"),
        500,
        lambda vm_row: _upsert_gameobject_template(vm_row)
    )
    

def import_entries_vmangos():
    db.tri_world.execute_raw("DELETE FROM game_event_gameobject")
    
    db.vm_world.chunk(
        db.SelectQuery("gameobject"),
        500,
        lambda vm_row: _upsert_gameobject_entry(vm_row.get('guid') or vm_row.get('Guid'))
    )

def _upsert_gameobject_template(vm_got, tri_got = None) :  
    vm_type = vm_got.get('type') or vm_got.get('Type') or 0
    vm_displayId = vm_got.get('displayId') or vm_got.get('DisplayId') or vm_got.get('displayid') or 0
    vm_name = vm_got.get('name') or vm_got.get('Name') or "Unknown"
    vm_size = vm_got.get('size') or vm_got.get('Size') or 1.0
    vm_entry = vm_got.get('entry') or vm_got.get('Entry') or 0
        
    if tri_got != None:
        #confirm safe type conversions
        safe = vm_type == tri_got['type'] or \
            (vm_type == 3 and tri_got['type'] == 50)   # gather_node -> chest
        
        if safe == False:
            return  #TODO when importer is fully implemented this can be removed.
        
    
    go_upsert = db.UpsertQuery("gameobject_template").values({
        'type': vm_type,
        'displayId': vm_displayId,
        'name': vm_name,
        'size': vm_size,
        'ContentTuningId': 0,
        'VerifiedBuild': constants.TargetBuild
    })
    
    # manually fixing data attributes!
    #ensure max >+ min.
    if vm_type == 3: # chest
        data4 = vm_got.get('data4') or vm_got.get('Data4') or 0
        data5 = vm_got.get('data5') or vm_got.get('Data5') or 0
        vm_got['data5'] = max(data4, data5) 
    elif vm_type == 25: # fishing hole
        data2 = vm_got.get('data2') or vm_got.get('Data2') or 0
        data3 = vm_got.get('data3') or vm_got.get('Data3') or 0
        vm_got['data3'] =  max(data2, data3)  
    
    for i in range(0, 23 + 1):
        data_val = vm_got.get('data'+str(i)) or vm_got.get('Data'+str(i)) or 0
        go_upsert.values({
            'Data'+str(i): uint32_to_int32(data_val)
        })
    
    #TODO handle additional data fields.
    
    if tri_got == None:
        go_upsert.values({
            'entry': vm_entry
        })
    else:
        go_upsert.where('entry', "=", vm_entry)
    
    db.tri_world.upsert(go_upsert)
        
    existing_addon = db.tri_world.select_one(
        db.SelectQuery("gameobject_template_addon").where("entry", "=", vm_got['entry'])
    )
    
    addon_upsert = db.UpsertQuery("gameobject_template_addon").values({
        'faction': vm_got.get('faction') or vm_got.get('Faction') or 0,
        'flags': vm_got.get('flags') or vm_got.get('Flags') or 0,
        'mingold': vm_got.get('mingold') or vm_got.get('MinGold') or 0,
        'maxgold': vm_got.get('maxgold') or vm_got.get('MaxGold') or 0,
        #artkits?
    })
    
    if existing_addon == None:
        addon_upsert.values({
            'entry': vm_entry
        })
    else:
        addon_upsert.where('entry', "=", vm_entry)
        
    db.tri_world.upsert(addon_upsert)
    

    
def _upsert_gameobject_entry(vm_go_guid, tri_go_guid = None):
    global next_entry_guid
    
    vm_row = db.vm_world.select_one(
        db.SelectQuery("gameobject").where("guid", "=", vm_go_guid)
    )
    
    if vm_row == None:
        return
    
    vm_id = int(vm_row.get('id') or vm_row.get('Id') or 0)
    vm_map = int(vm_row.get('map') or vm_row.get('Map') or 0)
    vm_pos_x = vm_row.get('position_x') or vm_row.get('PositionX') or 0.0
    vm_pos_y = vm_row.get('position_y') or vm_row.get('PositionY') or 0.0
    vm_pos_z = vm_row.get('position_z') or vm_row.get('PositionZ') or 0.0
    vm_orientation = vm_row.get('orientation') or vm_row.get('Orientation') or 0.0
    vm_rotation0 = vm_row.get('rotation0') or vm_row.get('Rotation0') or 0.0
    vm_rotation1 = vm_row.get('rotation1') or vm_row.get('Rotation1') or 0.0
    vm_rotation2 = vm_row.get('rotation2') or vm_row.get('Rotation2') or 0.0
    vm_rotation3 = vm_row.get('rotation3') or vm_row.get('Rotation3') or 0.0
    vm_spawntimesecs = vm_row.get('spawntimesecsmin') or vm_row.get('SpawnTimeSecsMin') or 300
    vm_animprogress = vm_row.get('animprogress') or vm_row.get('AnimProgress') or 0
    vm_state = vm_row.get('state') or vm_row.get('State') or 0

    if tri_go_guid == None:
        tri_go_guid = int(next_entry_guid)
        next_entry_guid += 1
        db.tri_world.execute_raw("INSERT INTO gameobject (guid, id) VALUES (%s, %s)", (tri_go_guid, vm_id,))
    elif tri_go_guid < 0:
        tri_go_guid = int(abs(tri_go_guid))
        db.tri_world.execute_raw("INSERT INTO gameobject (guid, id) VALUES (%s, %s)", (tri_go_guid, vm_id,))
    
    go_upsert = db.UpsertQuery("gameobject").values({
        'id': vm_id,
        'map': vm_map,
        'spawnDifficulties': '0',
        'PhaseId': 0,
        'position_x': vm_pos_x,
        'position_y': vm_pos_y,
        'position_z': vm_pos_z,
        'orientation': vm_orientation,
        'rotation0': vm_rotation0,
        'rotation1': vm_rotation1,
        'rotation2': vm_rotation2,
        'rotation3': vm_rotation3,
        'spawntimesecs': vm_spawntimesecs,
        'animprogress': vm_animprogress,
        'state': vm_state,
        'VerifiedBuild': constants.TargetBuild
    })
    
    global imported_entry_guids
    imported_entry_guids.append(tri_go_guid)
    
    go_upsert.where("guid", "=", tri_go_guid)  
    db.tri_world.upsert(go_upsert)
    
    vm_event_row = db.vm_world.select_one(
        db.SelectQuery("game_event_gameobject").where('guid', "=", vm_go_guid)
    )
    
    if vm_event_row:
        vm_event = vm_event_row.get('event') or vm_event_row.get('eventEntry') or 0
        try:
            vm_event = int(vm_event)
        except:
            vm_event = 0
            
        if vm_event >= -128 and vm_event <= 127:
            db.tri_world.upsert(
                db.UpsertQuery("game_event_gameobject").values({
                    'eventEntry': vm_event,
                    'guid': tri_go_guid
                })
            )
        else:
            print(f"Skipping out-of-range eventEntry {vm_event} for GO guid {tri_go_guid}")
    
        
def remove_duplicate_entries():    
    # duplicates got in at some point :(
    db.tri_world.chunk_raw(
        "SELECT guid, id, map, position_x, position_y, position_z, phaseId FROM gameobject WHERE id IN (174626) LIMIT %s OFFSET %s",
        500,
        _handle_clean_duplicate_entry_row
    )

def _handle_clean_duplicate_entry_row(row):    
    duplicates = db.tri_world.get_rows_raw((
        "SELECT guid, id, map, position_x, position_y, position_z FROM gameobject "
        "WHERE id = %s AND map = %s AND abs(position_x - %s) < 0.001 AND abs(position_y - %s) < 0.001 AND abs(position_z - %s) < 0.001 AND PhaseId = %s ORDER BY guid DESC"
        ),
        (row[1], row[2], row[3], row[4], row[5], row[6],)) 
    
    vm_matches = db.vm_world.get_rows_raw((
        "SELECT guid, id, map, position_x, position_y, position_z FROM gameobject "
        "WHERE id = %s AND map = %s AND abs(position_x - %s) < 0.001 AND abs(position_y - %s) < 0.001 AND abs(position_z - %s) < 0.001"
        ),
        (row[1], row[2], row[3], row[4], row[5],))
    
    vm_guids = []
    for vm in vm_matches:
        vm_guids.append(vm[0])
    
    to_remove_dups = []
    while(len(duplicates) > len(vm_matches)):
        for dup in duplicates:
            if dup[0] not in vm_guids:
                to_remove_dups.append(duplicates.pop(0)[0])
                continue    
    
    for dup_guid in to_remove_dups:
        db.tri_world.execute_raw("DELETE FROM gameobject WHERE guid = %s", (dup_guid,))
                
    return 0 - len(to_remove_dups)

def update_instance_info():
    for instance_id in constants.NormalMaps:
        db.tri_world.upsert(
            db.UpsertQuery("gameobject").values({
                'spawnDifficulties': "0",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )
        
    for instance_id in constants.DungeonMaps:
        db.tri_world.upsert(
            db.UpsertQuery("gameobject").values({
                'spawnDifficulties': "1",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )

    for instance_id in constants.Raid20Maps:
        db.tri_world.upsert(
            db.UpsertQuery("gameobject").values({
                'spawnDifficulties': "148",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )
        
    for instance_id in constants.Raid40Maps:
        db.tri_world.upsert(
            db.UpsertQuery("gameobject").values({
                'spawnDifficulties': "9",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )