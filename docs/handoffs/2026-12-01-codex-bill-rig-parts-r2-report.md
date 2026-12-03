# 牛仔比尔骨骼拆件 R2 交接

R2 沿游戏 `idle_0` 的轮廓拆件，保留右转的四分之三视角、前倾重心、星徽帽、大手套、半披肩和前后错开的双靴。持枪手改到腰间，枪口朝屏幕右侧。游戏原画、绑定姿势和双色轮廓差分在总览的第一排，三者共用靴底中点。[查看验收总览](../art/previews/codex-2026-12-01-bill-rig-parts-r2.png)

## 装配与动作交接

- 27 张 RGBA 图沿用原文件名。清单为 25 个默认实例登记父子关系与绝对绘制层级。肩和髋的盖片藏在披肩、袖口或腰带下面，两侧共用同一套关节盖。旋转大披肩时可以看到完整的深色内衬。[装配清单](../../battle_scene/assets/images/heroes/cowboy_bill/rig/rig_parts.json)
- 持枪手使用手腕轴心。枪口相对手腕为 `[138, -55]`，与现有闪光挂点一致。持枪手和独立枪的枪口都落在绑定坐标 `[269, -289]`。换成空手后，独立枪的握把轴心在手腕右侧 18 px、上方 14 px。
- 拆件验收图用 25° 肩部旋转检查关节。第一版骨骼射击也沿用这个幅度，开火时枪口上扬约 15°。[第一版与八帧序列实录](../art/previews/codex-2026-12-01-bill-attack-rig-vs-frames.mp4)
- 还原底图与早期原型引用的 `source_idle_0.png` 哈希相同。可见的帽檐、耳盘、衣褶、皮套和靴子取自现有绘稿，持枪手与枪壳取自朝右的射击原画。ImageGen 补画被遮住的头壳、胸腹和两只张开的手，生成时附上比尔原画及 Rust Brute、Wasteland Killer 两张名册参考。徽章与橙色镜头仍沿用角色造型。

## 射击动作第二版

参考《杀戮尖塔 2》官方联机片段中静默猎手的出手。她先收身，随即向前伸出持刃手，披风在伸展姿势里继续摆动。比尔从腰间收肘起手，重心向前，另一只手臂向后展开。开火时前臂接近水平，枪口仰角约 3°。后坐先折肘、再带动肩和帽檐，披肩和围巾先后回落。[静默猎手实机片段](https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/2868840/extras/27da8333d420707bdc74ec08c60639d7.mp4)

两版都在 0.22 秒开火，0.62 秒回到待机。按对比场景的 525 px 角色高度测量，枪口从开火位置到后坐顶点的直线位移从 37 px 增至 91 px。四次射击的靴底最大漂移小于 0.01 px。下列两段 Godot 实录均为 60 fps，先原速两次，再半速两次。[新旧骨骼并排](../art/previews/codex-2026-12-01-bill-shooting-motion-v2.mp4) · [原八帧与新版骨骼并排](../art/previews/codex-2026-12-01-bill-attack-frames-vs-rig-v2.mp4) · [Godot 对比场景](../../tests/bill_attack_comparison.tscn)

## 激光命中

核对本机《杀戮尖塔 2》Steam 版 v0.111.1（`cc1f9462`）。铁甲战士的基础打击由 `StrikeIronclad` 指定目标上的 `vfx_attack_slash`，场景按序播放四张刀光贴图。`CreatureCmd` 在造成伤害时另外触发受击动作和 `NHitSparkVfx` 的局部 GPU 粒子，并按实际掉血量选择短震屏强度。完全格挡使用独立的格挡火花、提示和音效。Mega Crit 的制作笔记还演示了如何用着色器绘制沙漏内部的流体，以及用环的姿势预告横扫。[官方战斗片段](https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/2868840/extras/27da8333d420707bdc74ec08c60639d7.mp4) · [Mega Crit 动画师的制作笔记](https://megacrit.com/news/2026-7-17-neowsletter-issue-24/)

游戏内的玩家激光现在匀速飞抵目标。指定敌人的射击牌打穿护盾或直接造成生命损失时，薄荷色反光从接触点扫过一小块衣料或护甲，约 0.10 秒消退。完全格挡沿用护盾反馈。开启降低闪光后，弹体亮度减弱，敌人身上的反光关闭。对照录像两侧使用同一版比尔骨骼、同一名锈蚀蛮兵和 3 点伤害的普通射击，依次展示原速掉血、原速全挡和半速命中近景。[60 fps 命中对照](../art/previews/codex-2026-12-01-bill-laser-contact.mp4)

### 射击火花重绘

枪口现在吐出一截向前收尖的青白光，枪抬起时，光的根部跟着枪口走。激光打出伤害时，接触点亮一下，两三片长短不一的暖色火屑向外飞散，约 0.15 秒熄灭。全挡时，一道淡青色的光沿盾面弹开。「格挡」文字按当前语言的实际宽度让出接触点。开启「降低闪光」会调暗枪口和火屑。

两条五帧动画和枪口均为本项目手绘矢量原稿，运行时使用透明 PNG。录像左右两侧使用同一版骨骼比尔、同一名锈蚀蛮兵与相同的射击时序。[实机定格](../art/previews/codex-2026-12-01-bill-sparks.jpg) · [原速和半速对照](../art/previews/codex-2026-12-01-bill-sparks.mp4) · [可编辑原稿](../../battle_scene/assets/images/fx/gunshot/source/laser_sparks.svg)

## 验收结果

| 项目 | 实测 |
| --- | --- |
| 静姿轮廓 | 帽顶到双靴底 682 px。按原图放大两倍对齐，同一透明度阈值下，剔除新旧持枪臂的实际覆盖和 1 px 抗锯齿边缘后，轮廓交并比为 **99.68%**。双向边界距离的第 95 百分位为 **1 px**，最大 **4 px**，折算到 300 px 角色高度约 1.8 px。两个靴底在同一条地面线上。 |
| 肩、肘、腕、髋、膝 | 两侧各从 −40° 到 +40°，每隔 5° 取样。即使拿开关节盖，默认相邻部件的最小实色交叠仍有 420 px²。两只可换空手的最小手腕交叠分别为 408 px² 和 610 px²。总览给出各轴的三个独立姿势。 |
| 头颈与眼型 | 头颈从 −15° 到 +15° 逐度检查，最小交叠为 1,024 px²。三种镜头共用一个轴心，镜面落在头壳内，三种高光在帽檐下均可见。 |
| 枪的方向 | 按枪口前叉相对两边测得，静姿中线为 0°。抬肩 25° 后，整只持枪手与帽檐的最近间距为 91.8 px。 |
| 笔线与透明边 | 统一缩到 300 px 高，R2 和原始比尔的外缘到填色距离中位数均约 2.8 px。重装的 Rust Brute 约 4.0 px，Wasteland Killer 约 2.2 px。逐件在白底和黑底查看，四边各 8 px 透明留白，透明区 RGB 已清零。 |
| 重建与 Godot | 单独按绝对坐标平铺的结果，与按父子变换生成的零旋转绑定图逐像素相同。在隔离导入的 Godot 4.6.3 中，项目原有脚本成功加载全部 27 张纹理并建立 25 个实例，四个动画均能播放到测试采样点。引擎 CPU 合成图在 50% 透明度阈值处与验收图相差 1 个像素。 |

## 逐文件结果

部件目录为 `battle_scene/assets/images/heroes/cowboy_bill/rig/`。`retried` 表示经过轮廓、遮挡或接缝修订后通过验收。

| 文件 | 状态 | 核对项 |
| --- | --- | --- |
| `hat.png` | done | 原画帽冠、星徽和前后帽檐的轮廓。 |
| `head.png` | retried | 补全帽下头壳，保留原画耳盘，清理镜头和帽檐交界处的旧线。 |
| `eye_open.png` | retried | 橙色镜头和高光完整延续至帽檐下。 |
| `eye_narrow.png` | retried | 共轴眯眼，露出镜头高光。 |
| `eye_wide.png` | retried | 共轴睁眼，外缘贴合头壳。 |
| `scarf_knot.png` | done | 颈结与身前垂下的三角领巾沿原画配准。 |
| `scarf_tail.png` | done | 两片飘带回到原画长度，结根可独立摆动。 |
| `cape.png` | retried | 还原薄荷色滚边与半披肩的全长，补齐垂下的内衬。 |
| `torso.png` | retried | 单件含完整胸腹、皮带、方扣、皮套和骨盆，移开枪臂即可见。 |
| `holster_empty.png` | done | 独立空皮套与躯干上的同一皮套配准。 |
| `upper_arm_front.png` | retried | 肩轴藏在领巾边缘，弯臂待命时保留上臂宽度。 |
| `forearm_front.png` | retried | 前伸的浅色臂甲，两端补出关节轴。 |
| `hand_front_gun.png` | done | 取自现有射击画的握姿，枪口与游戏闪光挂点对齐。 |
| `hand_front_open.png` | done | 独立张开的大手套，可在持枪腕轴切换。 |
| `upper_arm_back.png` | retried | 补齐披肩下方的上臂，转肩时保持连接。 |
| `forearm_back.png` | retried | 恢复放松垂下的粗护臂，关节球从袖口露出。 |
| `hand_back_fist.png` | done | 保留原画拇指、垂落的指节和大手套轮廓。 |
| `hand_back_open.png` | done | 放松张开的另一只手，与后腕共轴。 |
| `thigh_front.png` | retried | 恢复迈前的角度，清除腰带和膝盖的遮挡线。 |
| `shin_front.png` | retried | 原画前靴和胫部合成一件，膝后补全。 |
| `thigh_back.png` | retried | 大腿从皮套后方伸出，转动时露出完整壳面。 |
| `shin_back.png` | retried | 还原后脚角度和厚靴轮廓，与前靴共用基线。 |
| `joint_shoulder.png` | done | 两侧复用的灰色肩盖，随上臂转动。 |
| `joint_elbow.png` | done | 灰色肘盖与护臂内轴交叠。 |
| `joint_hip.png` | retried | 缩入腰带下沿，静姿时由骨盆遮挡。 |
| `joint_knee.png` | retried | 用原画膝球的大小与暖灰色配准前后膝。 |
| `pistol.png` | done | 独立绘全握把，枪身、前叉与持枪手上对应的枪身配准。 |
| `rig_parts.json` | retried | 27 件、25 个默认实例、眼手变体、绝对层级和两个枪口挂点。 |
| `codex-2026-12-01-bill-rig-parts-r2.png` | done | 同高对照、完整轮廓差分、抬肩、头颈、27 个轴心和双侧关节测试。 |
| `2026-12-01-codex-bill-rig-parts-r2-report.md` | done | 记录测量方法、逐件结果及现有攻击关键帧的适配事项。 |

