#!/usr/bin/python3

import constants
import database as db

next_entry_guid = 333000
pool_entry_offset = 1000000

imported_entry_guids = {}
cleaned_entry_guids = []

def Import():
    global next_entry_guid
    next_creature_row = db.tri_world.get_row_raw("SELECT MAX(guid) FROM creature")
    next_entry_guid = (next_creature_row[0] or 100000) + 1
    
    clean_templates_check_vmangos()
    clean_entries_check_vmangos()
    import_templates_vmangos()
    db.CommitAll()
    import_entries_vmangos()
    update_instance_info()



def clean_templates_check_vmangos():    
    db.tri_world.chunk_raw(
        "SELECT entry, name FROM creature_template LIMIT %s OFFSET %s",
        500,
        _handle_clean_template_row
    )

def _handle_clean_template_row(row):
    
    dest_creature_query = ("SELECT Entry, Name FROM creature_template "
                    "WHERE Entry = %s LIMIT 1")
    
    delete_src_creature_entity_queries = [
        ("DELETE FROM creature_addon WHERE guid = %s"),
        ("DELETE FROM creature_formations WHERE leaderGUID = %s"),
        ("DELETE FROM creature_formations WHERE memberGUID = %s"),
        ("DELETE FROM creature WHERE guid = %s"),
    ]
    
    delete_src_queries = [
        ("DELETE FROM creature_equip_template WHERE CreatureID = %s"),
        ("DELETE FROM creature_loot_template WHERE Entry = %s"),
        ("DELETE FROM creature_onkill_reputation WHERE creature_id = %s"),
        ("DELETE FROM creature_questender WHERE id = %s"),
        ("DELETE FROM creature_questitem WHERE CreatureEntry = %s"),
        ("DELETE FROM creature_queststarter WHERE id = %s"),
        ("DELETE FROM creature_template_addon WHERE entry = %s"),
        ("DELETE FROM creature_template_locale WHERE entry = %s"),
        ("DELETE FROM creature_template_model WHERE CreatureID = %s"),
        ("DELETE FROM creature_template_movement WHERE CreatureId = %s"),
        ("DELETE FROM creature_template_resistance WHERE CreatureID = %s"),
        ("DELETE FROM creature_template_scaling WHERE Entry = %s"),
        ("DELETE FROM creature_template_spell WHERE CreatureID = %s"),
        ("DELETE FROM creature_text WHERE CreatureID = %s"),
        ("DELETE FROM creature_text_locale WHERE CreatureID = %s"),
        ("DELETE FROM creature_template WHERE entry = %s"),
    ]
    
    match = db.vm_world.get_rows_raw(dest_creature_query, (row[0],))
    
    if len(match) == 0:
        entities = db.tri_world.get_rows_raw("SELECT guid FROM creature WHERE id = %s", (row[0],))
        
        for entity in entities:
            db.tri_world.execute_many_raw(delete_src_creature_entity_queries, (entity[0],))      
                
        db.tri_world.execute_many_raw(delete_src_queries, (row[0],))
            
        return -1
    
    return 0

def clean_entries_check_vmangos(): 
    db.tri_world.chunk_raw(
        "SELECT guid, id, map, position_x, position_y, position_z FROM creature ORDER BY guid ASC LIMIT %s OFFSET %s",
        500,
        _handle_clean_entry_row
    )    
   
def _handle_clean_entry_row(row):
    
    delete_src_obj_creature_queries = [
        ("DELETE FROM creature_addon WHERE guid = %s"),
        ("DELETE FROM creature_formations WHERE leaderGUID = %s"),
        ("DELETE FROM creature_formations WHERE memberGUID = %s"),
        ("DELETE FROM creature WHERE guid = %s"),
    ]
    
    matches = db.vm_world.select_all(
        db.SelectQuery("creature").where(
            db.GroupCondition("AND").condition(
                db.GroupCondition('OR').condition(
                    'id', '=', row[1]
                )
            ).condition(
                'map', '=', row[2]
            ).condition(
                'position_x', 'BETWEEN', [row[3] - 0.001, row[3] + 0.001]
            ).condition(
                'position_y', 'BETWEEN', [row[4] - 0.001, row[4] + 0.001]
            ).condition(
                'position_z', 'BETWEEN', [row[5] - 0.001, row[5] + 0.001]
            )
        )
    )
    
    global cleaned_entry_guids
    
    for match in matches:
        if match['guid'] in cleaned_entry_guids:
            matches.remove(match)
    
    if len(matches) == 0:
        db.tri_world.execute_many_raw(delete_src_obj_creature_queries, (row[0],))                
        return -1
    else:
        cleaned_entry_guids.append(matches[0]['guid'])
    
    return 0
     
def import_templates_vmangos():
    vm_rows = db.vm_world.select_chunked(
        db.SelectQuery("creature_template"),
        500
    )
    
    count = 0
    for vm_row in vm_rows:
        existing_row = db.tri_world.select_one(
            db.SelectQuery("creature_template").select("entry, name").where("entry", "=", vm_row['Entry'])
        )
        _upsert_creature_template(vm_row, existing_row)
        count += 1
        if count % 100 == 0:
            print(f"DEBUG: Processed {count} templates...")
                    

def import_entries_vmangos():
    global pool_entry_offset
    global imported_entry_guids
    
    db.tri_world.execute_raw("DELETE FROM game_event_creature")
    db.tri_world.execute_raw("DELETE FROM creature_equip_template") # TODO more intelligent method of loading/resetting equipment.
    
    # strict (attempt exact matches first time.)
    vm_entries = db.vm_world.select_chunked(
        db.SelectQuery("creature").select(
            'guid, id, map, position_x, position_y, position_z'
            ),
        250
    )
        
    count = 0
    for vm_entry in vm_entries:
        _handle_import_entry_row(vm_entry, vm_entry['id'], -1)
        count += 1
        if count % 1000 == 0:
            db.CommitAll()
            print(f"DEBUG: Committed {count} creature entries...")
    
    # complete (Skipping second pass as we are importing into an empty table)
    # vm_entries = db.vm_world.select_chunked(
    #     db.SelectQuery("creature").select(
    #         'guid, id, map, position_x, position_y, position_z'
    #         ),
    #     250
    # )
    
    # for vm_entry in vm_entries:
    #     _handle_import_entry_row(vm_entry, vm_entry['id'], 100)
                
    
    import_creature_models()

def _handle_import_entry_row(row, id, diff):
    global imported_entry_guids
        
    exact_match = db.tri_world.get_row_raw("SELECT guid, id FROM creature WHERE guid = %s AND id = %s", (row['guid'], id,))
    if exact_match != None:
        return _upsert_creature_entry(row['guid'], id)
    
    guid_missing = db.tri_world.get_row_raw("SELECT guid, id FROM creature WHERE guid = %s", (row['guid'],))
    if guid_missing == None:
        return _upsert_creature_entry(row['guid'], id)
    
    if diff == -1:
        return None
    
    cond = db.GroupCondition('AND').condition(
        'id', '=', id
    ).condition(
        'map', '=', row['map']
    ).condition(
        'position_x', 'BETWEEN', [ row['position_x'] - diff, row['position_x'] + diff]
    ).condition(
        'position_y', 'BETWEEN', [ row['position_y'] - diff, row['position_y'] + diff]
    )
    
    matches = db.tri_world.select_all(
        db.SelectQuery("creature").select('guid, id, map, position_x, position_y, position_z').where(cond)
    )

    for match in matches:
        if match['guid'] in imported_entry_guids:
            matches.remove(match)
        
    if(len(matches) > 0):
        nearest_match = matches[0]
        nearest_abs = abs(float(nearest_match['position_x']) - float(row['position_x'])) + abs(float(nearest_match['position_y']) - float(row['position_y']))

        for near_match in matches:
            next_abs = abs(float(near_match['position_x']) - float(row['position_x'])) + abs(float(near_match['position_y']) - float(row['position_y']))
            if(next_abs < nearest_abs):
                nearest_match = near_match
                nearest_abs = next_abs
    
        return _upsert_creature_entry(row['guid'], id)  
    
    return _upsert_creature_entry(row['guid'], id)

def update_instance_info():
    for instance_id in constants.NormalMaps:
        db.tri_world.upsert(
            db.UpsertQuery("creature").values({
                'spawnDifficulties': "0",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )
        
    for instance_id in constants.DungeonMaps:
        db.tri_world.upsert(
            db.UpsertQuery("creature").values({
                'spawnDifficulties': "1",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )
        
    for instance_id in constants.Raid20Maps:
        db.tri_world.upsert(
            db.UpsertQuery("creature").values({
                'spawnDifficulties': "148",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )

    for instance_id in constants.Raid40Maps:
        db.tri_world.upsert(
            db.UpsertQuery("creature").values({
                'spawnDifficulties': "9",
                "VerifiedBuild": constants.TargetBuild
            }).where("map", "=", instance_id)
        )
    

def _upsert_creature_template(vm_row, tri_row = None) :
    
    #TODO check missing fields, both TC and Vmangos.
    
    type_flags = 0  #TODO check all flags.

    if vm_row['StaticFlags1'] & 0x00000010:
        type_flags = type_flags | 0x00000001       #CREATURE_TYPE_FLAG_TAMEABLE
    
    if vm_row['StaticFlags1'] & 0x00200000:
        type_flags = type_flags | 0x00000002       #CREATURE_TYPE_FLAG_VISIBLE_TO_GHOSTS
        
    if vm_row['StaticFlags1'] & 0x00010000:
        type_flags = type_flags | 0x00000004       #CREATURE_STATIC_FLAG_RAID_BOSS_MOB
        
    if vm_row['StaticFlags1'] & 0x00800000: 
        type_flags = type_flags | 0x00000008       #CREATURE_TYPE_FLAG_DO_NOT_PLAY_WOUND_ANIM
        
    if vm_row['StaticFlags1'] & 0x01000000: 
        type_flags = type_flags | 0x00000010       #CREATURE_TYPE_FLAG_NO_FACTION_TOOLTIP
        
    if vm_row['StaticFlags1'] & 0x40000000: 
        type_flags = type_flags | 0x00000020       #CREATURE_TYPE_FLAG_MORE_AUDIBLE
    
    if vm_row['GossipMenuId'] > 0:
        type_flags = type_flags | 0x08000000       #force gossip
        
    
    creature_template_upsert = db.UpsertQuery("creature_template").values({
        'difficulty_entry_1': 0,
        'difficulty_entry_2': 0,
        'difficulty_entry_3': 0,
        'KillCredit1': 0,
        'KillCredit2': 0,
        'name': vm_row['Name'],
        'femaleName': None,
        'subname': vm_row.get('SubName'),
        'TitleAlt': None,
        'IconName': None,
        'gossip_menu_id': vm_row['GossipMenuId'],
        'minlevel': vm_row['MinLevel'],
        'maxlevel': vm_row['MaxLevel'],
        'HealthScalingExpansion': 0,
        'RequiredExpansion': 0,
        'VignetteID': 0,
        'faction': vm_row['Faction'],
        'npcflag': constants.ConvertNPCFlags(vm_row['NpcFlags']),
        'speed_walk': vm_row['SpeedWalk'],
        'speed_run': vm_row['SpeedRun'],
        'rank': vm_row['Rank'],
        'dmgschool': vm_row['DamageSchool'],
        'BaseAttackTime': vm_row['MeleeBaseAttackTime'],
        'RangeAttackTime': vm_row['RangedBaseAttackTime'],
        'BaseVariance': 1.0, #vm_row['DamageVariance'],    // TC and VM variance works slightly differently, existing TC looks to always be 1.0f, use that for now.
        'RangeVariance': 1.0, #vm_row['DamageVariance'],
        'unit_class': vm_row['UnitClass'],
        #'unit_flags'
        #'unit_flags2'
        #'unit_flags3'
        #'dynamicflags'
        'family': vm_row['Family'],
        'trainer_class': vm_row['TrainerClass'],
        'type':  vm_row['CreatureType'],
        'type_flags': type_flags,
        #'type_flags2'
        'lootid': vm_row['LootId'],
        'pickpocketloot': vm_row['PickpocketLootId'],
        'skinloot': vm_row['SkinningLootId'],
        'mingold': vm_row['MinLootGold'],
        'maxgold': vm_row['MaxLootGold'],
        'MovementType': vm_row['MovementType'],
        'HealthModifier': vm_row['HealthMultiplier'],
        #'HealthModiferExtra'
        'ManaModifier': vm_row['PowerMultiplier'],
        #'ManaModifierExtra'
        'ArmorModifier': vm_row['ArmorMultiplier'],
        'DamageModifier': vm_row['DamageMultiplier'],
        'ExperienceModifier': vm_row['ExperienceMultiplier'],
        'RacialLeader': vm_row['RacialLeader'],
        #'movementId'
        #'CreatureDifficultyID'
        'RegenHealth': (vm_row['StaticFlags1'] & 0x00000400) != 1, #CREATURE_STATIC_FLAG_NO_AUTOMATIC_REGEN
        'Civilian': vm_row.get('Civilian', 0),
        #'PetSpellDataId'
        #'mechanic_immune_mask': vm_row['MechanicImmuneMask'],
        #'spell_school_immune_mask': vm_row['SchoolImmuneMask'],
        #'flags_extra': vm_row['ExtraFlags'],
        'VerifiedBuild': constants.TargetBuild
    })
    
    if tri_row == None:
        creature_template_upsert.values({
            'entry': vm_row['Entry'],
            'scale': 1,
            'VehicleId': 0,
            'HoverHeight': 1,
        })
    else:
        creature_template_upsert.where('entry', "=", tri_row['entry'])
        
    db.tri_world.upsert(creature_template_upsert)
    
    
    existing_tc_addon = db.tri_world.select_one(
        db.SelectQuery("creature_template_addon").where('entry', "=", vm_row['Entry'])
    )
    
    if existing_tc_addon != None:
        #vmangos seems to assume these always set for creatures (SHEATH_STATE_MELEE, UNIT_BYTE2_FLAG_AURAS), see Creature::UpdateEntry
        addon_bytes_2 = (0x1 << 0) + (0x10 << 8) 
        addon_bytes_2 = addon_bytes_2 | existing_tc_addon['bytes2']
        creature_template_addon_upsert = db.UpsertQuery("creature_template_addon").values({
            'bytes2': addon_bytes_2
        }).where('entry', "=", vm_row['Entry'])

        db.tri_world.upsert(creature_template_addon_upsert)
    
    db.tri_world.execute_raw("DELETE FROM creature_template_model WHERE CreatureID = %s", (vm_row['Entry'],))
    
    display_index = 0
    for i in range(1, 4 + 1):
        field_name = 'DisplayId'+str(i)
        if(vm_row[field_name] > 0):
            db.tri_world.upsert(
                db.UpsertQuery("creature_template_model").values({
                    'CreatureID': vm_row['Entry'],
                    'Idx': display_index,
                    'CreatureDisplayID': vm_row['DisplayId'+str(i)],
                    'DisplayScale': vm_row.get('Scale', 1),
                    'Probability': vm_row['DisplayIdProbability'+str(i)],
                    'VerifiedBuild': constants.TargetBuild
                })
            )
            display_index += 1
            
    
    db.tri_world.execute_raw("DELETE FROM creature_template_resistance WHERE CreatureID = %s", (vm_row['Entry'],))
    
    resist_fields = {
        'ResistanceHoly': 1,
        'ResistanceFire': 2,
        'ResistanceNature': 3,
        'ResistanceFrost': 4,
        'ResistanceShadow': 5,
        'ResistanceArcane': 6
    }
    
    for res_name, res_id in resist_fields.items():
        if(vm_row[res_name] > 0):
            db.tri_world.upsert(
                db.UpsertQuery("creature_template_resistance").values({
                    'CreatureID': vm_row['Entry'],
                    'School': res_id,
                    'Resistance': vm_row[res_name],
                    'VerifiedBuild': constants.TargetBuild
                })
            )
    
    db.tri_world.execute_raw("DELETE FROM creature_template_spell WHERE CreatureID = %s", (vm_row['Entry'],))
    
    vm_spells = db.vm_world.select_one(
        db.SelectQuery("creature_template_spells").where('entry', "=", vm_row['Entry'])
    )
    
    if vm_spells:
        spell_index = 0
        for i in range(1, 10 + 1):
            field_name = 'spell'+str(i)
            if vm_spells.get(field_name, 0) > 0:
                db.tri_world.upsert(
                    db.UpsertQuery("creature_template_spell").values({
                        'CreatureID': vm_row['Entry'],
                        'Index': spell_index,
                        'Spell': vm_spells[field_name],
                        'VerifiedBuild': constants.TargetBuild
                    })
                )
                spell_index += 1

    
def _upsert_creature_entry(vm_ce_guid, vm_ce_id):
    if vm_ce_guid is None or vm_ce_id is None:
        return

    global next_entry_guid
    
    vm_row = db.vm_world.select_one(
        db.SelectQuery("creature").where("guid", "=", vm_ce_guid)
    )
    vm_addon_row = db.vm_world.select_one(
        db.SelectQuery("creature_addon").where('guid', "=", vm_ce_guid)
    )
    
    if vm_row == None:
        return
    
    # Check if we already imported this GUID
    existing_guid = db.tri_world.get_row_raw("SELECT guid FROM creature WHERE guid = %s", (vm_ce_guid,))
    if existing_guid:
        tri_ce_guid = vm_ce_guid
    else:
        tri_ce_guid = next_entry_guid
        next_entry_guid += 1
        print(f"DEBUG: Inserting creature guid={tri_ce_guid}, id={vm_ce_id}")
        db.tri_world.execute_raw("INSERT INTO creature (guid, id) VALUES (%s, %s)", (tri_ce_guid, vm_ce_id,))

    # handle equipment
    tri_equip_id = 0
    vm_equipment_id = 0
    try_vm_template = True
    if vm_addon_row:
        vm_equipment_id = vm_addon_row.get('equipment_id', 0)
        try_vm_template = vm_equipment_id <= 0
    
    if try_vm_template:
        vm_template = db.vm_world.select_one(
            db.SelectQuery("creature_template").select("Entry, EquipmentTemplateId").where("Entry", "=", vm_ce_id)
        )
        
        if vm_template:
            vm_equipment_id = vm_template['EquipmentTemplateId']
            
    if vm_equipment_id > 0:
        vm_equipment_row = db.vm_world.select_one(
            db.SelectQuery("creature_equip_template").where("entry", "=", vm_equipment_id)
        )
        
        if vm_equipment_row:
            existing_equip_row = db.tri_world.select_one(
                db.SelectQuery("creature_equip_template").where(
                    db.GroupCondition("AND").condition("CreatureID", "=", vm_row['id'])
                        .condition("ItemID1", "=", vm_equipment_row['equipentry1'])
                        .condition("ItemID2", "=", vm_equipment_row['equipentry2'])
                        .condition("ItemID3", "=", vm_equipment_row['equipentry3'])
                )
            )
            
            if existing_equip_row:
                tri_equip_id = existing_equip_row['ID']
            else: 
                existing_equip_count = db.tri_world.get_row_raw("SELECT COUNT(ID) FROM creature_equip_template WHERE CreatureID = %s", (vm_row['id'],))
                next_equip_id = existing_equip_count[0] + 1
                tri_equip_id = next_equip_id
                db.tri_world.upsert(
                    db.UpsertQuery("creature_equip_template").values({
                        'CreatureID': vm_row['id'],
                        'ID': next_equip_id,
                        'ItemID1': vm_equipment_row['equipentry1'],
                        'AppearanceModID1': 0,
                        'ItemVisual1': 0,
                        'ItemID2': vm_equipment_row['equipentry2'],
                        'AppearanceModID2': 0,
                        'ItemVisual2': 0,
                        'ItemID3': vm_equipment_row['equipentry3'],
                        'AppearanceModID3': 0,
                        'ItemVisual3': 0,
                        'VerifiedBuild': constants.TargetBuild
                    })
                )
        
    #TODO check all fields used.
    creature_upsert = db.UpsertQuery("creature").values({
        'id': vm_ce_id,
        'map': vm_row['map'],
        #...
        'phaseId': 0, #TODO check
        'modelid': 0,
        'equipment_id': tri_equip_id,
        'position_x': vm_row['position_x'],
        'position_y': vm_row['position_y'],
        'position_z': vm_row['position_z'],
        'orientation': vm_row['orientation'],
        'spawntimesecs': vm_row['spawntimesecsmin'],
        'wander_distance': vm_row.get('spawndist', 0),
        #'curhealth': ...
        #'curmana': ...
        'MovementType': vm_row.get('MovementType', vm_row.get('movement_type', 0)),
        #flags...
        'VerifiedBuild': constants.TargetBuild
    })


    global imported_entry_guids
    imported_entry_guids[tri_ce_guid] = [vm_ce_guid, vm_ce_id]
    
    creature_upsert.where("guid", "=", tri_ce_guid)  
    db.tri_world.upsert(creature_upsert)

    # check if is an event creature.
    vm_event_row = db.vm_world.select_one(
        db.SelectQuery("game_event_creature").where('guid', "=", vm_ce_guid)
    )
    
    if vm_event_row:
        existing_event_row = db.tri_world.select_one(
            db.SelectQuery("game_event_creature").where('guid', "=", tri_ce_guid)
        )
        
        event_val = vm_event_row['event']
        if existing_event_row == None and -128 <= event_val <= 127:
            db.tri_world.upsert(
                db.UpsertQuery("game_event_creature").values({
                    'eventEntry': event_val,
                    'guid': tri_ce_guid
                })
            )
            
    return tri_ce_guid
    
def import_creature_models():
    db.tri_world.execute_raw("DELETE FROM creature_model_info")
    
    vm_rows = db.vm_world.select_chunked(
        db.SelectQuery("creature_model_info"),
        500
    )
    
    for vm_row in vm_rows:
        existing_row = db.tri_world.select_one(
            db.SelectQuery("creature_model_info").where("DisplayID", "=", vm_row['modelid'])
        )
        
        upsert = db.UpsertQuery("creature_model_info").values({
            'BoundingRadius': vm_row['bounding_radius'],
            'CombatReach': vm_row['combat_reach'],
            'DisplayID_Other_Gender': vm_row['modelid_other_gender'],
            'VerifiedBuild': constants.TargetBuild
        })
        
        if existing_row == None:
            upsert.values({
                'DisplayID': vm_row['modelid']
            })
        else:
            upsert.where("DisplayID", "=", vm_row['modelid'])
            
        db.tri_world.upsert(upsert)