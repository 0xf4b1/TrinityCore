#!/usr/bin/python3
"""
Generates WorldSafeLocs.json from the TrinityCore world_safe_locs table.
The graveyard importer (importer/graveyard.py) expects this file in the
same directory as db_import.py.

Run this once before running db_import.py:
    python generate_world_safe_locs.py
"""

import json
import database as db

db.tri_world.open('trinity_world')

rows = db.tri_world.get_rows_raw(
    "SELECT ID, MapID, LocX, LocY, LocZ, Facing, Comment FROM world_safe_locs"
)

world_safe_locs = []
for row in rows:
    world_safe_locs.append({
        "ID": row[0],
        "Continent": row[1],
        "LocX": row[2],
        "LocY": row[3],
        "LocZ": row[4],
        "AreaName_Lang_enUS": row[6] if row[6] else ""
    })

db.tri_world.close()

with open('WorldSafeLocs.json', 'w') as f:
    json.dump(world_safe_locs, f, indent=2)

print("Generated WorldSafeLocs.json with {} entries".format(len(world_safe_locs)))
