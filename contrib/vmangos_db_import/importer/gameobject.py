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
    next_entry_guid = (next_go_row[0] or 0) + 1
    
    print("  cleaning gameobject templates...")
    clean_templates_check_vmangos()
    print("  gameobject templates cleaned")
    print("  cleaning gameobject entries...")
    clean_entries_check_vmangos()
    print("  gameobject entries cleaned")
    print("  importing gameobject templates...")
    import_templates_vmangos()
    print("  importing gameobject entries...")
    import_entries_vmangos()
    update_instance_info()
    print("  gameobjects done")

    
def clean_templates_check_vmangos():
    db.tri_world.chunk_raw(
        "SELECT entry, type, displayId, name FROM gameobject_template LIMIT %s OFFSET %s",
        500,
        _handle_clean_template_row
    )

def _handle_clean_template_row(row):
    dest_obj_query = ("SELECT entry, type, displayId, name FROM gameobject_template "
                    "WHERE entry = %s "
                    "ORDER BY patch DESC LIMIT 1")
    
    delete_src_obj_entity_queries = [
        ("DELETE FROM gameobject_addon WHERE guid = %s"),
        ("DELETE FROM game_event_gameobject WHERE guid = %s"),
        ("DELETE FROM game_event_gameobject_quest WHERE id = %s"),
        ("DELETE FROM gameobject WHERE guid = %s"),
    ]
    
    delete_src_queries = [
        # Quest relations handled by quest.py import_quest_relations()
        # ("DELETE FROM gameobject_questender WHERE id = %s"),
        # ("DELETE FROM gameobject_queststarter WHERE id = %s"),
        ("DELETE FROM gameobject_questitem WHERE GameObjectEntry = %s"),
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
    vm_rows = db.vm_world.select_chunked(
        db.SelectQuery("gameobject_template").order_by("entry ASC, patch ASC"),
        250
    )
    
    for vm_row in vm_rows:
        existing_row = db.tri_world.select_one(
            db.SelectQuery("gameobject_template").select("entry, type, displayid, name").where("entry", "=", vm_row['entry'])
        )
        
        _upsert_gameobject_template(vm_row, existing_row)
    

def import_entries_vmangos():
    db.tri_world.execute_raw("DELETE FROM game_event_gameobject")
    
    #TODO delete gameobject addon too?
    
    count = 0
    db.vm_world.chunk_raw(
        "SELECT guid, id, map, position_x, position_y, position_z FROM gameobject WHERE patch_max = 10 LIMIT %s OFFSET %s",
        500,
        lambda row: _handle_import_entry_row_counted(row)
    )

_go_import_count = 0

def _handle_import_entry_row_counted(row):
    global _go_import_count
    result = _handle_import_entry_row(row)
    _go_import_count += 1
    if _go_import_count % 2000 == 0:
        print("  gameobjects: {}/56000".format(_go_import_count))
    return result

def _handle_import_entry_row(row):
    global imported_entry_guids
    
    ignorable = entry_bg_ignorable(row[1], row[2])
    
    if ignorable:
        return 0
    
    exact_match = db.tri_world.get_row_raw("SELECT guid, id FROM gameobject WHERE guid = %s AND id = %s", (row[0], row[1],))
    if exact_match != None:
        _upsert_gameobject_entry(row[0], exact_match[0])
        return 0
    
    diff_sizes = [5, 10, 15, 20, 35, 50, 100]
    for diff in diff_sizes:  
        dest_go_query = ("SELECT guid, id, map, position_x, position_y, position_z FROM gameobject "
                        "WHERE id = %s "
                        "AND position_x BETWEEN %s AND %s "
                        "AND position_y BETWEEN %s AND %s "
                        "AND map = %s")
        
        matches = db.tri_world.get_rows_raw(dest_go_query, (
                                row[1],
                                row[3] - diff,
                                row[3] + diff,
                                row[4] - diff,
                                row[4] + diff,
                                row[2],
                                )) 
        
        for match in matches:
            if match[0] in imported_entry_guids:
                matches.remove(match)
        
        matches_len = len(matches)
        if(matches_len == 1):
            _upsert_gameobject_entry(row[0], matches[0][0])
            return 0
        elif(matches_len > 1):
            nearest_match = matches[0]
            nearest_abs = abs(matches[0][3] - row[3]) + abs(matches[0][4] - row[4])

            for near_match in matches:
                next_abs = abs(near_match[3] - row[3]) + abs(near_match[4] - row[4])
                if(next_abs < nearest_abs):
                    nearest_match = near_match
                    nearest_abs = next_abs
            
            _upsert_gameobject_entry(row[0], nearest_match[0])  
            return 0
        
    guid_missing = db.tri_world.get_row_raw("SELECT guid, id FROM creature WHERE guid = %s", (row[0],))
    if guid_missing == None:
        _upsert_gameobject_entry(row[0], 0 - row[0])
        return 0
    
    _upsert_gameobject_entry(row[0])
    return 0 

def _upsert_gameobject_template(vm_got, tri_got = None) :  
        
    if tri_got != None:
        #confirm safe type conversions
        safe = vm_got['type'] == tri_got['type'] or \
            (vm_got['type'] == 3 and tri_got['type'] == 50)   # gather_node -> chest
        
        if safe == False:
            return  #TODO when importer is fully implemented this can be removed.
        
    
    go_upsert = db.UpsertQuery("gameobject_template").values({
        'type': vm_got['type'],
        'displayId': vm_got['displayId'],
        'name': vm_got['name'],
        'size': vm_got['size'],
        'ContentTuningId': 0,
        'VerifiedBuild': constants.TargetBuild
    })
    
    # manually fixing data attributes!
    #ensure max >+ min.
    if vm_got['type'] == 3: # chest
        vm_got['data5'] = max(vm_got['data4'], vm_got['data5']) 
    elif vm_got['type'] == 25: # fishing hole
        vm_got['data3'] =  max(vm_got['data2'], vm_got['data3'])  
    
    for i in range(0, 23 + 1):
        go_upsert.values({
            'Data'+str(i): uint32_to_int32(vm_got['data'+str(i)])
        })
    
    #TODO handle additional data fields.
    
    if tri_got == None:
        go_upsert.values({
            'entry': vm_got['entry']
        })
    else:
        go_upsert.where('entry', "=", vm_got['entry'])
    
    db.tri_world.upsert(go_upsert)
        
    existing_addon = db.tri_world.select_one(
        db.SelectQuery("gameobject_template_addon").where("entry", "=", vm_got['entry'])
    )
    
    addon_upsert = db.UpsertQuery("gameobject_template_addon").values({
        'faction': vm_got['faction'],
        'flags': vm_got['flags'],
        'mingold': vm_got['mingold'],
        'maxgold': vm_got['maxgold'],
        #artkits?
    })
    
    if existing_addon == None:
        addon_upsert.values({
            'entry': vm_got['entry']
        })
    else:
        addon_upsert.where('entry', "=", vm_got['entry'])
        
    db.tri_world.upsert(addon_upsert)
    

    
def _upsert_gameobject_entry(vm_go_guid, tri_go_guid = None):
    global next_entry_guid
    
    #TODO UPDATE
    
    vm_row = db.vm_world.select_one(
        db.SelectQuery("gameobject").where("guid", "=", vm_go_guid).order_by("patch_max DESC")
    )
    
    if vm_row == None:
        return
    
    if tri_go_guid == None:
        tri_go_guid = next_entry_guid
        next_entry_guid += 1
        db.tri_world.execute_raw("INSERT IGNORE INTO gameobject (guid, id) VALUES (%s, %s)", (tri_go_guid, vm_row['id'],))
    elif tri_go_guid < 0:
        tri_go_guid = abs(tri_go_guid)
        db.tri_world.execute_raw("INSERT IGNORE INTO creature (guid, id) VALUES (%s, %s)", (tri_go_guid, vm_row['id'],))
    
    #TODO check all fields used
    
    go_upsert = db.UpsertQuery("gameobject").values({
        'id': vm_row['id'],
        'map': vm_row['map'],
        #zonieId
        #areaId
        'spawnDifficulties': '0',
        #phaseUseFlags
        'PhaseId': 0, #TODO check.
        #...
        'position_x': vm_row['position_x'],
        'position_y': vm_row['position_y'],
        'position_z': vm_row['position_z'],
        'orientation': vm_row['orientation'],
        'rotation0': vm_row['rotation0'],
        'rotation1': vm_row['rotation1'],
        'rotation2': vm_row['rotation2'],
        'rotation3': vm_row['rotation3'],
        'spawntimesecs': vm_row['spawntimesecsmin'],
        'animprogress': vm_row['animprogress'],
        'state': vm_row['state'],
        'VerifiedBuild': constants.TargetBuild
    })
    
    global imported_entry_guids
    imported_entry_guids.append(tri_go_guid)
    
    go_upsert.where("guid", "=", tri_go_guid)  
    db.tri_world.upsert(go_upsert)
    
    #TODO gameobject_addon

    # check if is an event go
    vm_event_row = db.vm_world.select_one(
        db.SelectQuery("game_event_gameobject").where('guid', "=", vm_go_guid)
    )
    
    if vm_event_row:
        existing_event_row = db.tri_world.select_one(
            db.SelectQuery("game_event_gameobject").where('guid', "=", tri_go_guid)
        )
        
        event_entry = vm_event_row['event']
        # TC eventEntry is smallint (-32768 to 32767), skip if out of range
        if existing_event_row == None and -32768 <= event_entry <= 32767:
            db.tri_world.upsert(
                db.UpsertQuery("game_event_gameobject").values({
                    'eventEntry': event_entry,
                    'guid': tri_go_guid
                })
            )
    
        
def remove_duplicate_entries():    
    # duplicates got in at some point :(
    db.tri_world.chunk_raw(
        "SELECT guid, id, map, position_x, position_y, position_z, PhaseId FROM gameobject WHERE id IN (174626) LIMIT %s OFFSET %s",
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