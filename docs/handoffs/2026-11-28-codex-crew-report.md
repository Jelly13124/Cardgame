# 飞船船员重绘报告 · 2026-11-28

三位船员共用薄荷绿制服、黄色领口和带薄荷绿底条的空白胸牌。医生和铁匠覆盖原路径，店员另存为新素材。两项首稿通过，一项在第二稿通过。

| 文件 | 状态 | 验收记录 |
| --- | --- | --- |
| [npc_cyber_doctor.png](../../run_system/assets/images/ui/clinic/npc_cyber_doctor.png) | done | 1024 × 1536 RGBA。独眼上弯的眼睑、举起的后爪、心电平板和朝右摊开的手掌都清楚可见。双脚落在 y = 1440。 |
| [forge_blacksmith_workbench.png](../../run_system/assets/images/ui/forge/forge_blacksmith_workbench.png) | done | 1004 × 1566 RGBA。在 210 × 330 像素下仍能辨认半垂的双眼、不等大的护目镜和两枚獠牙。锤子举在画面左侧，右手把工件压在带青色灯条的砧台上，接触处只有一颗火花。 |
| [npc_shop_clerk.png](../../run_system/assets/images/ui/market/npc_shop_clerk.png) | retried | 1024 × 1536 RGBA。第二稿把胸牌底条改为薄荷绿，与商品罐的青色环区分。大黄眼、下垂长鼻和一颗歪牙保留。按 456 × 869 槽位居中裁切，罐子、右侧手掌和双脚均完整。 |
| [船员对照图](../art/previews/ui-v2-N-crew.png) | done | 1972 × 3292。由上到下为医生、铁匠、店员。左列取自 Git HEAD `3bc544f2`，中列是新图，右列是人物叠在对应舱室左侧三分之一的合成预览。人物在右列依次高 620、300、620 像素。 |

三张图均在黑、白底检查透明边缘。人物可见范围逐张核对，店员通过居中裁切检查，医生也通过 440 × 710 和 470 × 710 两种槽位的裁切检查。九格预览已逐像素核对，飞船房间、Cowboy Bill 和行星商人的 PNG 均与开工版本一致。旧店员取自原始 [npc_mutant_vendor.png](../../run_system/assets/images/ui/market/npc_mutant_vendor.png)。

医生和铁匠沿用游戏已读取的素材路径。船上商店目前给店员留了 456 像素宽的空位，新贴图仍待界面接入。[商店布局](../../ui/base/market_screen.gd#L124)

## 项目验证

`python tools/check_missing_art.py` 报告缺失 0 项。工作区副本设置 `GODOT_BIN`，用 Godot 4.7.2 运行 `tools/run_tests.ps1`。三张纹理均已成功导入，导入记录的源文件 MD5 与交付 PNG 一致。工作区另出现了 Godot 为店员和对照图生成的 `.import` 元数据。

| 测试副本 | 轮次 | 脚本输出 | 结果 |
| --- | --- | --- | --- |
| 交付时的工作区 | 1–3 | `passed=83 failed=1 xfail=0 xpass=0` | 洗牌后飞行卡牌的位置断言。 |
| 同步同期主菜单改动后的工作区 | 1 | `passed=83 failed=1 xfail=0 xpass=0` | 敌人待机呼吸断言。 |
| 单独运行的最新副本 | 1 | `passed=84 failed=0 xfail=0 xpass=0` | 84/84，通过，脚本退出码 0。 |

最后通过的一轮同时通过启动冒烟测试、工具单测和架构分层检查。洗牌与待机呼吸两项均在此前轮次间出现过不同结果，洗牌断言在上一轮美术重构的原始版本上也能复现。[洗牌断言](../../tests/combat_flow_regression_test.gd#L186) · [待机呼吸断言](../../tests/battle_feel_test.gd#L115) · [上次复现记录](2026-11-28-codex-overnight-report.md#godot-回归测试)


## 出图记录

使用内置 ImageGen。每次出图都附旧角色、`rust_brute_attack_0.png`、`trash_robot_attack_0.png` 和对应的现有舱室。铁匠和店员另外参考了医生胸牌的局部。[船员交接文档](2026-11-28-codex-ship-crew-prompt.md)

<details>
<summary>展开三张成图使用的提示词</summary>

三张各使用下列共用段落，再接对应的角色段落。

```text
Use case: identity-preserve. Deliver a single isolated full-body production sprite for an original 2D adult sci-fi TV cartoon game. Reference 1 is the existing character, the identity, body plan, and pose to preserve. References 2 and 3 (rust brute and trash robot) set the drawing style ONLY: hand-inked warm near-black #1a100a contours with a little organic variation, sparse thinner inner lines, broad matte flat fills and one hard-edged lower-right cel shadow per material. Reference 4 is the character's actual ship room, use only for material and palette. The figure must read against that room. The company buys cheap rounded off-white #dfe5e3 / light-grey #c9d2cf plastic, mint #8fd9a8 uniforms, yellow #f2cf45 trim, with #5fe3d6 only for small functional accents. All crew have the identical horizontally oriented blank company ID: a small plain light-grey card, narrow horizontal mint stripe along the bottom, one thin ink outline, no writing, markings or lanyard. Keep the adult, off-kilter anatomy of our own source. Flat ink and two tones, no shiny streaks, gradient, bloom, texture, surface wear, tears, patches, straps of leather, junk pouches, labels, text, numbers, or logos. Actual transparent alpha outside the silhouette and in gaps; no floor, ground shadow, scenery, border or checkerboard. All feet, hands and specific props fully visible with breathing room.
```

**医疗机器人**

```text
Character 1: the medical bot. Preserve its instantly identifiable tall, spindly build, its cylindrical round camera head in three-quarter view aimed SCREEN RIGHT, sole large cyan lens, short antenna, same body mechanics and friendly presentation. A curved smiling eyelid over the lens makes it look comically eager to be of service. No mouth, no extra eyes. Exactly the THREE functional arms of the original: screen-left BACK arm has a raised open two-pronged claw; screen-left FRONT arm bends to cradle a slate across the waist; screen-right arm turns its open palm upward toward the empty right side. Keep each arm visually separate and connected as in the source. Tablet has a simple dark face showing exactly one small teal heartbeat trace. New smooth off-white head, limbs, round joints, shoes; muted grey connectors. A clean mint short-sleeved scrub tunic with yellow collar replaces the apron. Plain white medical cross on chest, small shared badge beside it, both visible above the tablet. No patches, pockets of tools, buckles, pencils or head scratch. Long slim articulated legs with two planted feet. Full-height portrait composition for 1024x1536. Keep the whole silhouette, including claw, antenna and presenting fingertips, within x=120..900, y=100..1460, feet at y~1440. Center the full figure as a moderately narrow silhouette, elbows bent; ink line readable when shown at 470x710.
```

**工坊铁匠**

```text
Character 2: workshop smith. Preserve this specific stocky GREEN goblin and composition in reference 1. Compact front-facing full-body stance, bald broad head and round nose, a big circular goggle over the eye on screen left and a smaller round goggle on screen right, two little upright ivory tusks outside the corners of a flat mouth. Keep the asymmetry of the dark-rimmed teal goggles, shoulders, stubby legs and big green hands so his former customers recognize him. Half-lowered lids visible through flat muted teal lenses and a level, unimpressed mouth express overtime fatigue. Clean grey goggle strap. One to three big skin spots total. No white reflection stripes or specular gloss. Screen-left hand holds the raised hammer; this hammer has one chunky light-grey rectangular head, mint grip. The other bare hand steadies one short workpiece on the anvil in front of his body. Exactly ONE compact flat orange-yellow four-point spark star at the energized tip where the workpiece touches the anvil. Keep hands visually separate from spark. Mint company coverall with a yellow collar (visible sleeve and pant leg, no apron); bare forearms, no bracer. The shared small blank ID goes on the chest. Additional reference 5 is a crop of the already approved crew badge; repeat this exact plain design, without incorporating its surrounding clothing. One large familiar ANVIL silhouette with a long horn, top face and broad pedestal, made of smooth mass-produced light-grey plastic with one slim teal strip inset along the upper face. No screen, bolts, dark cast iron, tools on floor, or extra effects. Full figure and anvil fully contained, front view; only feet peeking around the anvil. Portrait 1004x1566, reserve x70..950 y120..1450 for the entire facing figure and workbench. Chunky graphic silhouette readable at 210x330, broad shape decisions, only the listed features. No ground shadow.
```

**商店店员**

```text
Character 3: the ship shop clerk, the same original green mutant vendor in reference 1 wearing a new company outfit. Preserve his conspicuously huge ROUND YELLOW near eye with a black pupil, little hooded far-eye sliver as on the source, distinctive long beaky DROOPING nose, original ear and jaw profile, three-quarter view facing RIGHT. Use a faintly lowered tired lid on the giant eye while the mouth strains into a wide customer-service grin. Exactly ONE crooked ivory snaggle tooth hangs in the otherwise simple dark mouth; keep it an adult, uneasy sales smile. Lanky body, thin rubbery arms, head slightly forward like the old vendor, retain his green cartoon feet. Company mint polo with a single yellow collar above clean light-grey trousers, plain hems; small company mint visor cap with a yellow brim pointing right (open crown). Small common blank company ID on chest; reference 5 contains the previous clerk draft at left and an enlarged actual medical employee badge at right. Keep the clerk from the left, matching the badge on the right. Hand on SCREEN LEFT holds a small rounded off-white product canister upright near shoulder height. It has one neat teal band and a plain closed flush cap, NO glass, potion, cork, label or printing. The OTHER hand on SCREEN RIGHT is empty and opens upward with fingers directed to the right-hand shelves. Follow these new hand positions even though the old vendor held a vial on the opposite side. Both elbows bent and close to the ribs to keep the presentation narrow and tall, arms not flung wide. Pose the canister and palm close enough to the torso that both fit in the center two thirds of the picture. One full-body transparent sprite with visor to toes visible. Portrait 1024x1536. Figure entirely within x170..850, y120..1460, feet near y1440, for a narrow vertically cropped slot. No bandana, red, leather, patches, bag, or extra props. Keep the workaday silhouette and smaller, less saturated outfit than the old bright potion.
Revision of the LEFT-hand figure in reference 5 only. Make only the badge stripe change: match the reference badge's visibly green, pastel spearmint bottom stripe (approximately RGB 116,197,153); it belongs to the uniform's green family. Keep a visibly different blue-teal band on the merchandise canister. It is important the two bands are different colors. Keep the blank cream-grey upper badge, small rounded ink rectangle. Keep the pose, single snaggle tooth, half-lidded round giant yellow eye and all the other art from the earlier draft. Draw just the one isolated full-body clerk on actual transparent alpha; no side sample or reprinted reference board.
```

</details>
