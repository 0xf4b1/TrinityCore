import os
import re

filepath = 'src/server/game/AI/NpcBots/botdatamgr.cpp'
with open(filepath, 'r') as f:
    content = f.read()

# proto.StatsCount > 0 && std::ranges::any_of(proto.ItemStat, [](_ItemStat const& stat) {
#            return (stat.ItemStatType == ITEM_MOD_DEFENSE_SKILL_RATING || stat.ItemStatType == ITEM_MOD_DODGE_RATING ||
#                stat.ItemStatType == ITEM_MOD_PARRY_RATING || stat.ItemStatType == ITEM_MOD_BLOCK_VALUE) &&
#                stat.ItemStatValue > 0; 
#        })
def replace_itemstat1(match):
    return '''([](ItemTemplate const& pr) {
            for(uint32 i = 0; i < MAX_ITEM_PROTO_STATS; ++i) {
                int32 type = pr.GetStatModifierBonusStat(i);
                int32 val = pr.GetStatModifierBonusAmount(i);
                if ((type == ITEM_MOD_DEFENSE_SKILL_RATING || type == ITEM_MOD_DODGE_RATING || type == ITEM_MOD_PARRY_RATING || type == ITEM_MOD_BLOCK_VALUE) && val > 0)
                    return true;
            }
            return false;
        })(proto)'''

content = re.sub(r'proto\.StatsCount > 0 && std::ranges::any_of\(proto\.ItemStat, \[\]\(_ItemStat const& stat\) \{\s*return \(stat\.ItemStatType == ITEM_MOD_DEFENSE_SKILL_RATING \|\| stat\.ItemStatType == ITEM_MOD_DODGE_RATING \|\|\s*stat\.ItemStatType == ITEM_MOD_PARRY_RATING \|\| stat\.ItemStatType == ITEM_MOD_BLOCK_VALUE\) &&\s*stat\.ItemStatValue > 0;\s*\}\)', replace_itemstat1, content, flags=re.MULTILINE)

def replace_itemstat2(match):
    return '''([](ItemTemplate const& pr) {
            for(uint32 i = 0; i < MAX_ITEM_PROTO_STATS; ++i) {
                if (pr.GetStatModifierBonusStat(i) == ITEM_MOD_RESILIENCE_RATING && pr.GetStatModifierBonusAmount(i) > 0) return true;
            }
            return false;
        })(proto)'''

content = re.sub(r'proto\.StatsCount > 0 && std::ranges::any_of\(proto\.ItemStat, \[\]\(_ItemStat const& stat\) \{\s*return stat\.ItemStatType == ITEM_MOD_RESILIENCE_RATING && stat\.ItemStatValue > 0;\s*\}\)', replace_itemstat2, content, flags=re.MULTILINE)

def replace_itemstat3(match):
    return '''([](ItemTemplate const& pr) {
            for(uint32 i = 0; i < MAX_ITEM_PROTO_STATS; ++i) {
                int32 type = pr.GetStatModifierBonusStat(i);
                int32 val = pr.GetStatModifierBonusAmount(i);
                if ((type == ITEM_MOD_INTELLECT || type == ITEM_MOD_SPELL_POWER || type == ITEM_MOD_SPELL_PENETRATION || type == ITEM_MOD_MANA_REGENERATION) && val > 0)
                    return true;
            }
            return false;
        })(proto)'''

content = re.sub(r'proto\.StatsCount > 0 && std::ranges::any_of\(proto\.ItemStat, \[\]\(_ItemStat const& stat\) \{\s*return \(stat\.ItemStatType == ITEM_MOD_INTELLECT \|\| stat\.ItemStatType == ITEM_MOD_SPELL_POWER \|\|\s*stat\.ItemStatType == ITEM_MOD_SPELL_PENETRATION \|\| stat\.ItemStatType == ITEM_MOD_MANA_REGENERATION\) &&\s*stat\.ItemStatValue > 0;\s*\}\)', replace_itemstat3, content, flags=re.MULTILINE)

def replace_itemstat4(match):
    return '''([](ItemTemplate const& pr) {
                    for(uint32 i = 0; i < MAX_ITEM_PROTO_STATS; ++i) {
                        if (pr.GetStatModifierBonusStat(i) == ITEM_MOD_STRENGTH && pr.GetStatModifierBonusAmount(i) > 0) return true;
                    }
                    return false;
                })(proto)'''

content = re.sub(r'proto\.StatsCount > 0 && std::ranges::any_of\(proto\.ItemStat, \[\]\(_ItemStat const& stat\) \{\s*return stat\.ItemStatType == ITEM_MOD_STRENGTH && stat\.ItemStatValue > 0;\s*\}\)', replace_itemstat4, content, flags=re.MULTILINE)

def replace_itemstat5(match):
    return '''([](ItemTemplate const& pr) {
                    for(uint32 i = 0; i < MAX_ITEM_PROTO_STATS; ++i) {
                        if (pr.GetStatModifierBonusStat(i) == ITEM_MOD_AGILITY && pr.GetStatModifierBonusAmount(i) > 0) return true;
                    }
                    return false;
                })(proto)'''

content = re.sub(r'proto\.StatsCount > 0 && std::ranges::any_of\(proto\.ItemStat, \[\]\(_ItemStat const& stat\) \{\s*return stat\.ItemStatType == ITEM_MOD_AGILITY && stat\.ItemStatValue > 0;\s*\}\)', replace_itemstat5, content, flags=re.MULTILINE)

# Now proto.StatsCount == 0 => it has no stats.
# Let's replace proto.StatsCount == 0 with (![](ItemTemplate const& pr) { for(uint32 i=0; i<MAX_ITEM_PROTO_STATS; ++i) if(pr.GetStatModifierBonusAmount(i) > 0) return true; return false; }(proto))
content = re.sub(r'proto\.StatsCount == 0', r'(![](ItemTemplate const& pr) { for(uint32 i=0; i<MAX_ITEM_PROTO_STATS; ++i) if(pr.GetStatModifierBonusAmount(i) > 0) return true; return false; }(proto))', content)

content = re.sub(r'!proto\.StatsCount', r'(![](ItemTemplate const& pr) { for(uint32 i=0; i<MAX_ITEM_PROTO_STATS; ++i) if(pr.GetStatModifierBonusAmount(i) > 0) return true; return false; }(proto))', content)

with open(filepath, 'w') as f:
    f.write(content)
print(f"Updated {filepath}")
