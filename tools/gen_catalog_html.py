#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Generate browsable, CATEGORIZED HTML catalogs (cards / relics / equipment /
enemies) + a keyword glossary, from the project's JSON data + content/UI
translation CSVs. One-off reference tooling — output lands in docs/catalog_html/.
Re-run any time data changes:  python tools/gen_catalog_html.py"""
import card_vars
from gen_enemy_editor import build as build_enemy_editor
import csv
import glob
import html
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs", "catalog_html")
os.makedirs(OUT, exist_ok=True)


def load_tr(rel):
    d = {}
    p = os.path.join(ROOT, "assets", "translations", rel)
    if not os.path.exists(p):
        return d
    with open(p, encoding="utf-8-sig") as f:
        r = csv.reader(f)
        next(r, None)
        for row in r:
            if len(row) >= 3:
                d[row[0]] = {"en": row[1], "zh": row[2]}
    return d


def load_json_dir(rel):
    items = []
    for path in sorted(glob.glob(os.path.join(ROOT, rel, "*.json"))):
        try:
            with open(path, encoding="utf-8") as f:
                items.append((os.path.basename(path)[:-5], card_vars.resolved(json.load(f))))
        except Exception as e:
            print("skip", path, e)
    return items


cards_tr = load_tr("content_cards.csv")
relics_tr = load_tr("content_relics.csv")
equip_tr = load_tr("content_equipment.csv")
enemy_tr = load_tr("content_enemies.csv")
combat_tr = load_tr("ui_combat.csv")
battle_tr = load_tr("ui_battle.csv")
uiequip_tr = load_tr("ui_equipment.csv")
bounty_tr = load_tr("content_bounties.csv")
market_tr = load_tr("ui_build_market.csv")


def esc(s):
    return html.escape(str(s))


def cap(s):
    return str(s).replace("_", " ").title()


RARITY = {"common": "#9aa3ad", "uncommon": "#4fb0ff", "rare": "#ffcf45", "boss": "#ff6b6b", "unique": "#c77dff", "curse": "#9e5cc7"}
POLARITY = {"yin": "#6fa8dc", "yang": "#ff9e4a", "neutral": "#9c917c"}

STYLE = """
:root{--bg:#13100c;--panel:#1d1812;--panel2:#262019;--line:#3a3026;--gold:#ffcf45;--txt:#e7ddc8;--dim:#9c917c;}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--txt);font-family:"Segoe UI",system-ui,sans-serif;}
header{position:sticky;top:0;background:linear-gradient(180deg,#1d1812,#171309);border-bottom:2px solid var(--line);padding:16px 28px;z-index:10;}
h1{margin:0;font-size:23px;color:var(--gold);letter-spacing:.5px}
.sub{color:var(--dim);font-size:13px;margin-top:4px}
.bar{margin-top:12px;display:flex;gap:10px;flex-wrap:wrap;align-items:center}
input[type=search]{background:#0e0b07;border:1px solid var(--line);color:var(--txt);padding:8px 12px;border-radius:8px;min-width:220px;font-size:14px}
.tag{font-size:12px;color:var(--dim);border:1px solid var(--line);border-radius:20px;padding:3px 10px;cursor:pointer;user-select:none}
.tag.active{color:#13100c;background:var(--gold);border-color:var(--gold)}
.nav{display:flex;gap:8px;margin-top:10px;flex-wrap:wrap}
.nav a{color:var(--dim);text-decoration:none;font-size:13px;border:1px solid var(--line);padding:4px 12px;border-radius:6px}
.nav a:hover,.nav a.cur{color:var(--gold);border-color:var(--gold)}
.section{padding:18px 28px 2px;}
.section h2{color:var(--gold);font-size:17px;margin:0 0 2px;border-bottom:1px solid var(--line);padding-bottom:6px}
.section .cnt{color:var(--dim);font-size:12px;font-weight:400}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:14px;padding:14px 28px 4px;}
.card{background:var(--panel);border:1px solid var(--line);border-left:4px solid var(--line);border-radius:10px;padding:14px 16px;transition:.12s}
.card:hover{background:var(--panel2);transform:translateY(-2px)}
.card h3{margin:0 0 2px;font-size:17px}
.thumb{width:100%;aspect-ratio:512/320;object-fit:contain;border-radius:7px;border:1px solid var(--line);background:#0e0b07;display:block;margin-bottom:10px}
.zh{color:var(--gold);font-size:15px;font-weight:600}
.meta{display:flex;gap:6px;flex-wrap:wrap;margin:8px 0;font-size:11px}
.pill{border-radius:5px;padding:2px 8px;background:#0e0b07;border:1px solid var(--line);color:var(--dim)}
.desc{color:#c9bfa8;font-size:13px;font-style:italic;margin:6px 0}
.eff{list-style:none;padding:0;margin:8px 0 0}
.eff li{font-size:13px;color:var(--txt);padding:3px 0 3px 16px;position:relative}
.eff li:before{content:"▸";position:absolute;left:0;color:var(--gold)}
.eff li.bonus:before{content:"☯";color:#ffcf45}
.up{margin-top:9px;padding:8px 10px;border-radius:8px;background:rgba(90,200,120,.07);border:1px solid #2f5a3a}
.up .uplabel{display:inline-block;font-size:11px;font-weight:700;color:#7fe0a0;letter-spacing:.4px}
.up .upcost{margin-left:8px;font-size:11px;color:#ffcf45}
.up .eff{margin:6px 0 0}
.up .eff li{color:#cfe6d5}
.up .eff li:before{content:"▸";color:#7fe0a0}
.hp{color:#ff8b6b;font-weight:700}
.kw{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:12px;padding:14px 28px}
.kwc{background:var(--panel);border:1px solid var(--line);border-left:5px solid var(--line);border-radius:9px;padding:12px 15px}
.kwc h3{margin:0 0 4px;font-size:16px}
.kwc .en{color:var(--dim);font-size:12px;font-weight:400}
.kwc p{margin:6px 0 0;font-size:13px;color:#d7cdb6;line-height:1.5}
.kwc .zhd{color:#c9bfa8;font-size:12.5px;margin-top:3px}
.btable{width:calc(100% - 56px);margin:14px 28px 4px;border-collapse:collapse;font-size:13px}
.btable th{text-align:left;color:var(--dim);font-size:12px;letter-spacing:.4px;border-bottom:2px solid var(--line);padding:7px 10px}
.btable td{border-bottom:1px solid var(--line);padding:8px 10px;vertical-align:top}
.btable tr:hover td{background:var(--panel2)}
.btable .bid{color:#6b6256;font-size:12px}
.btable .bt-zh{color:var(--gold);font-weight:600}
.btable .bt-en{color:var(--dim);font-size:12px}
.bnote{margin:10px 28px 0;padding:9px 13px;border:1px solid var(--line);border-left:4px solid var(--gold);border-radius:8px;background:var(--panel);color:#c9bfa8;font-size:12.5px;line-height:1.55}
"""

SEARCH_JS = """
const q=document.getElementById('q');
function applyFilter(){
  const t=(q?q.value:'').toLowerCase();
  const af=document.querySelector('.tag.active');
  const f=af?af.dataset.f:''; const fk=af?af.dataset.k:'';
  document.querySelectorAll('.card,.kwc,.brow').forEach(c=>{
    const okt=!t||(c.dataset.search||'').includes(t);
    const okf=!f||(c.dataset[fk]===f);
    c.style.display=(okt&&okf)?'':'none';
  });
  document.querySelectorAll('.section').forEach(s=>{
    const any=[...s.parentElement.querySelectorAll('.card,.kwc')];
  });
}
if(q)q.addEventListener('input',applyFilter);
document.querySelectorAll('.tag').forEach(tag=>tag.addEventListener('click',()=>{
  const was=tag.classList.contains('active');
  document.querySelectorAll('.tag').forEach(t=>t.classList.remove('active'));
  if(!was)tag.classList.add('active');
  applyFilter();
}));
"""


NAV_ITEMS = [("index.html", "◫ All 总览"),
             ("cards.html", "Cards 卡牌"), ("relics.html", "Relics 遗物"),
             ("equipment.html", "Equipment 装备"), ("enemies.html", "Enemies 敌人"),
             ("tools.html", "Tools 工具"),
             ("bounties.html", "Bounties 悬赏"),
             ("events.html", "Events 事件"),
             ("affixes.html", "Affixes 词条"), ("keywords.html", "Keywords 关键词")]
# Categories that become tabs in the combined index (index.html itself excluded).
CATEGORY_ITEMS = [it for it in NAV_ITEMS if it[0] != "index.html"]
# Every page() call records its content here so build_index() can inline all tabs.
PAGES = []


def nav(cur):
    return '<div class="nav">' + "".join(
        '<a class="%s" href="%s">%s</a>' % ("cur" if f == cur else "", f, esc(t))
        for f, t in NAV_ITEMS
    ) + "</div>"


def page(fname, title, subtitle, controls, body, count):
    PAGES.append({"file": fname, "title": title, "subtitle": subtitle,
                  "controls": controls, "body": body, "count": count})
    h = f"""<!DOCTYPE html><html lang="zh"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{esc(title)}</title><style>{STYLE}</style></head><body>
<header><h1>{esc(title)}</h1><div class="sub">{esc(subtitle)} · <span>{count} entries</span></div>
{nav(fname)}
<div class="bar"><input id="q" type="search" placeholder="Search / 搜索…">{controls}</div>
</header>
{body}
<script>{SEARCH_JS}</script></body></html>"""
    with open(os.path.join(OUT, fname), "w", encoding="utf-8") as f:
        f.write(h)
    print("wrote", fname, f"({count})")


def rar_pill(r):
    c = RARITY.get(r, "#9aa3ad")
    return f'<span class="pill" style="color:{c};border-color:{c}">{esc(r)}</span>'


def pol_pill(p):
    if p == "neutral" or p == "":
        return ""
    c = POLARITY.get(p, "#9c917c")
    label = {"yin": "☯ Yin 阴", "yang": "☯ Yang 阳"}.get(p, p)
    return f'<span class="pill" style="color:{c};border-color:{c}">{esc(label)}</span>'


def section(title, count, cards_html):
    if not cards_html:
        return ""
    return (f'<div class="section"><h2>{esc(title)} <span class="cnt">({count})</span></h2></div>'
            f'<div class="grid">{cards_html}</div>')


# ── Effect formatting ──────────────────────────────────────────────────────
def fmt_effect(e):
    t = e.get("type", "")
    amt = e.get("amount")
    stacks = e.get("stacks")
    status = e.get("status", "")
    mult = e.get("mult", e.get("multiplier"))
    # Effects whose wording depends on several fields — handle before the table.
    if t == "apply_short_circuit_scaled":
        attr = cap(e.get("attr", "intelligence"))[:3].upper()
        attr_mult = int(e.get("attr_mult", 1))
        attr_term = attr if attr_mult == 1 else f"{attr_mult}×{attr}"
        base = f"Apply {amt} Short Circuit (+{attr_term})"
        return base + (
            " — x2 if target already has Short Circuit"
            if e.get("double_if_short_circuited")
            else ""
        )
    if t == "overload":
        parts = ["Overload ALL enemies"]
        charge_mult = int(e.get("charge_multiplier", 1))
        if charge_mult > 1:
            parts.append(f"×{charge_mult} damage")
        if e.get("gain_block_equal_damage"):
            parts.append("gain Block equal to damage dealt")
        return "; ".join(parts)
    if t == "discover":
        free = " (free this combat)" if e.get("free") else ""
        return f"Discover: pick 1 of {e.get('count', 3)} {cap(e.get('pool', 'any'))} cards{free}"
    if t == "add_card_to_hand":
        return f"Add {e.get('amount', 1)}x '{e.get('card', '?')}' to hand"
    if t == "add_curse_to_deck":
        return f"Add curse '{e.get('curse', '?')}' to deck (permanent)"
    if t == "add_curse":
        return f"Add curse '{e.get('curse', '?')}' to deck"
    if t == "gain_attribute":
        return f"Gain +{amt or 1} {cap(e.get('attr', e.get('attribute', 'attribute')))}"
    m = {
        "lose_gold": f"Lose {amt} gold",
        "gain_scrap": f"Gain {amt} Scrap",
        "gain_relic": "Gain a relic",
        "gain_equipment": "Gain equipment",
        "gain_attack_allowance": f"Gain {amt} attack(s) this turn",
        "restore_attack_allowance": "Restore attack allowance",
        "deal_damage": (
            f"Deal {amt} fixed damage" if e.get("no_str") else f"Deal {amt} damage (+STR)"
        ),
        "deal_damage_all": (
            f"Deal {amt} fixed damage to ALL enemies"
            if e.get("no_str")
            else f"Deal {amt} to ALL enemies (+STR)"
        ),
        "deal_damage_str_mult": f"Deal {e.get('base', 0)} + STR×{mult} damage",
        "gain_block": f"Gain {amt} Block (+CON)",
        "gain_energy": f"Gain {amt} Energy",
        "draw_cards": f"Draw {amt} card(s)",
        "apply_status": f"Apply {stacks} {cap(status)} to target",
        "apply_status_self": f"Gain {stacks} {cap(status)}",
        "apply_status_all": f"Apply {stacks} {cap(status)} to ALL",
        "apply_stun": f"Apply {stacks or amt} Stun",
        "apply_stun_all": f"Apply {stacks or amt} Stun to ALL",
        "scale_damage_by_attacks": f"Deal {e.get('base',0)}+{e.get('per',0)}×attacks this turn",
        "exhaust_self": "Exhaust (removed for combat)",
        "flip_polarity": "Flip polarity (Yin↔Yang)",
        "gain_gold": f"Gain {amt} gold",
        "heal": f"Heal {amt} HP",
        "deal_damage_block_mult": f"Deal damage = Block×{mult}",
        "double_strength": "Double your Strength",
        "lose_hp": f"Lose {amt} HP",
    }
    if t in m:
        return m[t]
    if t.startswith("gain_"):
        return f"Gain {amt} {cap(t[5:])}"
    return cap(t)


# ── Card-upgrade resolver (Python mirror of core/run/card_upgrade.gd) ──
# Keep IN SYNC with card_upgrade.gd. Bespoke `upgrade` block overrides
# cost/title/description/effects (effects = full replacement); otherwise the
# formula bumps beneficial numeric fields. Curses are never upgradeable.
_UPGRADE_FORMULA = {
    "deal_damage": ("amount", 2), "deal_damage_all": ("amount", 2),
    "gain_block": ("amount", 3),
    "gain_strength": ("amount", 1), "gain_dexterity": ("amount", 1),
    "gain_luck": ("amount", 1), "gain_intelligence": ("amount", 1),
    "gain_energy": ("amount", 1),
    "apply_status": ("stacks", 1), "apply_status_all": ("stacks", 1),
    "draw_cards": ("amount", 1),
}


def upgrade_formula(effects):
    out = []
    for e in effects:
        e2 = dict(e)
        rule = _UPGRADE_FORMULA.get(e2.get("type", ""))
        if rule:
            field, delta = rule
            e2[field] = int(e2.get(field, 0)) + delta
        out.append(e2)
    return out


def resolve_upgrade(d):
    """Upgraded card dict (cost/title/description/effects), mirroring resolve()."""
    result = dict(d)
    up = d.get("upgrade", {})
    if not isinstance(up, dict):
        up = {}
    if "cost" in up:
        result["cost"] = int(up["cost"])
    if "title" in up:
        result["title"] = str(up["title"])
    if "description" in up:
        result["description"] = str(up["description"])
    if "effects" in up:
        result["effects"] = list(up["effects"])
    else:
        result["effects"] = upgrade_formula(d.get("effects", []))
    return result


def is_upgradeable(d):
    if str(d.get("type", "")) == "curse":
        return False
    if "upgrade" in d:
        return True
    before = d.get("effects", [])
    return upgrade_formula(before) != before


# ── Cards (grouped by type) ─────────────────────────────────────────────────
def card_block(cid, d):
    tr = cards_tr.get(f"CARD_{cid}_TITLE", {})
    zh = tr.get("zh", "")
    en = tr.get("en", d.get("title", cid))
    rar = str(d.get("rarity", "common")).lower()
    ctype = str(d.get("type", "skill"))
    cost = d.get("cost", 0)
    pol = str(d.get("polarity", "neutral")).lower()
    effs = "".join(f"<li>{esc(fmt_effect(e))}</li>" for e in d.get("effects", []))
    for be in d.get("matched_bonus", []) or []:
        effs += f'<li class="bonus">If matched: {esc(fmt_effect(be))}</li>'
    if d.get("unplayable"):
        effs += '<li style="color:#c98be0">⛔ Unplayable — returns to hand if played</li>'
    for pe in d.get("end_turn_in_hand", []) or []:
        effs += f'<li style="color:#e0584c">☣ While in hand at end of turn: {esc(fmt_effect(pe))}</li>'
    dtr = cards_tr.get(f"CARD_{cid}_DESC", {})
    desc = dtr.get("zh") or d.get("description", "")
    # Upgraded form (rest-campfire card upgrade). Curses never upgrade.
    up_html = ""
    if is_upgradeable(d):
        u = resolve_upgrade(d)
        up_cost = u.get("cost", cost)
        cost_txt = (f'<span class="upcost">⚡ {esc(cost)}→{esc(up_cost)}</span>'
                    if up_cost != cost else "")
        up_effs = "".join(f"<li>{esc(fmt_effect(e))}</li>" for e in u.get("effects", []))
        up_html = (f'<div class="up"><span class="uplabel">Upgraded ↑ 升级</span>'
                   f'{cost_txt}<ul class="eff">{up_effs}</ul></div>')
    c = POLARITY.get(pol) if pol in ("yin", "yang") else RARITY.get(rar, "#9aa3ad")
    search = f"{cid} {en} {zh} {ctype} {rar} {pol}".lower()
    front = str(d.get("front_image", ""))
    thumb = ""
    if front:
        art_rel = "../../battle_scene/assets/images/cards/" + front
        thumb = (
            f'<img class="thumb" src="{esc(art_rel)}" loading="lazy" alt="" '
            f"onerror=\"this.style.display='none'\">"
        )
    return (
        f'<div class="card" data-search="{esc(search)}" data-rarity="{rar}" data-polarity="{pol}" style="border-left-color:{c}">'
        f"{thumb}"
        f'<h3>{esc(en)} <span class="zh">{esc(zh)}</span></h3>'
        f'<div class="meta"><span class="pill">⚡ {esc(cost)}</span><span class="pill">{esc(cap(ctype))}</span>'
        f'{rar_pill(rar)}{pol_pill(pol)}<span class="pill" style="color:#6b6256">{esc(cid)}</span></div>'
        f'<div class="desc">{esc(desc)}</div><ul class="eff">{effs}</ul>{up_html}</div>'
    )


def build_cards():
    items = load_json_dir("content/cards")
    items.sort(key=lambda kv: kv[0])
    groups = {"attack": [], "skill": [], "ability": [], "curse": []}
    for cid, d in items:
        groups.setdefault(str(d.get("type", "skill")), []).append(card_block(cid, d))
    body = ""
    for key, label in [("attack", "Attacks 攻击"), ("skill", "Skills 技能"),
                       ("ability", "Abilities 能力"), ("curse", "Curses 诅咒")]:
        body += section(label, len(groups.get(key, [])), "".join(groups.get(key, [])))
    controls = "".join(f'<span class="tag" data-k="rarity" data-f="{r}">{r}</span>'
                       for r in ("common", "uncommon", "rare", "curse"))
    page("cards.html", "Cards · 卡牌", "All player cards, grouped by type",
         controls, body, len(items))


# ── Relics (grouped by rarity) ──────────────────────────────────────────────
def fmt_relic_eff(e):
    # Clearer labels for the typed relic effects; everything else auto-humanizes.
    ty = e.get("type", "")
    if ty == "apply_status":
        label = "Apply " + cap(e.get("status", ""))
    elif ty == "grant_card_keyword":
        label = "Grant Card Keyword (" + cap(e.get("keyword", "")) + ")"
    elif ty == "add_short_circuit":
        label = "Add %d Short Circuit" % int(e.get("amount", 1))
    else:
        label = cap(ty)
    return "%s → %s" % (cap(e.get("trigger", "")), label)


def relic_block(rid, d):
    en = relics_tr.get(f"RELIC_{rid}_TITLE", {}).get("en", d.get("title", rid))
    zh = relics_tr.get(f"RELIC_{rid}_TITLE", {}).get("zh", "")
    desc = relics_tr.get(f"RELIC_{rid}_DESC", {}).get("zh") or d.get("description", "")
    rar = str(d.get("rarity", "common")).lower()
    c = RARITY.get(rar, "#9aa3ad")
    trg = "".join(f"<li>{esc(fmt_relic_eff(e))}</li>" for e in d.get("effects", []))
    search = f"{rid} {en} {zh} {rar}".lower()
    return (f'<div class="card" data-search="{esc(search)}" data-rarity="{rar}" style="border-left-color:{c}">'
            f'<h3>{esc(en)} <span class="zh">{esc(zh)}</span></h3>'
            f'<div class="meta">{rar_pill(rar)}<span class="pill" style="color:#6b6256">{esc(rid)}</span></div>'
            f'<div class="desc">{esc(desc)}</div><ul class="eff">{trg}</ul></div>')


def build_relics():
    items = load_json_dir("content/relics")
    by = {"common": [], "uncommon": [], "rare": [], "unique": []}
    for rid, d in items:
        by.setdefault(str(d.get("rarity", "common")).lower(), []).append(relic_block(rid, d))
    labels = {"common": "Common 遗物", "uncommon": "Uncommon 遗物",
              "rare": "Rare 遗物", "unique": "Unique 专属遗物 (hero clips)"}
    body = ""
    for r in ("common", "uncommon", "rare", "unique"):
        body += section(labels[r], len(by.get(r, [])), "".join(by.get(r, [])))
    controls = "".join(f'<span class="tag" data-k="rarity" data-f="{r}">{r}</span>'
                       for r in ("common", "uncommon", "rare", "unique"))
    page("relics.html", "Relics · 遗物", "Passive run relics, grouped by rarity", controls, body, len(items))


# ── Tools (one-time battle consumables) ─────────────────────────────────────
def build_tools():
    items = load_json_dir("content/tools")
    # Tool titles/descs are spread across a few content CSVs — merge them.
    tool_tr = dict(cards_tr)
    for extra in ("ui_loot.csv", "ui_equipment.csv", "ui_build_outpost.csv"):
        tool_tr.update(load_tr(extra))
    tgt_label = {"enemy": "🎯 Target enemy", "self": "🧍 Self", "none": "✦ No target"}
    cards = []
    for tid, d in items:
        en = tool_tr.get(f"TOOL_{tid}_TITLE", {}).get("en", d.get("title", tid))
        zh = tool_tr.get(f"TOOL_{tid}_TITLE", {}).get("zh", "")
        desc = tool_tr.get(f"TOOL_{tid}_DESC", {}).get("zh", "")
        tgt = str(d.get("target", "none"))
        eff = "".join(f"<li>{esc(fmt_effect(e))}</li>" for e in d.get("effects", []))
        search = f"{tid} {en} {zh} {tgt}".lower()
        cards.append(
            f'<div class="card" data-search="{esc(search)}" style="border-left-color:#7fbf7f">'
            f'<h3>{esc(en)} <span class="zh">{esc(zh)}</span></h3>'
            f'<div class="meta"><span class="pill">{esc(tgt_label.get(tgt, tgt))}</span>'
            f'<span class="pill" style="color:#6b6256">{esc(tid)}</span></div>'
            f'<div class="desc">{esc(desc)}</div><ul class="eff">{eff}</ul></div>')
    body = section("Tools 工具", len(cards), "".join(cards))
    page("tools.html", "Tools · 工具",
         "One-time battle consumables — no rarity tiers; held in the backpack, equipped 1 at a time from the character panel",
         "", body, len(items))


# ── Bounties (taken FREE at the Outpost; held board on home base) ──────────
BOUNTY_TIER_COLORS = {"standard": "#9aa3ad", "hard": "#ff6b6b"}
BOUNTY_REWARD_LABELS = {"caps": ("Scrip", "工分", "#ffcf45"),
                        "scrap": ("Scrap", "废料", "#b8ccdb")}


def fmt_bounty_objective(obj):
    """Human text for an objective, reusing the in-game UI_BOUNTY_OBJ_* strings."""
    ty = str(obj.get("type", "?"))
    n = obj.get("count", 1)
    tr = market_tr.get("UI_BOUNTY_OBJ_" + ty.upper(), {})
    en = tr.get("en", "") or f"{cap(ty)} ×{n}"
    zh = tr.get("zh", "")
    fmt = lambda s: s.replace("{n}", str(n))
    return fmt(en), fmt(zh)


def fmt_bounty_reward(reward):
    parts = []
    for k, v in reward.items():
        en, zh, color = BOUNTY_REWARD_LABELS.get(k, (cap(k), "", "#e7ddc8"))
        parts.append(f'<span style="color:{color}">{esc(v)} {esc(en)} {esc(zh)}</span>')
    return " + ".join(parts) or "—"


def build_bounties():
    items = load_json_dir("content/bounties")
    by_tier = {"standard": [], "hard": []}
    for bid, d in items:
        by_tier.setdefault(str(d.get("tier", "standard")), []).append((bid, d))

    def tier_table(tier, rows_src):
        # `price` is a legacy JSON field (taking is free at the outpost) — sort by id.
        rows_src.sort(key=lambda kv: kv[0])
        rows = ""
        for bid, d in rows_src:
            tr = bounty_tr.get(f"BOUNTY_{bid}_TITLE", {})
            en = tr.get("en", d.get("title", bid))
            zh = tr.get("zh", "")
            obj_en, obj_zh = fmt_bounty_objective(d.get("objective", {}))
            c = BOUNTY_TIER_COLORS.get(tier, "#9aa3ad")
            search = f"{bid} {en} {zh} {obj_en} {obj_zh} {tier}".lower()
            rows += (
                f'<tr class="brow" data-search="{esc(search)}" data-tier="{tier}">'
                f'<td class="bid">{esc(bid)}</td>'
                f'<td><span class="bt-zh">{esc(zh)}</span><br><span class="bt-en">{esc(en)}</span></td>'
                f'<td>{esc(obj_zh)}<br><span class="bt-en">{esc(obj_en)}</span></td>'
                f'<td>{fmt_bounty_reward(d.get("reward", {}))}</td>'
                f'<td><span class="pill" style="color:{c};border-color:{c}">{esc(tier)}</span></td></tr>')
        head = ("<tr><th>ID</th><th>Title 名称</th><th>Objective 目标</th>"
                "<th>Reward 奖励</th><th>Tier 层级</th></tr>")
        return f'<table class="btable">{head}{rows}</table>'

    note = ('<div class="bnote">📌 <b>earn_gold 口径</b>：统计一局进行中<b>进入背包的全部工分</b>'
            '(击杀掉落、奖励结算、撤离加成等)；<b>开局初始工分</b>与<b>存档恢复回填的工分</b>不计入。</div>')
    body = note
    for tier, label in [("standard", "Standard 标准契约"), ("hard", "Hard 高难契约")]:
        lst = by_tier.get(tier, [])
        if not lst:
            continue
        body += (f'<div class="section"><h2>{esc(label)} <span class="cnt">({len(lst)})</span></h2></div>'
                 + tier_table(tier, lst))
    controls = "".join(f'<span class="tag" data-k="tier" data-f="{t}">{t}</span>'
                       for t in ("standard", "hard"))
    page("bounties.html", "Bounties · 悬赏契约",
         "Taken at the Outpost — daily 3-contract shelf, ALL free to take; max 3 held, kept until done, instant settle",
         controls, body, len(items))


# ── Random events (the "?" map node) ────────────────────────────────────────
def build_events():
    # Events are scripts (content/events/<id>.gd); the JSON only names the
    # script and the acts. Options and pages are read from the CSV keys.
    items = load_json_dir("content/events")
    ev_tr = load_tr("ui_events.csv")
    cards = []
    for eid, d in items:
        up = eid.upper()
        en = ev_tr.get(f"EVENT_{up}_TITLE", {}).get("en", eid)
        zh = ev_tr.get(f"EVENT_{up}_TITLE", {}).get("zh", "")
        desc = ev_tr.get(f"EVENT_{up}_PAGE_INITIAL", {}).get("zh", "")
        opt_keys = [k for k in ev_tr if k.startswith(f"EVENT_{up}_OPT_")]
        page_keys = [k for k in ev_tr if k.startswith(f"EVENT_{up}_PAGE_") and not k.endswith("_INITIAL")]
        opts = "".join(f'<li><b>{esc(ev_tr[k].get("zh") or ev_tr[k].get("en", ""))}</b></li>' for k in opt_keys)
        pages = "".join(
            f'<li><span style="color:#9c917c;font-size:12px">{esc(k.split("_PAGE_", 1)[1])} → '
            f'{esc(ev_tr[k].get("zh") or ev_tr[k].get("en", ""))}</span></li>' for k in page_keys)
        script_path = os.path.join("content/events", d.get("script", f"{eid}.gd"))
        source = open(script_path, encoding="utf-8").read() if os.path.exists(script_path) else ""
        is_trap = "add_curse" in source
        trap = ('<span class="pill" style="color:#e0584c;border-color:#e0584c">curse-trap</span>'
                if is_trap else "")
        acts = "acts " + ", ".join(str(a) for a in d["acts"]) if d.get("acts") else "all acts"
        c = "#e0584c" if is_trap else "#7fc7d9"
        search = f"{eid} {en} {zh}".lower()
        cards.append(
            f'<div class="card" data-search="{esc(search)}" style="border-left-color:{c}">'
            f'<h3>{esc(en)} <span class="zh">{esc(zh)}</span></h3>'
            f'<div class="meta">{trap}<span class="pill" style="color:#6b6256">{esc(eid)}</span>'
            f'<span class="pill">{len(opt_keys)} options</span><span class="pill">{esc(acts)}</span></div>'
            f'<div class="desc">{esc(desc)}</div><ul class="eff">{opts}{pages}</ul></div>')
    body = section("Random Events 随机事件", len(cards), "".join(cards))
    page("events.html", "Events · 事件",
         'The "?" map node — each presents 2–3 attribute-gated choices',
         "", body, len(items))


# ── Unique set equipment (grouped by slot) + set bonuses ───────────────────
def build_equipment():
    # The catalog is the design surface for authored gear. Generic rarity/slot
    # templates still exist in game data for loot generation, but they are not
    # distinct equipment designs and would only drown out the set pieces here.
    items = [
        (eid, data)
        for eid, data in load_json_dir("content/equipment")
        if data.get("set_id", data.get("set", ""))
    ]
    by = {}
    for eid, d in items:
        en = equip_tr.get(f"EQUIP_{eid}_NAME", {}).get("en", d.get("name", eid))
        zh = equip_tr.get(f"EQUIP_{eid}_NAME", {}).get("zh", "")
        desc = equip_tr.get(f"EQUIP_{eid}_DESC", {}).get("zh") or d.get("description", "")
        rar = str(d.get("rarity", "common")).lower()
        slot = str(d.get("slot", "?"))
        c = RARITY.get(rar, "#9aa3ad")
        setname = d.get("set_id", d.get("set", ""))
        # Equipment rolls its affixes at drop time — show the roll rule, not the dead
        # back-compat `bonuses` baseline. Set pieces roll the 3-affix "set" tier.
        if setname:
            roll_txt = "Rolls 3 affixes (incl. 1 attribute) + set bonus"
        else:
            roll_txt = {
                "common": "Rolls 1 affix (an attribute)",
                "uncommon": "Rolls 2 affixes (incl. 1 attribute)",
                "rare": "Rolls 3 affixes (incl. 1 attribute)",
            }.get(rar, "")
        bl = (
            f"<li>{roll_txt}</li>"
            if roll_txt
            else "".join(f"<li>+{v} {cap(k)}</li>" for k, v in d.get("bonuses", {}).items())
        )
        setline = (f'<div class="meta"><span class="pill" style="color:{RARITY["rare"]}">Set: {esc(cap(setname))}</span></div>'
                   if setname else "")
        search = f"{eid} {en} {zh} {slot} {rar} {setname}".lower()
        by.setdefault(slot, []).append(
            f'<div class="card" data-search="{esc(search)}" data-rarity="{rar}" style="border-left-color:{c}">'
            f'<h3>{esc(en)} <span class="zh">{esc(zh)}</span></h3>'
            f'<div class="meta"><span class="pill">{esc(cap(slot))}</span>{rar_pill(rar)}'
            f'<span class="pill" style="color:#6b6256">{esc(eid)}</span></div>{setline}'
            f'<div class="desc">{esc(desc)}</div><ul class="eff">{bl}</ul></div>')
    body = ""
    for slot in ["head", "chest", "weapon", "hands", "accessory"]:
        if slot in by:
            body += section(f"{cap(slot)} 装备", len(by[slot]), "".join(by[slot]))
    for slot in by:
        if slot not in ["head", "chest", "weapon", "hands", "accessory"]:
            body += section(f"{cap(slot)} 装备", len(by[slot]), "".join(by[slot]))
    # set bonuses
    sets = load_json_dir("content/equipment_sets")
    set_cards = []
    for sid, d in sets:
        tiers = "".join(f"<li><b>{t.get('count')}-piece:</b> {esc(t.get('label',''))}</li>"
                        for t in d.get("tiers", []))
        set_cards.append(
            f'<div class="card" data-search="{esc((sid+" "+d.get("name","")).lower())}" style="border-left-color:{RARITY["rare"]}">'
            f'<h3>{esc(d.get("name",sid))}</h3><div class="desc">{esc(d.get("description",""))}</div>'
            f'<ul class="eff">{tiers}</ul></div>')
    body += section("Set Bonuses 套装效果", len(set_cards), "".join(set_cards))
    controls = "".join(f'<span class="tag" data-k="rarity" data-f="{r}">{r}</span>'
                       for r in ("common", "uncommon", "rare"))
    page(
        "equipment.html",
        "Equipment · 装备",
        "Unique set gear by slot + set bonuses · 仅展示独特套装装备",
        controls,
        body,
        len(items),
    )


# ── Enemies (grouped by required JSON tier) ─────────────────────────────────
ENEMY_TIERS = [
    ("minion", "Minions 杂兵"),
    ("normal", "Normal 普通"),
    ("heavy", "Heavy 重型"),
    ("elite", "Elites 精英"),
    ("boss", "Bosses 首领"),
]
ENEMY_TIER_COLORS = {
    "minion": "#9aa3ad",
    "normal": "#4fb0ff",
    "heavy": "#ffcf45",
    "elite": "#c77dff",
    "boss": RARITY["boss"],
}


def fmt_move(a):
    t = a.get("type", "")
    amt = a.get("amount")
    lbl = a.get("label", "")
    parts = {
        "attack": f"Attack {amt}", "attack_all": f"Attack ALL {amt}",
        "attack_status": f"Attack {amt} + {cap(a.get('status',''))} {a.get('stacks',1)}",
        "block": f"Block {amt}", "heal": f"Heal {amt}",
        "buff_self": f"Buff self: {cap(a.get('status',''))} {a.get('stacks',1)}",
        "telegraph": "Telegraph (wind-up)",
        "summon": f"Summon: {', '.join(a.get('enemy_ids',[]))}",
    }
    base = parts.get(t, cap(t))
    flags = " ⚡interruptible" if a.get("interruptible") else ""
    return f"{esc(lbl)}  —  {esc(base)}{flags}"


def enemy_block(eid, d, tier):
    en = enemy_tr.get(f"ENEMY_{eid}_NAME", {}).get("en", d.get("name", eid))
    zh = enemy_tr.get(f"ENEMY_{eid}_NAME", {}).get("zh", "")
    hp = d.get("max_health", "?")
    c = ENEMY_TIER_COLORS.get(tier, "#9aa3ad")
    moves = "".join(f"<li>{fmt_move(a)}</li>" for a in d.get("action_pattern", []))
    ph = ""
    for p in d.get("phases", []):
        below = int(float(p.get("hp_below", 0)) * 100)
        oe = "".join(f"<li>⤷ on enter: {fmt_move(a)}</li>" for a in p.get("on_enter", []))
        pm = "".join(f"<li>{fmt_move(a)}</li>" for a in p.get("action_pattern", []))
        ph += f'<li style="color:{c}"><b>Phase @ HP &lt; {below}%</b></li>{oe}{pm}'
    tier_pill = f'<span class="pill" style="color:{c};border-color:{c}">{esc(tier.upper())}</span>'
    search = f"{eid} {en} {zh} {tier}".lower()
    return (f'<div class="card" data-search="{esc(search)}" style="border-left-color:{c}">'
            f'<h3>{esc(en)} <span class="zh">{esc(zh)}</span></h3>'
            f'<div class="meta"><span class="pill hp">❤ {esc(hp)} HP</span>{tier_pill}'
            f'<span class="pill" style="color:#6b6256">{esc(eid)}</span></div>'
            f'<ul class="eff">{moves}{ph}</ul></div>')


def build_enemies():
    items = load_json_dir("content/monsters")
    by_tier = {tier: [] for tier, _label in ENEMY_TIERS}
    for eid, d in items:
        by_tier.setdefault(str(d.get("tier", "normal")), []).append((eid, d))
    body = ""
    for tier, label in ENEMY_TIERS:
        group = by_tier.get(tier, [])
        group.sort(key=lambda kv: kv[1].get("max_health", 0))
        body += section(label, len(group), "".join(enemy_block(e, d, tier) for e, d in group))
    editor = '<a class="tag" href="enemy-editor.html">打开敌人动作编辑器</a>'
    page("enemies.html", "Enemies · 敌人", "All enemies + boss phases, grouped by tier", editor, body, len(items))
    build_enemy_editor()


# ── Keyword glossary ────────────────────────────────────────────────────────
STATUS_COLORS = {
    "short_circuit": "#33e8ff", "burn": "#ff7a2e", "poison": "#b4df56",
    "weak": "#b380e6", "vulnerable": "#f27333",
    "stun": "#f2f24d",
    "regen": "#4dffa6", "thorns": "#b3bfcc", "frail": "#9980b3", "intangible": "#99f2ff",
    "metallicize": "#b8ccdb", "feel_no_pain": "#8cccf2",
    "hot_streak": "#ff9640", "all_in": "#ff5470", "deadeye": "#ffe657", "overload_protocol": "#33e8ff",
    "covering_reload": "#6fb3e0", "reactive_plating": "#75d1f0", "loaded": "#ffb33d", "bullet": "#e8c860",
}
STATUSES = ["short_circuit", "burn", "poison", "weak", "vulnerable", "stun",
            "regen", "thorns", "frail", "intangible",
            "metallicize", "feel_no_pain",
            "hot_streak", "all_in", "deadeye", "overload_protocol", "covering_reload", "reactive_plating",
            "loaded", "bullet"]


def kw_card(name_en, name_zh, desc_en, desc_zh, color, ident=""):
    search = f"{name_en} {name_zh} {ident}".lower()
    return (f'<div class="kwc" data-search="{esc(search)}" style="border-left-color:{color}">'
            f'<h3 style="color:{color}">{esc(name_zh) or esc(name_en)} '
            f'<span class="en">{esc(name_en)}</span></h3>'
            f'<p>{esc(desc_en)}</p><p class="zhd">{esc(desc_zh)}</p></div>')


def build_keywords():
    body = []
    # Statuses
    cards = []
    for s in STATUSES:
        up = s.upper()
        nm = combat_tr.get(f"UI_COMBAT_STATUS_{up}", {})
        ds = combat_tr.get(f"UI_COMBAT_STATUS_{up}_DESC", {})
        cards.append(kw_card(nm.get("en", cap(s)), nm.get("zh", ""),
                             ds.get("en", ""), ds.get("zh", ""),
                             STATUS_COLORS.get(s, "#9c917c"), s))
    body.append(f'<div class="section"><h2>Status Effects 状态效果 <span class="cnt">({len(cards)})</span></h2></div>'
                f'<div class="kw">{"".join(cards)}</div>')
    # Card keywords
    kw = []
    ex = battle_tr.get("UI_BATTLE_KEYWORD_EXHAUST", {})
    re = battle_tr.get("UI_BATTLE_KEYWORD_RETAIN", {})
    kw.append(kw_card("Exhaust", "消耗", "The card is removed from the deck for the rest of the combat after it's played.",
                      "打出后,该卡在本场战斗中被移除(不再回到牌库)。", "#cfa9ff", "exhaust"))
    kw.append(kw_card("Retain", "保留", "The card is NOT discarded at end of turn — it stays in your hand.",
                      "回合结束时不弃掉,保留在手牌中。", "#9ec1ff", "retain"))
    kw.append(kw_card("Replay", "重放", "When you play this card, its effects trigger 1 extra time per Replay stack (Replay 1 = it fires twice). Granted by Double-Fire Clip.",
                      "打出这张牌时，其效果按「重放」层数额外触发一次（重放 1 = 触发两次）。来源：双发弹夹。", "#3bc7eb", "replay"))
    kw.append(kw_card("Overload", "过载", "Remove all Short Circuit from every enemy and deal each enemy 1 damage per stack removed.",
                      "移除场上所有敌人的全部短路，并对每个敌人造成等同于其移除层数的伤害。", "#33e8ff", "overload"))
    body.append(f'<div class="section"><h2>Card Keywords 卡牌关键词 <span class="cnt">({len(kw)})</span></h2></div>'
                f'<div class="kw">{"".join(kw)}</div>')
    # Attributes
    attrs = [
        ("Strength", "力量", "Each point adds +1 to attack-card damage.", "每点 +1 攻击牌伤害。", "#ff8033"),
        ("Constitution", "体质", "Each point adds +1 to Block gained.", "每点 +1 获得的格挡。", "#4da6ff"),
        ("Intelligence", "智力", "Each point: +1 to the stacks of every status you apply; +8% tool effects.", "每点:你施加的每个状态层数 +1;并提升工具效果 +8%。", "#b366ff"),
        ("Luck", "幸运", "Each point: +2% crit chance, +1.5% loot rarity, +chance to find tools/equipment.", "每点:+2% 暴击、+1.5% 战利品稀有度、+发现工具/装备几率。", "#ffe14d"),
        ("Charm", "魅力", "Each point: -2% shop prices (to -40%); -4% level-up XP cost (to -40%); gates some event options.", "每点:-2% 商店价格(最低 -40%);-4% 升级所需经验(最低 -40%);解锁部分事件选项。", "#ff80c4"),
    ]
    ac = [kw_card(e, z, de, dz, c, e.lower()) for e, z, de, dz, c in attrs]
    body.append('<div class="section"><h2>Attributes 属性 <span class="cnt">(5)</span></h2></div>'
                f'<div class="kw">{"".join(ac)}</div>')
    total = len(STATUSES) + len(kw) + len(attrs)
    page("keywords.html", "Keywords · 关键词", "Statuses, card keywords & attributes",
         "", "".join(body), total)


# ── Affixes (parsed from the runtime affix pool) ────────────────────────────
def _affix_text(affix_type, value):
    key = "UI_AFFIX_" + affix_type.upper()
    tr = uiequip_tr.get(key, {})
    en = tr.get("en", "") or ("%+d %s" % (value, cap(affix_type)))
    zh = tr.get("zh", "")
    fmt = lambda s: s.replace("{value}", str(value)).replace("{abs}", str(abs(value)))
    return fmt(en), fmt(zh)


def build_affixes():
    import re
    with open(os.path.join(ROOT, "core", "meta", "affixes.gd"), encoding="utf-8") as source:
        src = source.read()

    def parse_block(name):
        m = re.search(name + r"\s*:=\s*\[(.*?)\]", src, re.S)
        if not m:
            return []
        return [(t, int(v)) for t, v in
                re.findall(r'\{"type":\s*"([^"]+)",\s*"value":\s*(-?\d+)\}', m.group(1))]

    positive = parse_block("POSITIVE")
    curse = parse_block("CURSE")
    cm = re.search(r'AFFIX_COUNT\s*:=\s*\{([^}]*)\}', src)
    count_rule = cm.group(1).strip() if cm else "common:1, uncommon:2, rare:2"

    def affix_card(t, v, curse_flag):
        en, zh = _affix_text(t, v)
        color = "#e0584c" if curse_flag else "#5fd06a"
        search = ("%s %s %s" % (t, en, zh)).lower()
        return (f'<div class="kwc" data-search="{esc(search)}" style="border-left-color:{color}">'
                f'<h3 style="color:{color}">{esc(zh) or esc(en)} <span class="en">{esc(en)}</span></h3>'
                f'<div class="meta"><span class="pill" style="color:#6b6256">{esc(t)}</span>'
                f'<span class="pill">value {esc(v)}</span></div></div>')

    body = []
    note = (f'<div class="section"><h2>Positive Affixes 正向词条 '
            f'<span class="cnt">({len(positive)}) · roll count by rarity: {esc(count_rule)} '
            f'(cursed = +1 positive + 1 curse)</span></h2></div>')
    body.append(note)
    body.append('<div class="kw">' + "".join(affix_card(t, v, False) for t, v in positive) + "</div>")
    body.append(f'<div class="section"><h2>Curse Affixes 诅咒词条 <span class="cnt">({len(curse)}) · '
                f'high-ascension cursed gear: 1 curse + up to 3 positives</span></h2></div>')
    body.append('<div class="kw">' + "".join(affix_card(t, v, True) for t, v in curse) + "</div>")
    page("affixes.html", "Affixes · 词条",
         "Equipment affixes — rolled per item by rarity (common 1 / uncommon 2 / rare 2 + set)",
         "", "".join(body), len(positive) + len(curse))


# ── Combined single-page index (left-side tabs) ─────────────────────────────
INDEX_STYLE = """
.app{display:flex;min-height:100vh}
.side{position:sticky;top:0;align-self:flex-start;height:100vh;overflow:auto;width:215px;flex:0 0 215px;background:linear-gradient(180deg,#1d1812,#141009);border-right:2px solid var(--line);padding:14px 10px;display:flex;flex-direction:column;gap:4px}
.brand{color:var(--gold);font-weight:700;font-size:14px;padding:4px 8px 12px;border-bottom:1px solid var(--line);margin-bottom:8px;line-height:1.35}
.side-link{display:flex;justify-content:space-between;align-items:center;color:var(--dim);text-decoration:none;font-size:14px;padding:8px 10px;border-radius:7px;cursor:pointer;border:1px solid transparent;user-select:none}
.side-link:hover{background:var(--panel);color:var(--txt)}
.side-link.active{background:var(--gold);color:#13100c;border-color:var(--gold);font-weight:600}
.side-link .cnt{font-size:11px;opacity:.75}
.side .sq{margin-top:auto;width:100%;background:#0e0b07;border:1px solid var(--line);color:var(--txt);padding:8px 10px;border-radius:8px;font-size:13px}
.content{flex:1;min-width:0}
.panel{display:none}
.panel.on{display:block}
.panel-head{position:sticky;top:0;background:linear-gradient(180deg,#1d1812,#171309);border-bottom:2px solid var(--line);padding:14px 28px;z-index:10}
.panel-head h2{margin:0;color:var(--gold);font-size:20px}
.panel-head .sub{color:var(--dim);font-size:12px;margin-top:3px}
.panel-head .bar{margin-top:10px}
"""

INDEX_JS = """
const q=document.getElementById('gq');
function panelOn(){return document.querySelector('.panel.on');}
function applyFilter(){
  const p=panelOn(); if(!p)return;
  const t=(q?q.value:'').toLowerCase();
  const af=p.querySelector('.tag.active');
  const f=af?af.dataset.f:''; const fk=af?af.dataset.k:'';
  p.querySelectorAll('.card,.kwc,.brow').forEach(c=>{
    const okt=!t||(c.dataset.search||'').includes(t);
    const okf=!f||(c.dataset[fk]===f);
    c.style.display=(okt&&okf)?'':'none';
  });
}
document.querySelectorAll('.side-link').forEach(a=>a.addEventListener('click',()=>{
  document.querySelectorAll('.side-link').forEach(x=>x.classList.remove('active'));
  a.classList.add('active');
  document.querySelectorAll('.panel').forEach(pp=>pp.classList.remove('on'));
  const tgt=document.getElementById('tab-'+a.dataset.tab);
  if(tgt)tgt.classList.add('on');
  applyFilter();
}));
if(q)q.addEventListener('input',applyFilter);
document.querySelectorAll('.tag').forEach(tag=>tag.addEventListener('click',()=>{
  const p=tag.closest('.panel');
  const was=tag.classList.contains('active');
  p.querySelectorAll('.tag').forEach(t=>t.classList.remove('active'));
  if(!was)tag.classList.add('active');
  applyFilter();
}));
"""


def build_index():
    by_file = {p["file"]: p for p in PAGES}
    side = ['<div class="brand">🗂 游戏图鉴 · 数值总览</div>']
    panels = []
    first = True
    for f, label in CATEGORY_ITEMS:
        p = by_file.get(f)
        if not p:
            continue
        tab = f[:-5]  # strip ".html"
        side.append(
            '<a class="side-link%s" data-tab="%s">%s<span class="cnt">%d</span></a>'
            % (" active" if first else "", tab, esc(label), p["count"]))
        panels.append(
            '<section class="panel%s" id="tab-%s">'
            '<div class="panel-head"><h2>%s</h2>'
            '<div class="sub">%s · %d entries</div>'
            '<div class="bar">%s</div></div>%s</section>'
            % (" on" if first else "", tab, esc(p["title"]), esc(p["subtitle"]),
               p["count"], p["controls"], p["body"]))
        first = False
    html = (
        '<!DOCTYPE html><html lang="zh"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        '<title>Catalog · 游戏图鉴总览</title><style>%s%s</style></head><body>'
        '<div class="app"><nav class="side">%s'
        '<input id="gq" class="sq" type="search" placeholder="Search / 搜索…"></nav>'
        '<main class="content">%s</main></div>'
        '<script>%s</script></body></html>'
        % (STYLE, INDEX_STYLE, "".join(side), "".join(panels), INDEX_JS))
    with open(os.path.join(OUT, "index.html"), "w", encoding="utf-8") as fh:
        fh.write(html)
    print("wrote index.html (%d tabs)" % len(panels))


build_cards()
build_relics()
build_tools()
build_bounties()
build_equipment()
build_enemies()
build_events()
build_affixes()
build_keywords()
build_index()
print("Done ->", OUT)
