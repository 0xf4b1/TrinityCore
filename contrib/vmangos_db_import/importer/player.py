#!/usr/bin/python3

import constants
import database as db

classes_str = ','.join(map(str, constants.ClassIds))
races_str = ','.join(map(str, constants.RaceIds))

def Import():
    cleanClassExpansionRequirements()
    cleanRaceUnlockRequirements()
    cleanPlayerCreateInfo()
    handleXpForLevel()
    handleExplorationXP()
    update_player_create_info()
    update_class_level_stats()


def cleanClassExpansionRequirements():
    query = "DELETE FROM class_expansion_requirement WHERE ClassID NOT IN ({0}) OR RaceID NOT IN ({1})".format(classes_str, races_str)
    db.tri_world.execute_raw(query)
    
def cleanRaceUnlockRequirements():
    query = "DELETE FROM race_unlock_requirement WHERE raceID NOT IN ({0})".format(races_str)
    db.tri_world.execute_raw(query)
    
def cleanPlayerCreateInfo():
    query = "DELETE FROM playercreateinfo WHERE class NOT IN ({0}) OR race NOT IN ({1})".format(classes_str, races_str)
    db.tri_world.execute_raw(query)
    query2 = "DELETE FROM playercreateinfo_action WHERE class NOT IN ({0}) OR race NOT IN ({1})".format(classes_str, races_str)
    db.tri_world.execute_raw(query2)
    
def handleXpForLevel():
    rows = db.vm_world.get_rows_raw("SELECT * FROM player_xp_for_level")
    db.tri_world.execute_raw("DELETE FROM player_xp_for_level")
    
    for row in rows:
        db.tri_world.execute_raw(
            "INSERT INTO player_xp_for_level (Level, Experience) VALUES (%s, %s)",
            (row[0], row[1],)
        )
        
def handleExplorationXP():
    rows = db.vm_world.get_rows_raw("SELECT * FROM exploration_basexp")
    db.tri_world.execute_raw("DELETE FROM exploration_basexp")
    
    for row in rows:
        db.tri_world.execute_raw(
            "INSERT INTO exploration_basexp (level, basexp) VALUES (%s, %s)",
            (row[0], row[1],)
        )
    
def update_player_create_info():
    vm_rows = db.vm_world.get_rows_raw("SELECT map, position_x, position_y, position_z, orientation, race, class FROM playercreateinfo")
    
    for vm_row in vm_rows:
        existing = db.tri_world.get_row_raw(
            "SELECT race FROM playercreateinfo WHERE race = %s AND class = %s",
            (vm_row[5], vm_row[6])
        )
        if existing:
            update_query = ("UPDATE playercreateinfo SET "
                            "map = %s, position_x = %s, position_y = %s, position_z = %s, orientation = %s "
                            "WHERE race = %s AND class = %s")
            db.tri_world.execute_raw(update_query, vm_row)
        else:
            db.tri_world.execute_raw(
                "INSERT INTO playercreateinfo (map, position_x, position_y, position_z, orientation, race, class) "
                "VALUES (%s, %s, %s, %s, %s, %s, %s)",
                vm_row
            )
    
    race_class_combos =  db.vm_world.select_all(
        db.SelectQuery("playercreateinfo_action").select('race, class').group_by(['race', 'class'])
    )
    
    for row in race_class_combos:
        db.tri_world.delete(
            db.DeleteQuery('playercreateinfo_action').where(
                db.GroupCondition('AND').condition('race', '=', row['race']).condition('class', '=', row['class'])
            )
        )
    
    vm_rows = db.vm_world.select_all(db.SelectQuery("playercreateinfo_action"))
    
    for row in vm_rows:
        db.tri_world.upsert(
            db.UpsertQuery('playercreateinfo_action').values({
                'race': row['race'],
                'class': row['class'],
                'button': row['button'],
                'action': row['action'],
                'type': row['type']
            })
        )
        
    db.tri_world.delete(
        db.DeleteQuery('playercreateinfo_cast_spell')
    )

        
def update_class_level_stats():
    # Build player_classlevelstats from vmangos player_levelstats (str/agi/sta/int/spi by race/class/level)
    # combined with vmangos player_classlevelstats (basehp/basemana by class/level)
    try:
        # first load basehp/basemana keyed by class+level
        basestats = {}
        vm_base = db.vm_world.get_rows_raw(
            "SELECT class, level, basehp, basemana FROM player_classlevelstats"
        )
        for row in vm_base:
            basestats[(row[0], row[1])] = (row[2], row[3])

        db.tri_world.execute_raw("DELETE FROM player_classlevelstats")

        vm_rows = db.vm_world.get_rows_raw(
            "SELECT race, class, level, str, agi, sta, inte, spi FROM player_levelstats"
        )
        for row in vm_rows:
            race, cls, level = row[0], row[1], row[2]
            base = basestats.get((cls, level), (0, 0))
            db.tri_world.execute_raw(
                "INSERT INTO player_classlevelstats "
                "(race, class, level, str, agi, sta, inte, spi, basehp, basemana, VerifiedBuild) "
                "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, 0)",
                (race, cls, level, row[3], row[4], row[5], row[6], row[7], base[0], base[1])
            )
        print("  Loaded player class level stats")
    except Exception as e:
        print("  WARNING: could not populate player_classlevelstats: {}".format(e))