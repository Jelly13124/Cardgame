# 2026-11-28 过夜美术重构报告

交付 **46 个游戏 PNG**，其中 43 个覆盖原路径，3 个是新增的行星图。43 项 `done`，3 项 `retried`，0 项 `failed`。卡牌的旧图取自开工时的 Git HEAD `f3999184`。

## M1 · 17 张卡牌重新构图

| 文件 | 状态 | 画面与验收记录 |
| --- | --- | --- |
| [all_in.png](../../battle_scene/assets/images/cards/player/all_in.png) | done | 瓶盖筹码推到桌心，左边保留平放的左轮和两张背面朝上的牌。 |
| [brace.png](../../battle_scene/assets/images/cards/player/brace.png) | done | 木撑顶住插在沙里的盾板，板面只有一处发亮的弹痕。 |
| [cowardice.png](../../battle_scene/assets/images/cards/player/cowardice.png) | done | 一条白布系在弯曲的枪管上，持枪者藏在岩石后方。 |
| [defend.png](../../battle_scene/assets/images/cards/player/defend.png) | done | 地面发射器投出青色屏障，一枚子弹停在接触点。 |
| [dissect.png](../../battle_scene/assets/images/cards/player/dissect.png) | done | 垃圾机器人的黄壳、单镜头和钳臂与第 0 帧对应，探针伸进敞开的胸舱。 |
| [focus.png](../../battle_scene/assets/images/cards/player/focus.png) | done | 黄铜望远镜的镜片占据画面中央，橙色十字线映在玻璃内。 |
| [hot_streak.png](../../battle_scene/assets/images/cards/player/hot_streak.png) | done | 发热的弹巢在半空旋转，一缕烟从弹孔上方升起。 |
| [limit_break.png](../../battle_scene/assets/images/cards/player/limit_break.png) | done | 斜入画面的枪管缠着红热线圈，两股蒸汽和一道电弧集中在过热处。 |
| [load_up.png](../../battle_scene/assets/images/cards/player/load_up.png) | done | 两枚黄铜快速装弹器落向木箱，箱盖上的两块阴影交代了高度。 |
| [lucky_streak.png](../../battle_scene/assets/images/cards/player/lucky_streak.png) | done | 准星落在栅栏柱顶的铁罐中央，保留瞄准镜边缘。 |
| [panic.png](../../battle_scene/assets/images/cards/player/panic.png) | done | 弯杆上的红橙色警示灯旋转，短震动线贴着灯罩。 |
| [purge.png](../../battle_scene/assets/images/cards/player/purge.png) | done | 喷罐从画缘伸入，废料鼠在一团绿雾前眯眼咳嗽，保留红领巾和护肩。 |
| [radiation_dust.png](../../battle_scene/assets/images/cards/player/radiation_dust.png) | done | 黄昏沙地上有一股黄绿色尘旋，半埋的菱形警示牌留空。 |
| [smoke_step.png](../../battle_scene/assets/images/cards/player/smoke_step.png) | done | 脚印由近及远，在一团灰烟前中止。 |
| [stun_baton.png](../../battle_scene/assets/images/cards/player/stun_baton.png) | retried | 第 3 稿修正了重复瞳孔，猎犬两眼内聚，电棍轻触护肩。 |
| [sweep_arc.png](../../battle_scene/assets/images/cards/player/sweep_arc.png) | done | 一道青色月牙贴地掠过，扬沙沿同一弧线收拢。 |
| [weak_strike.png](../../battle_scene/assets/images/cards/player/weak_strike.png) | done | 单条弹迹击中荒地杀手持棍的手臂，手腕和木棍向下垂。 |

## M2 · 14 张卡牌调整背景

除 `chain_link` 按要求重绘拔枪动作外，其余 13 张均使用原图保护前景。将原始主体内部的像素合回黄昏或暖棕色新背景，保留旧图的观察角度、机械结构和局部配色。

| 文件 | 状态 | 画面与验收记录 |
| --- | --- | --- |
| [arc_flash.png](../../battle_scene/assets/images/cards/player/arc_flash.png) | done | 电弧、双极柱和橙色透镜沿用原构图，云层转为赭色雷雨暮空。 |
| [brace_protocol.png](../../battle_scene/assets/images/cards/player/brace_protocol.png) | done | 三角护盾和青色核心保留，工坊墙、管道和地面转为暖棕。 |
| [chain_link.png](../../battle_scene/assets/images/cards/player/chain_link.png) | done | 移除 Bill 的手臂、围巾和外套，左轮沿橙色弧线旋出皮枪套。 |
| [charged_shot.png](../../battle_scene/assets/images/cards/player/charged_shot.png) | done | 保留斜向线圈枪管、青色腔体和弹头，月亮与右侧岩台改为暖色。 |
| [corrode.png](../../battle_scene/assets/images/cards/player/corrode.png) | done | 保留绿酸、三滴酸液和被腐蚀的枢轴，背景改为赭黄天空与锈红岩台。 |
| [covering_reload.png](../../battle_scene/assets/images/cards/player/covering_reload.png) | done | 沿用俯视角、装弹机构和前方掩体，背墙转为棕色。 |
| [deflector.png](../../battle_scene/assets/images/cards/player/deflector.png) | done | 反射碟、命中点和弯折光迹保留，远景改为黄昏的岩台与沙地。 |
| [hemorrhage.png](../../battle_scene/assets/images/cards/player/hemorrhage.png) | done | 保留星形导电器、橙色枢轴和青色闪电，云幕改为暖褐色。 |
| [kinetic_baffle.png](../../battle_scene/assets/images/cards/player/kinetic_baffle.png) | done | 挡板、弹着点和青色卡片的关系保留，设备墙改为暖棕。 |
| [leaking_wealth.png](../../battle_scene/assets/images/cards/player/leaking_wealth.png) | done | 保持俯视，六枚瓶盖从补丁钱袋落向格栅，底色改为棕色地面。 |
| [rebar_wave.png](../../battle_scene/assets/images/cards/player/rebar_wave.png) | done | 保留挡板、来袭火线和青色反击波，峡谷从深紫转为赭黄与锈红。 |
| [siphon.png](../../battle_scene/assets/images/cards/player/siphon.png) | done | 保留夹钳、护板和弹簧钩，绿天与紫色地面转为沙漠暮色。 |
| [spiked_guard.png](../../battle_scene/assets/images/cards/player/spiked_guard.png) | done | 保留尖刺轮和左侧触须，月色与地平线改为暖褐晚霞。 |
| [venom_coat.png](../../battle_scene/assets/images/cards/player/venom_coat.png) | done | 保留俯视的五刃装置、青色核心与局部火花，室内墙地改为暖棕。 |

## K · 飞船、标题和行星

四间工作舱的侧边道具按 1920 × 1080 的界面区域裁切。三颗行星的轮廓占 448 × 448 像素，在 512 × 512 透明画布上居中。舰桥使用已批准的参考原图。

| 文件 | 状态 | 画面与验收记录 |
| --- | --- | --- |
| [medical.png](../../run_system/assets/images/ship/rooms/medical.png) | done | 两侧各露出一台带玻璃罩和打印床的身体打印舱，中央给医疗面板留白。 |
| [shop.png](../../run_system/assets/images/ship/rooms/shop.png) | done | 左缘为货架，右缘为自动售货柜，中央墙面留给商店界面。 |
| [workshop.png](../../run_system/assets/images/ship/rooms/workshop.png) | done | 左侧工作台与右侧折叠机械臂构成房间特征，操作面板区域保持平静。 |
| [storage.png](../../run_system/assets/images/ship/rooms/storage.png) | done | 左侧两只周转箱叠放，右侧露出储物柜，薄荷色仅用于边条。 |
| [planet_select.png](../../run_system/assets/images/ship/rooms/planet_select.png) | done | 星点与两条淡轨道集中于左侧，右侧信息区留暗。 |
| [planet_0.png](../../run_system/assets/images/ship/planets/planet_0.png) | done | 橙色沙漠星以两片峡谷地貌呼应舰桥舷窗里的锈镇。 |
| [planet_1.png](../../run_system/assets/images/ship/planets/planet_1.png) | retried | 第 2 稿改为一片浅海岸线和一座小岛，与淡紫星的条带轮廓区分。 |
| [planet_2.png](../../run_system/assets/images/ship/planets/planet_2.png) | done | 淡紫地表带有两条弯曲色带，右下方为硬边阴影。 |
| [bottlecap_hunter_start_background_1920.png](../../run_system/assets/images/ui/start_screen/bottlecap_hunter_start_background_1920.png) | done | 舷窗和橙色星球移到右侧，左侧墙面为标题和菜单留白。 |

## L · 废料货币和飞船页签

| 文件 | 状态 | 画面与验收记录 |
| --- | --- | --- |
| [scrap.png](../../run_system/assets/images/home/currency/scrap.png) | done | 弯折金属板配一颗六角螺栓，缩到 40 像素仍能与圆形瓶盖区分。 |
| [tab_medical.png](../../run_system/assets/images/ship/ui/tab_medical.png) | done | 锥形烧瓶、青色液面和医疗十字在 40 像素下清楚可辨。 |
| [tab_shop.png](../../run_system/assets/images/ship/ui/tab_shop.png) | done | 薄荷色购物袋配黄色提手，提手内侧保留透明孔。 |
| [tab_bridge.png](../../run_system/assets/images/ship/ui/tab_bridge.png) | retried | 第 2 稿改为正面双窗穹顶，加粗外轮廓，使其在 40 像素下与其余页签相称。 |
| [tab_workshop.png](../../run_system/assets/images/ship/ui/tab_workshop.png) | done | 浅灰扳手斜压在薄荷色齿轮上，扳手开口与齿缘在 40 像素下清楚可辨。 |
| [tab_storage.png](../../run_system/assets/images/ship/ui/tab_storage.png) | done | 上下两只货箱错开，箱盖与箱身在小尺寸下仍能分辨。 |

## 验收图

四张图都按任务单顺序排列。卡牌每行两组，每组左侧为 HEAD 旧图，右侧为本次交付。图中只放画面，文件名与上表对应。

| 预览图 | 状态 | 阅读方式 |
| --- | --- | --- |
| [M1 卡牌前后对照](../art/previews/ui-v2-M1.png) | done | 17 组，每幅保留 512 × 320 原尺寸。 |
| [M2 卡牌前后对照](../art/previews/ui-v2-M2.png) | done | 14 组，每幅保留 512 × 320 原尺寸。 |
| [飞船与行星](../art/previews/ui-v2-K-rooms.png) | done | 前三行依次为医疗舱与商店、工坊与仓库、星图与标题。最后一行依次为锈镇、深海罐头厂和剧本星。 |
| [货币与页签](../art/previews/ui-v2-L.png) | done | 从左至右为瓶盖参照、废料、医疗、商店、舰桥、工坊、仓库。上排原尺寸，下排 40 × 40，中灰底。 |

## 文件校验与游戏接入

- 清单中的 37 个 RGB 和 9 个 RGBA 文件均已解码，路径、尺寸与色彩模式逐一匹配。9 张透明图分别在黑底和白底上检查，6 个图标在 40 像素下复核。
- 两张卡牌对照表内的 62 个画面已逐像素核对，左侧来自 HEAD，右侧来自工作区。飞船图与图标表也已逐格核对。
- 选择星球界面会加载新星图背景。该界面目前用圆形 `StyleBox` 绘制星球按钮，三张行星 PNG 已交付，等待界面接入。[绘制位置](../../ui/base/planet_select.gd#L122)
- 收尾时逐个核对了开工时 Git 列出的 30 个未跟踪文件，SHA-256 均与开工时一致。本次交付的改动限于上述游戏图、四张预览和本报告。

## Godot 回归测试

在项目的临时副本中设置 `GODOT_BIN`，用 Godot 4.7.2 运行 `tools/run_tests.ps1`。逐一比对导入记录的源文件 MD5，46 张贴图均对应工作区的最终 PNG。

前两次全量运行各通过 83 项，唯一失败项都是 `combat_flow_regression_test` 对洗牌动画中飞行卡牌的断言。用同一 Godot 版本在原始 HEAD `f3999184` 上单独运行该用例两次，一次通过、一次触发相同断言，可在改图前的版本复现。[洗牌断言](../../tests/combat_flow_regression_test.gd#L186)

最终素材上的第三次全量运行通过全部 **84/84** 项，`failed=0`、`xfail=0`、`xpass=0`，脚本退出码为 **0**。资源导入、启动冒烟测试、工具单测与架构分层检查均通过。

## 生成记录

本轮使用内置 ImageGen。每次生成均附两张敌人攻击第 0 帧。卡牌另附五张指定卡图拼成的参考板，飞船与行星另附原舰桥，废料另附瓶盖。各组共用提示与逐文件的最终提示保存在下方。[过夜任务单](2026-11-27-codex-overnight-prompt.md)

<details>
<summary>展开最终 ImageGen 提示词</summary>

每项在组内共用提示之后接上该文件的画面说明。

**M1**

```text
Use case: illustration-story. Produce ONE finished borderless horizontal 8:5 (512:320) game card illustration. New subject only, exactly as described below. The first two supplied images are reference frames for this game's offbeat adult sci-fi-western TV cartoon line and shape language. The five samples in the third attached image are the project's collective card references for composition and art weight, not elements to include. Match their confident warm near-black single contour, thinner economical inner lines, chunky silhouette, broad solid local colour plus ONE hard cel shadow lit from upper left. Dusk in Rust Town: subdued warm ochre sky, one or two rust mesa silhouettes, warm khaki or terracotta ground. Use 3–7 broad background shapes, low contrast, at most a couple of alien marks. Put the subject's important features within the central 70%, vary the viewpoint to fit this specific action. Only necessary foreground tools may cross the picture edge. Keep outlines readable at game size. No hero, cowboy, hat or duster, disembodied face or extra figures. No surface noise, scratches, hatching, grunge, debris, glossy rendering, dramatic glow, frame, letters, words, numerals, logos, signatures, UI or caption. Original artwork. Subject:
```

- `all_in.png` — A three-quarter close-up of a worn wooden poker tabletop outside. One tall stack of rust-orange crimped bottle-cap chips has just slid forward to the centre, with two short motion ticks. A small idle revolver lies beside the stack, two unmarked face-down cards tucked beside it. Chips dominate the silhouette. No hand or figure and no card-face symbols.
- `brace.png` — A single blunt dented gunmetal shield plate dug into desert sand. An obviously wooden angled kickstand props up its back. One small bullet dimple glows amber on its face. Three-quarter view, sturdy triangular silhouette, empty air around it, no wielder, no other gear.
- `cowardice.png` — A crooked revolver barrel with a small drooping white surrender rag knotted around the end cautiously peeks from behind one low rust rock. Barrel bends slightly upwards. The softly folded rag is the focus. The hidden side stays out of view. No hands, no people.
- `defend.png` — A squat salvaged emitter sits planted in the ground. It projects one upright arched cyan energy barrier, mostly clear so the warm landscape shows through, its narrow luminous outline facing an incoming brass bullet. Arrest precisely one bullet with one tiny star at the point of contact. A clear vulnerable little emitter behind its barrier. No hands, people or gun.
- `dissect.png` — Use the attached yellow trash_robot (first roster frame) as the ONLY character. Its low mustard-yellow hood, single amber lens, olive chassis, one narrow claw and black cable establish its identity. Three-quarter CLOSE view from the side: its chest hatch is hinged open, showing one small cyan short-circuit spark. One slim testing probe enters from the frame edge and touches the open hatch. Keep the robot squat, on-model and sympathetic; no hand or other characters.
- `focus.png` — A blunt brass spyglass points toward the viewer at a three-quarter tilt. Its ONE circular lens fills the middle of the frame. The orange optical crosshair reflected INSIDE its smoky glass is one pair of crossing lines; a simplified rust butte is also reflected. Broad brass collar, no eye, no numbers, no marks outside the lens; flat optical treatment.
- `hot_streak.png` — A loose revolver cylinder spins in midair, at a three-quarter tilt. Brass cartridge bases glow hot orange at the chambers. One thin tapering curl of smoke and a short curved flick sell the spin. Just the cylinder, no gun body, hands or characters.
- `limit_break.png` — One salvaged gun barrel entering frame from the bottom corner, overheating, angled up across the card. Its thick coil turns glow red-orange; two small rounded puffs of steam escape, with a single angular crack of energy. One simple barrel and big coils in profile, no person or full gun, pale ochre sky.
- `load_up.png` — Two separate recognisable brass revolver speed-loaders caught dropping together toward the flat lid of a wooden crate, viewed from a lively low three-quarter angle. Each is a stubby circular carrier holding a small ring of cartridges. Small flat gleams on the brass. Crate only at bottom; no hands, loose stray cartridges or text.
- `lucky_streak.png` — View through a rifle scope in a quiet dusk desert. A SINGLE plain unmarked tin can balances on a crooked fence post, centred perfectly where the two simple thin optical crosshair strokes meet. Scope is an optical viewpoint with at most a slender curved rim at the edges; no scales, numbers, UI or rings of interface graphics. No rifleman.
- `panic.png` — A red-orange rotating emergency beacon on a bent skinny pole. In three-quarter view, one flat wedge of orange inside its red dome and two short comic shake marks show it rattling. Solitary, slightly absurd silhouette against empty desert sky. No siren pole signs, buildings or people.
- `purge.png` — First roster image is the exact scrap_rat: keep the charcoal stocky rat, curved pink tail, lime eyes, protruding incisors, red neckerchief, single olive shoulder pad. In three-quarter profile it squints and coughs at one puff of sickly green spray. An unlabelled small aerosol can tips in from the frame edge, nozzle aimed at its muzzle; no human or hand. One compact green spray cloud with a clean silhouette.
- `radiation_dust.png` — A compact lime-green radioactive dust devil, an elegant twisting funnel in the desert with a narrow foot, sweeps past one small half-buried tilted ochre hazard diamond. The diamond is just a battered BLANK metal silhouette, no characters or pictograms. The funnel is one integrated shape with a controlled pale green edge. Keep lime confined to the funnel, ochre sky dominates. No gritty particles or debris.
- `smoke_step.png` — A single soft-edged grey cartoon smoke puff hangs low exactly where someone just disappeared. A short, clear trail of two or three paired solid boot impressions leads from the foreground into the puff and stops there. The frame is entirely empty of people and boots. Broad simple smoke lobes, no dust explosion.
- `stun_baton.png` — Redraw an ORIGINAL reaction shot from a different camera angle, showing the exact lean spotted riot hound in image 1. A side-on body, but the dog turns its head three-quarter toward the viewer. Two close-set pale almond-shaped eye whites glare inward in comical confusion, a single black dot floating in each white, two dots in total, both separated from the ink outline; brows lifted, nose wrinkled. Red muzzle band, dark ear tips, single olive shoulder plate, paws braced. A cropped stun baton slides in from the RIGHT edge to tap the near shoulder with a small CYAN tip. Two pale stars wobble above its ears. Put face near the middle, leave margin over the ears. Dusk over a low, asymmetrical distant mesa horizon with no clouds. Focus on funny clear anatomy. No people.
- `sweep_arc.png` — One broad luminous CYAN CRESCENT energy wave skims low across the warm desert floor in a single sweeping curve, carrying a parallel curled wake of ochre sand. Let the ochre sky show above. The crescent is a single clear graphic silhouette, no weapon, wielder, figures, dozens of particles or extra waves.
- `weak_strike.png` — Use the first roster image for the exact wasteland_killer: lean ginger masked scavenger in patched ochre jacket with a teal patch, muted brown trousers and a simple wooden club. One brief bullet trail from the left edge clips the CLUB ARM; the club and forearm sag in a comically limp downward angle, one small hit tick. Clean non-graphic cartoon action, no visible shooter. Face, mask and costume stay on model.

**M2**

```text
Use case: precise-object-edit. Attachment 1 is the only EDIT TARGET. Return it as one full-bleed 8:5 landscape game-card painting. This is a conservation colour pass. Keep the original picture's exact camera, crop, geometry, layout, line art, subject silhouette, foreground material colours and action effects. Trace their existing positions precisely, down to the object edges. Edit only the sky, landscape or room BACKGROUND FIELD described below (and only the explicitly requested removal, if any). Attachments 2 and 3 are enemy-roster style anchors; the five examples in attachment 4 are the collective card style guide. Do not put these reference objects or characters in the image. Match the target's production art: warm near-black single contour, broad flat colour plus one hard-edged shadow, quiet fields. Outdoors use dry warm golden ochre sky, rusty low-contrast mesa shapes and warm ground. No blue, purple, teal or green background. No texture, dust, added scratches, decorative borders, UI, text, numbers or logos. The cowboy stays out of frame. Special instructions for this single image:
```

- `arc_flash.png` — Keep the central tall black salvage tower in precisely the same position and silhouette, its orange lens, hose, two prongs and branching cyan horizontal arc across the upper third. Retain the layered cloud silhouettes but render the storm as flat burnt-ochre dusk and warm russet clouds, with quiet terracotta silhouettes at the horizon and browns below. The only cool light is the electricity.
- `brace_protocol.png` — Indoor version: preserve the low camera and the exact triangular grey-and-brass shield device, its cyan triangular field and small horizontal cylinder, contacts, scale and cast shadow. Convert the background wall, floor and old blue pipes to a low-contrast WARM brown workshop interior. Keep the little amber work lamp where it is.
- `chain_link.png` — Specific second change: remove the entire robot forearm, hand, duster, scarf, clothing and body. Keep the same dark stubby revolver at its original angle pointing up-left, just above and to the LEFT of the open brown leather holster low-right, clearly spinning OUT of it unaided, with one orange curved speed arc between them. Holster belongs to nobody visible; let it enter from lower edge. Keep camera, rough positions and planet-horizon framing. Ochre sky, small pale sun on left and rust mesa at lower left.
- `charged_shot.png` — Do not move or redesign the diagonal coil barrel entering lower left with its muzzle at upper right. Preserve the original cyan transparent chamber, three cyan rings, single brass bullet within, tiny orange spark and riveted gunmetal/brown body. Where background shows through the glass, keep its original cyan refraction. Retain the moon upper left as a pale warm moon and the butte at right in rust; use flat ochre sky and warm sand beneath.
- `corrode.png` — Keep the big bent olive plate cropped upper left and the exact open orange hub, acid-green stream running diagonally from upper right, the three droplets below and their silhouettes. Preserve scale and crop. Purple behind it becomes flat sandy ochre, right-hand butte warm rust, ground warm clay. Sparse, no added props.
- `covering_reload.png` — Retain the original high three-quarter view of the open petalled ammunition loader, single upright brass cartridge, cyan pilot light, foreground barricade plus red rag, and the orange incoming shot on the top right petal. Warm brown industrial interior. Match the existing diagonal meeting of wall and floor; muted chestnut wall and ochre-tan floor with minimal seams. Camera height and foreground remain identical.
- `deflector.png` — Keep the off-white patched deflector dish on its small dark base left of centre, precise angle and crop, the incoming diagonal orange line, low star and single looping deflected trajectory above it. Rust-colour distant silhouettes in the same places. Change the old blue sky to flat ochre and ground to sandy terracotta. Small disk in upper right is a warm pale dusk moon. Preserve the looping beam as a small light effect.
- `hemorrhage.png` — Preserve the olive metal five-point lightning-collector atop its crooked pole, orange central hub and vivid cyan lightning from the top and around its tips. Retain the storm canopy silhouette and low sun on right. Top clouds now dark warm russet-brown, gap beneath is rich ochre, mesas rust and ground warm dark brown. Keep electricity local, no cold or green sky.
- `kinetic_baffle.png` — Preserve exactly the curved bronze-rimmed scoop, left-hand orange impact and incoming orange projective trace, cyan small blank card ejected into the slot, flex-mounted base and their scale. Change only lavender machinery wall and purple floor to a subdued chestnut and warm brown workshop; pipe routing may remain, low contrast.
- `leaking_wealth.png` — Maintain the top-down flat composition and exact positions of patched brown sack at upper left, looping drawstrings, stream of six brass star-embossed caps with their narrow trickle of cyan, and circular slotted drain low right. Replace the plain teal floor by one plain warm brown surface, only its broad shadow. No horizon, walls, new items or text.
- `rebar_wave.png` — Keep original diagonal impact at lower left, broad worn metal deflector clamshell with red patch on left, orange incoming shot and its cyan swept crescent waxing toward the top right. Keep the distant tall narrow desert rock silhouettes in their positions, warming them from purple to rust. Muted ochre dusk sky and warm umber sand below, no extra effects.
- `siphon.png` — Preserve original angled rusty plate, left striking metal claw, small orange impact, teal sprung harpoon pointing right, foot and crop. Recolour the green sky to ochre and dark teal skyline to flat rust; turn the pink puddles into a few simple warm terracotta terrain shadows. Keep the original silhouettes and horizon line, no new objects.
- `spiked_guard.png` — Preserve exact black wheel on edge with three ivory spikes, worn brass mounts, small cyan hub, red patch and the dark purple incoming tendril striking its LEFT spike with one orange contact star. These are the foreground. Keep the moon at upper left and the original distant desert night silhouette, now a WARM late dusk: deep muted umber above, old-gold light low at horizon and rust-brown buttes. Moon pale amber; no green glow and no purple, blue or teal sky.
- `venom_coat.png` — Keep original overhead perspective, the dark round metal housing with a small red sewn patch and five cyan crystal blades, central hub, mechanism and same footprint. The INTENTIONAL foreground cyan must stay. A quiet warm-brown workshop floor and back wall replace pink floor and teal wall. Preserve background pipe at upper right and tiny indicator upper left in their old positions. No new props.

**工作舱**

```text
Use case: illustration-story. One finished FULL-BLEED 16:9 background for a 1920x1080 two-dimensional animated Godot game. First-person view, eye level. Input 1 is the owner's approved bridge: use its EXACT mass-produced architecture, off-white/light cool grey #dfe5e3/#c9d2cf walls, simple flat cel light from upper left, restrained teal #5fe3d6 light strip, quiet flat floor and scale. Inputs 2 and 3 are roster frames for the economical confident near-black cartoon outline with thin interior lines; never draw their subjects. Build simple broad rounded forms in a couple of flat tones, gentle localized glow at the strip only. Room is unoccupied. No characters, doorways, windows to other rooms, rust, damage, scratches, rivets, exposed plumbing, wallpaper, cabinets in the middle or speckled textures. NO BAKED GAME UI: absolutely no buttons, pushkeys, sockets, keypads, labels, lettering, logos, plaques, monitors, touchscreen-like rectangles, terminal, crosshairs, interface bar or UI shadow. For the four work rooms, the almost full-frame rectangle x120–1800/y120–1000 is reserved for game panels. It should read as QUIET PLAIN WALL OR FLOOR. Room-specific objects are cropped by the outermost left and right frame edges. Leave the top 104 pixels quiet too. A whole uninterrupted wall across the middle; no big framed inset that could be mistaken for a screen or a door. Wall meets floor near the bottom. Subject-specific layout:
```

- `medical.png` — An EMPTY corporate body-printing medical bay. Two medical body-printer pods installed against the far-left and far-right ends of the back wall. Each is a smooth upright capsule with curved pale-aqua glass and a short, empty horizontal padded print cradle nested inside its side casing. One small mint-colour trim. The closed pods are side exhibits, seen mostly cropped OUT of the picture at the extreme two edges; at most the inner 5–7% slice of a pod crosses the left or right margin. They are clearly medical capsules, not entry doorways. No crosses, no control panel. Across the rest of the image, one long unbroken expanse of pale cool-grey wall, a low plinth, a quiet strip of floor, one subtle panel joint. A soft lateral wash from a little teal utility light at an outer corner.
- `shop.png` — An EMPTY supply shop room on the company ship. At the extreme left margin a cropped wall shelf holds two simple unmarked parcels. At the extreme right margin see part of ONE recessed vending cabinet: an enclosed row with two broad blank product silhouettes behind a curved glass casing and a single low pickup recess, smooth rounded sides. No keypad, coin slot, display, buttons or labels. The bulk of each fixture is outside the picture. Almost the entire space between the two outer 6% strips is a plain broad cool-grey wall. No centrepiece. One quiet floor-wall joint low in frame, consistent with the approved bridge. Keep all busy lines out of the broad reserved area.
- `workshop.png` — An EMPTY company maintenance workshop. At far left, the corner of a single chunky, smooth light-grey workbench peeks into the picture, with a completely bare counter and plain rounded front. At the far right frame edge a single folded, compact 2-jointed industrial robot manipulator rests in profile, its small closed gripper angled down, a yellow safety trim on one joint. Bulky parts are cropped offscreen. Most of the arm, joint and bench must lie in the outer 6% edge strips and any extra width down below the UI at the feet. Between them show only the continuous pale cool-grey back wall and quiet plinth/floor. No tools on the bench, screens, switches or control units.
- `storage.png` — An EMPTY corporate storeroom. A narrow bank of smooth rounded pale-grey equipment lockers at the extreme right frame edge, readable by two broad flush compartment joints; these are small sealed lockers, not a doorway. Two squat stacked clean mint-trim transit crates at the extreme left corner, mostly cropped offscreen. Moulded interlocking forms; one plain band on each and extremely sparse lines. A few centimetres of the edge fixtures can be visible along the sides, and their bases can appear at the very bottom. The other 88% is a wide plain cool-grey back wall and low quiet floor from the same ship. No knobs, vents, handles resembling keys, labels, display, clutter or insignia.

**星图及标题**

```text
Use case: illustration-story. Single finished full-bleed 16:9 cinematic-shaped rectangular 1920x1080 game background in the restrained, original flat TV-cartoon treatment of the attached approved bridge. The bridge is first, followed by two enemy roster frames for outline and two-tone materials only. No people, text, logos, decorative border, or baked game UI.
```

- `planet_select.png` — Entire picture is an unframed star chart space backdrop, NOT a picture of a ship room. Draw just deep charcoal-indigo empty space, matching the dark sky inside the approved bridge's window, with a small number of tiny subdued individual stars. Two or three subtle, hairline, continuous wide elliptical orbital arcs centred around 34% across and 55% down, visible gently on the left two thirds and fading out before the right third. Rightmost third (x1250..1890 on the 1920 canvas) is very quiet near-solid dark space for gameplay text. Top 104 pixels quiet. Absolutely no planets, moon, sun, large glowing stars, symbols, dots on paths that read as planets, grid, nebula, galaxies, arrows, UI, framelines, wall, monitor or words. Original, flat 2D game background; stars pinpoint-sized as on the approved bridge, low contrast.
- `bottlecap_hunter_start_background_1920.png` — The title-screen painting is the approved bridge seen from a little farther back and a few steps to port, with an asymmetrical wide composition. Preserve the recognisable large rounded single panoramic bridge WINDOW, warm orange canyon planet rising low against sparse stars, thin soft teal window rim light, matching pale-grey rounded console BODY with a completely plain face beneath it. Place the entire viewport in the RIGHT-hand side (its left edge about x835 on 1920); frame the orange planet and the window as the visual focus on the right. The LEFT 42% including x80–760 and y80–860 is unbroken pale cool-grey wall, with gentle flat variations only; the game will overlay its title and menu there. Never place a feature, window, hard diagonal seam, door, furniture, shadows with strong edges or console on the left above the bottom 18%. No text, fixtures or controls. No random loose objects. Idle empty studio-animation establishing shot; preserve the exterior's orange canyon horizon and the character of the bridge reference.

**行星**

```text
Use case: stylized-concept. Draw ONE isolated round planet sprite on genuine RGBA TRANSPARENCY, square 1:1 canvas. No scene behind it, stars, dropshadow, checkerboard, white matte, atmosphere haze or aura. Perfectly centered single circle, about 85% of canvas diameter and fully inside a clean transparent margin. Original flat adult sci-fi television cartoon game art, confident even warm-dark contour 1.5% of disk diameter, fewer lighter inner lines, limited palette, flat fill and one hard-edge shadow from upper left to lower right. Two or three large graphic surface shapes follow globe curvature; no miniature landscape or texture, no gradients, glass-like glints, material gloss, labels, symbols or UI. Input 1 is the approved spaceship bridge for world art, inputs 2 and 3 are enemy roster frames for the weight of the outline and flat shapes; do not depict the ship or enemies.
```

- `planet_0.png` — Rust Town, one centered round orange desert world: warm ochre-orange planetary disk, a single broad burnt-orange shadow crescent on the lower right and two irregular sweeping rusty canyon/butte surface shapes curving around the sphere, like the orange landmass visible in the approved ship window. Only 2–3 big surface shapes total; no small craters, fine lines, highlights, atmospheric rings, stars or protrusions.
- `planet_1.png` — A blue water-covered planet for the deep-sea cannery. The orange globe in attachment 4 anchors scale, ink weight and the round rim. We need a recognisable ocean even when the sprite is small: most of the disk is unbroken mid ocean blue. Place ONE broad, asymmetrical muted seafoam continental shelf curving in from the upper LEFT with a few simple uneven coastal bays, plus a single small rounded teal island bank around the lower RIGHT. These are flat map-like island/shoreline masses on the sphere, two naturally different silhouettes placed at different latitudes. No atmospheric stripes, horizontal gas bands, white clouds, foam, wave drawings, dots, tiny islands or miniature objects. Keep a single dark blue hard-edged lower-right crescent, same warm dark outline and same true transparent outside. Emphasise calm ocean and coast shapes.
- `planet_2.png` — One distinct LILAC script world: pale lavender globe with only two sweeping asymmetrical violet geological bands, one muted plum cel-shadow along the lower-right limb. Broad flowing surface patterns imply the world, with no letterforms, symbols or writing of any kind. The orange planet is the exact set reference for circumference, ink, visual weight, upper-left light and restrained number of surface shapes.

**页签**

```text
Use case: stylized-concept. Render a single finished 1:1 inventory TAB SPRITE on genuine transparent RGBA. The first image is the approved company ship colour/material reference; next two images are the roster anchors for economical 2D game ink, no enemies in the icon. Any last image of a medical flask is this icon family's exact scale, stroke and palette reference only. Bold, quietly rounded, clean mass-produced shapes. Fresh mint #8fd9a8, teal #5fe3d6, cool light grey #dfe5e3, small yellow #f2cf45 trim. ONE uniform steady, warm dark outline around the subject, roughly 3 percent of subject width for the small size, thinner minimum interior lines. Single flat local colour plus one hard-edged lower-right shadow for each material, lit from upper left. Large readable silhouette, front or very slight three-quarter view. No frame, sticker border, platform, external shadow, ring, matte, gradients, gloss, white glints, noisy textures, rust, wear, screws, text, digits or logo. The image is the object only, floating on transparency, complete inside the square canvas. At 96x96 its widest or tallest dimension will occupy 92 pixels. Brief:
```

- `tab_medical.png` — A single clean broad-based Erlenmeyer medical flask. Short sturdy neck, light-grey rim, mint-teal liquid below a simple level line. One centred bold pale MEDICAL CROSS, its arms equally long and legible, on the wide front of the flask. Distinctive triangular silhouette, front view with a little depth only along its rounded rim. No measurement ticks, bubbles, needle, cork, words, badges or background.
- `tab_shop.png` — A compact mint-green shopping bag with one simple arched yellow handle, clean wide body, a small single dark-mint side fold for depth. Plain broad face, slightly three-quarter view, satisfying rounded silhouette. No logo, contents, decorations or label. The open area UNDER the arched handle is transparent.
- `tab_bridge.png` — A nearly SQUARE front-facing cockpit dome pictogram, viewed HEAD ON from just slightly above, with an upright rounded bubble silhouette. The glass rises high like the broad arched windshield of a space capsule cockpit, two bold turquoise glass panes divided by one sturdy central upright mullion, mounted on a small solid off-white crescent base strip with a little mint trim. Clearly a flight-deck canopy, with no pilot or interior controls. Occupied width to height near 1.05 to 1, tall enough to match the medical flask at 40 px. The THICK, uniform dark chocolate ink as seen on the flask input must completely enclose this icon, including the outer rim of the base (about three pixels when the full icon is 96). Only one simple hard teal shadow across the lower right of the glass. No elongated side profile, pointy nose, chimney, top handle, yellow roof button, glints or extra housing. Redraw with this frontal silhouette.
- `tab_workshop.png` — A single light grey open-end spanner laid diagonally from lower left to upper right over ONE mint/teal cog with six or eight broad rounded teeth, a tiny yellow accent near the handle. Clear overlap: the wrench's open jaw is visibly cut out against the true transparent background at upper right. No textures, lettering, tiny hardware, decoration or separate badge behind the gear.
- `tab_storage.png` — Two clean corporate cargo crates neatly stacked, smaller upper box shifted slightly left on a wider lower box. Rounded light-grey body and mint/teal lid lips, one small yellow corner trim only. Slight three-quarter view, broad flat surfaces with almost no interior marks. Two distinct box silhouettes that read immediately at 40 px. No locks, pictograms, lettering, label plaques, rivets, diagonal wood braces or texture.

**废料**

```text
Use case: stylized-concept.
```

- `scrap.png` — The attached current cap currency icon (image 1) is the exact art-style reference only. Produce the companion SCRAP currency icon: one short bent gunmetal salvage plate folded back against itself, secured by ONE chunky bronze hex bolt. Three-quarter angle, one corner curled like a broad bent tab, solid irregular silhouette and one visible folded lip. Muted grey-green steel with one hard darker shadow and a single restrained ochre bolt. Use the cap icon's thick warm near-black outer contour and sparse thinner interior line: a simple pocket-sized game pickup, instantly distinguishable from the round red cap by its angular, bent silhouette. Full-bleed transparent 1:1 sprite, complete object centred and wholly within a small clear margin. No decorative background, metal texture, legible text, crosshatching, logo, additional hardware, sparkles, cast shadow, shine, bevels or holes. Other two inputs are roster line-weight references only.

</details>
