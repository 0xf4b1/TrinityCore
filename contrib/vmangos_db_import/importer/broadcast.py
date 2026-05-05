#!/usr/bin/python3

import constants
import database as db
import csv

def Import():
    import_broadcast_text_vmangos()
    import_broadcast_text_csv()

def import_broadcast_text_vmangos(): 
    vm_text = db.vm_world.select_chunked(
        db.SelectQuery("broadcast_text"),
        250
    )
    
    for row in vm_text:
        # Since it's an empty DB, we can skip the lookup.
        # existing = db.tri_hotfix.select_one(
        #     db.SelectQuery("broadcast_text").where("ID", "=", row['Id'])
        # )
        # 
        # if existing != None:
        #     continue
        
        upsert = db.UpsertQuery("broadcast_text").values({
            'Text': row['Text'],
            'Text1': row['Text1'],
            'ID': row['Id'],
            'LanguageID': row['LanguageID'],
            'ConditionID': 0,
            'EmotesID': 0,
            'Flags': 0,
            'ChatBubbleDurationMs': 0,
            'VoiceOverPriorityID': 0,
            'SoundKitID1': row['SoundEntriesID1'],
            'SoundKitID2': 0,
            'EmoteID1': row['EmoteID1'],
            'EmoteID2': row['EmoteID2'],
            'EmoteID3': row['EmoteID3'],
            'EmoteDelay1': row['EmoteDelay1'],
            'EmoteDelay2': row['EmoteDelay2'],
            'EmoteDelay3': row['EmoteDelay3'],
            'VerifiedBuild': constants.TargetBuild
        })
        
        db.tri_hotfix.upsert(upsert)
        
        

def import_broadcast_text_csv():
    # include the CSV file from hermes proxy.
    found_header = False
    with open('BroadcastTexts1.csv') as csvfile:
        reader = csv.reader(csvfile)
        for row in reader:
            if found_header == False:
                found_header = True
                continue
        
            # Since it's an empty DB, we can skip the lookup and update logic.
            db.tri_hotfix.execute_raw((
                "INSERT IGNORE INTO broadcast_text ("
                "Text, Text1, ID, LanguageID, ConditionID, EmotesID, Flags, ChatBubbleDurationMs, VoiceOverPriorityID, "
                "SoundKitID1, SoundKitID2, "
                "EmoteID1, EmoteID2, EmoteID3, "
                "EmoteDelay1, EmoteDelay2, EmoteDelay3, "
                "VerifiedBuild"
                ") VALUES (%s, %s, %s, %s, 0, 0, 0, 0, 0, 0, 0, %s, %s, %s, %s, %s, %s, 40618)"
            ), (
                row[1], row[2], row[0], row[3],
                row[4], row[5], row[6],
                row[7], row[8], row[9]
            ,))
            
          
     
     
