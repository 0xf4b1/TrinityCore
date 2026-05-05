#!/usr/bin/python3

import constants
import database as db
import datetime

MAX_TIMESTAMP = datetime.datetime(2038, 1, 18, 0, 0, 0)
MIN_TIMESTAMP = datetime.datetime(1970, 1, 2, 0, 0, 0)


def Import():
    db.tri_world.execute_raw("DELETE FROM game_event")
    db.tri_world.execute_raw("DELETE FROM game_event_arena_seasons")
    db.tri_world.execute_raw("DELETE FROM game_event_battleground_holiday")
    db.tri_world.execute_raw("DELETE FROM game_event_condition")
    db.tri_world.execute_raw("DELETE FROM game_event_creature")
    db.tri_world.execute_raw("DELETE FROM game_event_creature_quest")
    db.tri_world.execute_raw("DELETE FROM game_event_gameobject")
    db.tri_world.execute_raw("DELETE FROM game_event_model_equip")
    db.tri_world.execute_raw("DELETE FROM game_event_npcflag")
    db.tri_world.execute_raw("DELETE FROM game_event_npc_vendor")
    db.tri_world.execute_raw("DELETE FROM game_event_pool")
    db.tri_world.execute_raw("DELETE FROM game_event_prerequisite")
    db.tri_world.execute_raw("DELETE FROM game_event_quest_condition")
    db.tri_world.execute_raw("DELETE FROM game_event_seasonal_questrelation")
    
    vm_rows = db.vm_world.select_all(
        db.SelectQuery("game_event ge")
        .join("JOIN game_event_time et ON ge.entry = et.entry")
        .select("ge.*, et.start_time, et.end_time")
    )
    
    for vm_row in vm_rows:
        if vm_row['entry'] > 255:
            continue
            
        upsert = db.UpsertQuery("game_event").values({
            'eventEntry': vm_row['entry'],
            'start_time': max(min(vm_row['start_time'], MAX_TIMESTAMP), MIN_TIMESTAMP),
            'end_time': max(min(vm_row['end_time'], MAX_TIMESTAMP), MIN_TIMESTAMP),
            'occurence': vm_row['occurence'],
            'length': vm_row['length'],
            'holiday': vm_row['holiday'],
            'holidayStage': 0,  #TODO CHECK
            'description': vm_row['description'],
            'world_event': 0,
            'announce': 2
        })
        
        db.tri_world.upsert(upsert)
        
    vm_rows = db.vm_world.select_all(
        db.SelectQuery("game_event_quest")
    )
    
    for vm_row in vm_rows:
        db.tri_world.upsert(
            db.UpsertQuery("game_event_seasonal_questrelation").values({
                'questId': vm_row['quest'],
                'eventEntry': vm_row['event']
            })
        )