# Claude 会话交接 · 2026-11-29

上一段工作挂在 REA 文件夹的会话（"STS2 代码逆向研究"）下面。从这里起，新会话直接开在
`C:\Users\Jerry\Desktop\Cardgame`。先读 `AGENTS.md`，再读本文件。

## 现状

- 分支 `docs/ui-art-direction`，没有推送。最近的提交（新的在上）：
  - `397423e` 角色窗口去掉旧的深色外观（浅色槽框加简笔剪影，标题用墨色字，窗口加高）
  - `17cceab` 意图图标放大到 88 px（源图 128），战斗背景加降饱和与压暗遮罩
  - `98580bd` 中文换成思源宋体（`assets/fonts/SourceHanSerifSC-*`，SIL OFL），`T.game_text` 做《杀戮尖塔 2》式描边字；卡名按稀有度描边
  - `7e26f61` `tools/godot_refs.py` 跳过以点开头的目录（见下方"坑"）
  - `3c075af` 锈镇 6 个机器人敌人改用野蛮人的名字（id 和招式不变）
  - `0d187ea` 美术筛查报告和给 Codex 的过夜清单
  - `cedc019` 行星页悬停不再报 meta 错误
  - `c2c39e0` 标题菜单换成飞船控制台按键、房间改名、撤掉前哨站
- 工作区里没提交的，基本都是 Codex 正在出的图：敌人、背景、海报、工具、事件底图、商人、船员等，还有它的报告。这些都没审，不要直接提交。

## 新工具：Godot MCP

- 用的是 `godot-mcp-runtime` 4.0.1（MIT，作者 Erodenn），装在 `C:\Users\Jerry\Tools\godot-mcp-runtime`。
- Claude 已在用户级配置里加好（`claude mcp get godot`），Codex 也加好了（`~/.codex/config.toml` 的 `[mcp_servers.godot]`，原配置备份为 `config.toml.bak-2026-11-29`）。`GODOT_PATH` 指向 4.7.2 的 console 版。
- 共 43 个工具。常用的几个：
  - 运行与输出：`run_project`、`get_debug_output`、`stop_project`；
  - 看界面：`take_screenshot`、`get_ui_elements`；
  - 交互与脚本：`simulate_input`、`run_script`；
  - 场景：`get_scene_tree`。
- 使用规则：
  - **`run_project` 一律加 `background: true`**，不让窗口出现在主人的屏幕上；用完一定要 `stop_project`。
  - 运行时它会往 `project.godot` 临时加一个 `McpBridge` 自动加载项，停下后会移除。提交前用 `git status` 确认 `project.godot` 没有残留改动。
  - 它会建 `.mcp/godot-runtime/`，并往 `.gitignore` 加一行。这行可以保留。
- 命令行那一套照旧可用：无界面测试，或用 `--position -4000,-4000` 在屏幕外截图。

## 待办

1. **卡牌升级界面照《杀戮尖塔 2》重做**（已和主人定好 Q7）。
   - 草稿：`tmp/handoff/card_upgrade_modal.draft.gd.txt`，替换 `ui/rest/card_upgrade_modal.gd`。
   - 《杀戮尖塔 2》的事实记录：`tmp/handoff/sts2-notes-2026-11-29.md`。
   - 流程：居中卡牌网格 → 点一张牌 → 78% 黑幕，原卡在中心 −280、升级卡在 +280、中间三个金箭头 → 左下取消、右下确认。打开时不自动选中任何牌。
   - 还要做：
     - 用 `tools/svg_icons/rasterize.gd --preview` 渲染 `upgrade_arrow`（gen.py 里已有），复制到 `run_system/assets/images/ui_v2/icons/upgrade_arrow.png`；
     - 在 `assets/translations/ui_map.csv` 加 `UI_UPGRADE_MODAL_VIEW_UPGRADES`、`_BACK`、`_CANCEL`、`_CONFIRM`；
     - 改 `tests/card_event_ui_contract_test.gd`：先选一张牌，预览框才会出现；框的尺寸上限改成 300×412；
     - 截图核对，跑完整测试，提交。
2. **早上的截图报告**：改前截图在 `tmp/night/before-*.png`，截图脚本是 `tmp/night/cap.tscn`。截图前要先用 `Settings.set_language("zh")` 切中文。改后的截图还没截。
3. **审 Codex 的图**：
   - 对应的清单：`docs/handoffs/2026-11-28-codex-ship-crew-round2-prompt.md` 和 `docs/handoffs/2026-11-29-codex-overnight-asset-rework.md`。
   - 它的报告写在 `docs/handoffs/2026-11-29-codex-overnight-asset-report.md`。
   - 对照敌人图鉴画风逐张看，主人同意后再提交。
   - 把推销机器人 `npc_shop_clerk.png` 接进小卖部左列的 `MarketMerchantSceneSpacer`（456 宽，底部是刷新令牌那一条）。
4. **等主人定的**：
   - 事件、奖励、地图三个界面要不要重做（见 `docs/reviews/2026-11-29-art-audit.md` 第二节）；
   - 清理旧素材（同一份报告第三节）；
   - 第 4、5 颗星球的设定。
5. **时好时坏的测试**：
   - 敌人待机呼吸：修复在分支 `claude/happy-yonath-d1aab6`（提交 `9a098a7`），合并要主人同意；
   - 洗牌动画（`combat_flow_regression`，断言是"the reshuffle left the flying card's node alone"）：偶尔失败，重跑能过。

## 坑

- 那个修测试的 side session，把工作区建在了项目里的 `.claude/worktrees/happy-yonath-d1aab6`，里面是整份项目副本。
  - 工具会把这份副本也扫进去：`godot_refs` 已修好；MCP 的搜索可能也会扫到它。
  - 合并或放弃那个分支以后，删掉这个工作区（`git worktree remove`）。
- 有些文件是 CRLF 换行，有些是 LF。用脚本替换文本时要按文件原来的换行处理，否则匹配不上。
- 截图结果有时会被 Codex 刚换上的图影响，比如背景、敌人。

## 规矩

- 按 `AGENTS.md` 和记忆里的约定来：
  - 没有主人同意不提交、不推送；
  - 提交作者用 `-c user.name=Jelly13124 -c user.email=ruizheyuan3487@gmail.com`；
  - 每次运行 Godot 都单独隔离 `APPDATA`；
  - 测试命令是 `tools/run_tests.ps1`，配合 `GODOT_BIN`，必须以 0 退出。
- 主人用语音输入，常有同音字，比如"Go 到"="Godot"。遇到大范围的改动，先确认范围再动手。
