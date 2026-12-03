"""Build the offline enemy design editor from the same records as the game."""
import base64
import csv
import json
from collections import defaultdict
from io import BytesIO
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "battle_scene/assets/images/enemies"
OUTPUT = ROOT / "docs/catalog_html/enemy-editor.html"
TEMPLATE = ROOT / "tools/templates/enemy_roster_editor.html"

# Descriptions of the current paintings; ordering keeps familiar enemies together.
IDENTITIES = {
    "scrap_rat": ("变异动物", "拱背卷尾，绿眼龅牙"),
    "ember_wisp": ("变异动物", "低伏黑背，橙色喉囊"),
    "hex_drone": ("施术者", "半覆骨面，手持羽饰骷髅杖"),
    "acid_spitter": ("持械人形", "红头巾，背罐接短喷管"),
    "wasteland_killer": ("持械人形", "乱橙发，防毒面具配木棍"),
    "riot_hound": ("变异动物", "肋骨突起，红带束嘴"),
    "mortar_cart": ("投掷手", "单手捏黑弹，胸挂备用弹"),
    "trash_robot": ("持械人形", "黄桶帽，背大袋提扳手"),
    "slag_walker": ("持械人形", "围裙面罩，端着发亮的长柄勺"),
    "chrome_hound": ("持械人形", "兜帽蒙面，压低身子持弯刃"),
    "riot_hound_alpha": ("变异动物", "宽胸厚颈，蓝色肩甲"),
    "rust_brute": ("重装人形", "铁面红大衣，单手短锤"),
    "armored_patrol": ("重装人形", "方铁盔，宽身举车门盾"),
    "chrome_warden": ("重装人形", "兜帽白面，绿门盾后藏短棍"),
    "siege_breaker": ("重装人形", "面罩罩袍，双手平举粗炮"),
    "rust_titan": ("重装人形", "轮胎肩甲，巨拳垂在肚侧"),
    "mortar_cart_siege": ("投掷手", "粗臂红衣，肩扛木桶炸弹"),
    "ash_warden": ("施术者", "橙面具破披风，手持红晶杖"),
    "junkyard_tyrant": ("重装人形", "铁盔粗链，左臂带铁钩"),
    "scrap_shard": ("持械人形", "额顶风镜，黄领巾配小刀"),
    "glowtail_scorpion": ("变异动物", "紫色双钳贴地，青柠色尾刺越过头顶"),
    "bald_buzzard": ("变异动物", "粉红秃颈前探，钩形黄喙啄击"),
    "sinkhole_mole": ("变异动物", "从土堆探出身子，挥动粉红铲爪"),
}
TIERS = {"minion": "杂兵", "normal": "普通", "heavy": "重型", "elite": "精英", "boss": "Boss"}
BANDS = {"opening": "开场", "early": "前段", "mid": "中段", "late": "后段"}
ACTS = {1: "第一幕", 2: "第二幕", 3: "第三幕"}

def catalog(folder):
    records = [json.loads(p.read_text(encoding="utf-8")) for p in sorted((ROOT / folder).glob("*.json"))]
    return {record["id"]: record for record in records}


def translations(file):
    with (ROOT / "assets/translations" / file).open(encoding="utf-8-sig", newline="") as source:
        return {row["keys"]: row["zh"] for row in csv.DictReader(source)}


def sightings(acts, encounters, monsters, names):
    result = defaultdict(dict)
    for act in acts.values():
        number = act["number"]
        places = defaultdict(list)
        for band in act["encounters"]:
            partners = defaultdict(list)
            for encounter_id in band["pool"]:
                party = encounters[encounter_id]["monsters"]
                for monster_id in dict.fromkeys(party):
                    if len(party) == 1:
                        label = "单独"
                    elif len(set(party)) == 1:
                        label = f"{len(party)} 只同场"
                    else:
                        label = "与" + "、".join(names[p] for p in party if p != monster_id) + "同场"
                    if label not in partners[monster_id]:
                        partners[monster_id].append(label)
            for monster_id, options in partners.items():
                places[monster_id].append(BANDS[band["name"]] + " · " + " / ".join(options))
        for encounter_id in act["elites"]:
            for elite in encounters[encounter_id]["monsters"]:
                places[elite].append("精英战")
        for boss in encounters[act["boss"]]["monsters"]:
            places[boss].append("幕末 Boss")
            actions = list(monsters[boss]["action_pattern"])
            for phase in monsters[boss].get("phases", []):
                actions += phase.get("on_enter", []) + phase.get("action_pattern", [])
            for summoned in dict.fromkeys(mid for action in actions for mid in action.get("enemy_ids", [])):
                places[summoned].append(names[boss] + "召唤")
        for monster_id, entries in places.items():
            result[monster_id][number] = "；".join(entries)
    return result


def move_text(action, names, statuses, cards):
    kind = action["type"]
    amount = action.get("amount")
    if kind in {"attack", "attack_all"}:
        move = ("全体攻击" if kind == "attack_all" else "攻击") + f" {amount}"
        if action.get("interruptible"):
            move += "（可用眩晕打断）"
        return move
    if kind == "attack_ramp":
        return f"攻击 {amount} 起，每次出手后乘 {action['multiplier']}"
    if kind == "block":
        return f"获得 {amount} 格挡"
    if kind == "reflective_plating":
        return f"获得 {amount} 格挡，并获得 {action['thorns']} 层荆棘"
    if kind == "heal":
        return f"自身回复 {amount} 生命"
    if kind == "telegraph":
        return "蓄力，预告下一击"
    if kind == "summon":
        return "召唤 " + "、".join(f"{action['count']} 只{names[mid]}" for mid in action["enemy_ids"])
    if kind == "add_curse":
        title = cards[f"CARD_{action['curse']}_TITLE"]
        return f"把 {amount} 张「{title}」洗入玩家本场抽牌堆"
    status = statuses[f"UI_COMBAT_STATUS_{action['status'].upper()}"]
    stacks = action["stacks"]
    if kind == "attack_status":
        return f"攻击 {amount}，对玩家施加 {stacks} 层{status}"
    if kind == "breakable_block":
        return f"架盾 {amount}，盾被击破时自身获得 {stacks} 层{status}"
    if kind == "buff_self":
        return f"自身获得 {stacks} 层{status}"
    raise ValueError(f"Missing action description for {kind}")


def painting_frames(directory):
    # Use one common crop for the entire strip so the feet stay put on frame changes.
    paths = sorted(directory.glob("*.png"), key=lambda p: int(p.stem.rsplit("_", 1)[1]))
    try:
        from PIL import Image
    except ModuleNotFoundError:
        # Keep the catalog generator usable in a standard-library-only environment.
        return ["data:image/png;base64," + base64.b64encode(p.read_bytes()).decode("ascii") for p in paths]
    paintings = []
    for path in paths:
        with Image.open(path) as painting:
            paintings.append(painting.convert("RGBA"))
    if not paintings:
        return []
    bounds = [p.getchannel("A").getbbox() for p in paintings]
    crop = (min(b[0] for b in bounds), min(b[1] for b in bounds),
            max(b[2] for b in bounds), max(b[3] for b in bounds))
    result = []
    for painting in paintings:
        preview = painting.crop(crop)
        preview.thumbnail((336, 316), Image.Resampling.LANCZOS)
        buffer = BytesIO()
        preview.save(buffer, "WEBP", quality=87, method=5)
        result.append("data:image/webp;base64," + base64.b64encode(buffer.getvalue()).decode("ascii"))
    return result


def build():
    monsters = catalog("content/monsters")
    enemy_names = translations("content_enemies.csv")
    names = {mid: enemy_names[f"ENEMY_{mid}_NAME"] for mid in monsters}
    locations = sightings(catalog("content/acts"), catalog("content/encounters"), monsters, names)
    statuses = translations("ui_combat.csv")
    cards = translations("content_cards.csv")

    def moves(actions):
        return [move_text(a, names, statuses, cards) for a in actions]

    rows = []
    order = [mid for mid in IDENTITIES if mid in monsters]
    order.extend(sorted(monsters.keys() - IDENTITIES.keys()))
    for mid in order:
        enemy = monsters[mid]
        family, appearance = IDENTITIES.get(mid, ("待归类", "待补充"))
        directory = ART / enemy["sprite_id"]
        frames = painting_frames(directory / "attack")
        charge_frames = painting_frames(directory / "charge")
        timing_path = directory / "attack" / "timing.json"
        timing = json.loads(timing_path.read_text(encoding="utf-8")) if timing_path.exists() else {}
        if not frames:
            raise ValueError(f"No attack frames for {mid}")
        if (directory / "rig.json").is_file():
            presentation = "正式战斗使用骨骼动画；下方展示该敌人的攻击原画。"
        elif timing:
            presentation = f"正式战斗播放 {len(frames)} 帧 SpriteCast 攻击，每秒 {timing['fps']} 帧，第 {timing['contact_index'] + 1} 帧命中。"
        elif charge_frames:
            presentation = f"正式战斗使用 {len(frames)} 帧投掷和 {len(charge_frames)} 帧专属蓄力，举弹姿势接投掷。"
        else:
            presentation = f"正式战斗使用 {len(frames)} 帧攻击序列。"
        if mid == "ember_wisp":
            presentation += " 8 帧 SpriteCast 版本在对比测试中。"
        if mid == "siege_breaker":
            presentation += " Three.js 八帧版在对比测试中。"

        rows.append({
            "id": mid, "name": names[mid], "en": enemy["name"], "family": family,
            "tier": TIERS[enemy["tier"]], "hp": enemy["max_health"], "appearance": appearance,
            "acts": list(locations[mid]), "where": "\n".join(f"{ACTS[n]}　{v}" for n, v in locations[mid].items()),
            "animation": presentation, "frames": frames, "chargeFrames": charge_frames,
            **({"fps": timing["fps"]} if timing else {}),
            "moves": moves(enemy["action_pattern"]),
            "phases": [{
                "trigger": f"存活且生命低于 {phase['hp_below']:.0%}",
                "entry": moves(phase.get("on_enter", [])), "moves": moves(phase["action_pattern"]),
            } for phase in enemy.get("phases", [])],
            "suggestion": ("与废料鼠同场时，首回合只鼓起橙色喉囊，第二回合再喷火并施加灼烧。"
                           if mid == "ember_wisp" else ""),
        })
    template = TEMPLATE.read_text(encoding="utf-8")
    if template.count("__ROSTER_DATA__") != 1:
        raise ValueError("Editor template must include exactly one roster data placeholder")
    payload = json.dumps(rows, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")
    OUTPUT.write_text(template.replace("__ROSTER_DATA__", payload), encoding="utf-8")
    print(f"{OUTPUT}: {len(rows)} enemies")


if __name__ == "__main__":
    build()
