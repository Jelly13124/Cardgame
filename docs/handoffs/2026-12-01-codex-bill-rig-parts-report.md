# 牛仔比尔骨骼拆件交接

27 个透明 PNG 共用一套绑定姿势，靴底到帽顶为 683 px。按清单组装后可缩放到 300 px，与游戏里的比尔并排查看。持枪手在绑定姿势中将枪管水平朝右，双臂稍离开身体，方便确定腕部旋转和换手的位置。[装配、轴心和关节检查图](../art/previews/codex-2026-12-01-bill-rig-parts.png)

## 装配

- 打开 `rig_parts.json`，按 `rest_pose` 创建 25 个可见实例。实例的 `part` 指向 `parts` 里的文件和默认数据。两侧肩、肘、髋、膝共用四张盖帽。后侧实例在 `rest_pose` 中给出自己的 `rest` 和 `z`。[装配清单](../../battle_scene/assets/images/heroes/cowboy_bill/rig/rig_parts.json)
- 全部坐标单位为原画像素。两靴之间是原点，向右和向下为正。每个纹理左上角位于 `rest − pivot`，绑定旋转为零。用父子骨骼装配时，子骨骼的局部位置等于子、父两个绑定轴心之差。将 Sprite2D 的 `centered` 设为 `false`，局部位置设为 `−pivot`。清单中的 `z` 是绝对层级，对应 `z_as_relative = false`。
- `socket_variants` 列出三种眼型和两组手型。切换图形时保留骨骼位置，使用新图自己的 `pivot`。持枪手已包含手枪。抽枪时可切到空手并单独使用 `pistol`。绑定姿势里，独立手枪的握把轴心相对持枪手腕为 `[29, 1]`。两张枪图各有纹理局部坐标 `sockets.muzzle`，还原到绑定姿势时落在同一点，可直接挂枪口闪光。
- 躯干内置的皮套来自同一张 `holster_empty`。抽枪时需要握把露在套口外，可以把独立枪放在躯干与皮套遮挡层之间，再把皮套按清单位置绘在枪前。单独皮套的轴心位于金属铆钉。
- 这次交付的预览是绑定姿势和单关节测试。骨骼射击成片可与现有 8 帧射击在相同角色高度、游戏速度和出牌时机下对比。

## 验证

- 独立读取清单，以 `rest − pivot` 平移并按 `z` 合成，结果与父子层级的零旋转渲染逐像素一致。两只靴底在同一条基线上。
- 27 张 PNG 均为 RGBA，四边各有 8 px 完全透明留白。逐件查看了纯黑底和白底，额头、胸甲、腿根和披肩被遮挡的位置均有完整绘制。
- 肩、肘、髋、膝和手腕分别在 −40° 到 +40° 范围内每隔 5° 抽检。头颈在 −15° 到 +15° 范围内每隔 1° 检查。每个角度都核对了相邻部件的实际像素交叠。总览中另列双侧四个主要关节的三个姿势。
- 三种眼型的轴心相同，静姿时三个镜头高光都露在帽檐下。持枪手与独立枪的两个青色标记在绑定姿势中的中心偏差均小于 1 px。
- 原画由 ImageGen 按部件绘制，再统一色板、清理透明边缘并配准。造型依据第三套派遣半披肩、公司激光手枪和现有 `idle_0`。线条对照 Rust Brute 和 Wasteland Killer 的第零帧。[拆件任务说明](2026-12-01-codex-bill-rig-parts-prompt.md)

## 逐文件结果

`retried` 表示使用了重画后通过检查的版本。部件 PNG 和清单位于 `battle_scene/assets/images/heroes/cowboy_bill/rig/`。

| 文件 | 状态 | 核对项 |
| --- | --- | --- |
| `hat.png` | done | 完整帽冠、星徽与帽檐，佩戴时露出独眼高光。 |
| `head.png` | done | 空白头壳完整画至头顶，保留侧耳盘与颈轴。 |
| `eye_open.png` | done | 待机眼，轴心登记在镜头中心。 |
| `eye_narrow.png` | done | 瞄准眯眼，与待机眼同位切换。 |
| `eye_wide.png` | done | 受击睁眼，外缘仍落在头壳内。 |
| `scarf_knot.png` | done | 颈结与前襟为一体，尾端另有转轴。 |
| `scarf_tail.png` | done | 两片飘带共用同一结根。 |
| `cape.png` | done | 派遣半披肩完整绘出内侧和薄荷绿边。 |
| `torso.png` | retried | 重画肩缘和皮套下的骨盆，再装上已对位的皮套。 |
| `holster_empty.png` | done | 套口与内衬完整，可单独用于遮挡。 |
| `upper_arm_front.png` | retried | 持枪侧上臂的矩形接头改为完整圆端。 |
| `forearm_front.png` | retried | 持枪侧前臂圆端与肘盖、腕部均有重叠。 |
| `hand_front_gun.png` | done | 枪口朝右，腕轴与空手共位。 |
| `hand_front_open.png` | done | 持枪侧空手可绕相同腕轴转动。 |
| `upper_arm_back.png` | retried | 后侧上臂圆端伸入肩盖。 |
| `forearm_back.png` | retried | 后侧前臂圆端覆盖肘部转动范围。 |
| `hand_back_fist.png` | done | 后手握拳，默认装配手型。 |
| `hand_back_open.png` | done | 后手张开，腕轴与握拳手共位。 |
| `thigh_front.png` | retried | 持枪侧大腿上下端完整，髋与膝均可转动。 |
| `shin_front.png` | retried | 小腿与靴子一体，膝端圆整，鞋底已对齐。 |
| `thigh_back.png` | retried | 后侧大腿髋端及膝端完整。 |
| `shin_back.png` | retried | 后侧小腿与靴子一体，和前靴共用地面线。 |
| `joint_shoulder.png` | done | 肩盖，两侧复用。 |
| `joint_elbow.png` | done | 肘盖，两侧复用。 |
| `joint_hip.png` | done | 髋盖，两侧复用。 |
| `joint_knee.png` | done | 膝盖，两侧复用。 |
| `pistol.png` | done | 独立激光枪，握把轴心和发射器均已登记对齐。 |
| `rig_parts.json` | done | 27 条部件记录、25 个默认实例和三个替换槽。 |
| `docs/art/previews/codex-2026-12-01-bill-rig-parts.png` | done | 全套部件与轴心、300 px 对照、眼型和关节测试。 |
| `docs/handoffs/2026-12-01-codex-bill-rig-parts-report.md` | done | 装配约定、验证结果及逐文件状态。 |

