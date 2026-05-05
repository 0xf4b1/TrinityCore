#!/usr/bin/python3

import constants
import database as db

def Import():
    import_npc_text()
    import_vendors()
    
    
def import_npc_text():
    db.tri_world.execute_raw("DELETE FROM npc_text")
    
    vm_rows = db.vm_world.select_chunked(
        db.SelectQuery("npc_text").order_by("ID ASC"),
        500
    )
    
    max_bt = db.tri_hotfix.get_row_raw("SELECT MAX(ID) FROM broadcast_text")
    next_bt_id = max_bt[0] + 1 if max_bt and max_bt[0] else 1000000
    
    for vm_row in vm_rows:
        tri_row = {
            'ID': vm_row['ID'],
            'VerifiedBuild': constants.TargetBuild,
            'Probability0': vm_row.get('prob0', 0),
            'Probability1': vm_row.get('prob1', 0),
            'Probability2': vm_row.get('prob2', 0),
            'Probability3': vm_row.get('prob3', 0),
            'Probability4': vm_row.get('prob4', 0),
            'Probability5': vm_row.get('prob5', 0),
            'Probability6': vm_row.get('prob6', 0),
            'Probability7': vm_row.get('prob7', 0),
        }
        
        for i in range(8):
            text0 = vm_row.get(f'text{i}_0')
            text1 = vm_row.get(f'text{i}_1')
            
            if text0 or text1:
                bt_id = next_bt_id
                next_bt_id += 1
                
                db.tri_hotfix.execute_raw(
                    "INSERT INTO broadcast_text (ID, LanguageID, Text, Text1, EmoteID1, EmoteID2, EmoteID3, VerifiedBuild, ConditionID, EmotesID, Flags, ChatBubbleDurationMs, VoiceOverPriorityID, SoundKitID1, SoundKitID2, EmoteDelay1, EmoteDelay2, EmoteDelay3) "
                    "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)",
                    (bt_id, vm_row.get(f'lang{i}', 0), text0 or '', text1 or '', vm_row.get(f'em{i}_0', 0), vm_row.get(f'em{i}_1', 0), vm_row.get(f'em{i}_2', 0), constants.TargetBuild)
                )
                tri_row[f'BroadcastTextID{i}'] = bt_id
            else:
                tri_row[f'BroadcastTextID{i}'] = 0
                
        db.tri_world.upsert(
            db.UpsertQuery("npc_text").values(tri_row)
        )
        
def import_vendors():
    db.tri_world.execute_raw("DELETE FROM npc_vendor")
    
    _handle_vendor_templates()
    _handle_vendor_entries()
    
def _handle_vendor_templates():
    vm_vendor_entries = db.vm_world.select_all(
        db.SelectQuery("npc_vendor_template").select("entry").group_by("entry")
        )
    
    for vm_vendor_entry in vm_vendor_entries:
        vm_vendor_items = db.vm_world.select_all(
            db.SelectQuery("npc_vendor_template").where("entry", "=", vm_vendor_entry['entry'])
        )
        
        vm_creature_templates = db.vm_world.select_all(
            db.SelectQuery("creature_template").select("entry").where('VendorTemplateId',"=", vm_vendor_entry['entry'])
        )     
        
        for vm_creature in vm_creature_templates:
            for vm_vendor_item in vm_vendor_items:
                _upsert_vendor_item(vm_creature['entry'], vm_vendor_item)
            

def _handle_vendor_entries():
    vm_rows = db.vm_world.select_chunked(
        db.SelectQuery("npc_vendor"),
        500
    )
    
    for vm_row in vm_rows:
        _upsert_vendor_item(vm_row['entry'], vm_row)
    
    
def _upsert_vendor_item(creature_id, vm_vendor_row):
    
    upsert = db.UpsertQuery("npc_vendor").values({
            'entry': creature_id,
            'item': vm_vendor_row['item'],
            'slot': vm_vendor_row['slot'],
            'maxcount': vm_vendor_row['maxcount'],
            'incrtime': vm_vendor_row['incrtime'],
            'ExtendedCost': 0,
            'type': 1, 
            'BonusListIDs': None,
            'PlayerConditionID': 0, #TODO
            'IgnoreFiltering': 1,
            'VerifiedBuild': constants.TargetBuild
        })
    #TODO vmangos itemflags
    
    db.tri_world.upsert(upsert)