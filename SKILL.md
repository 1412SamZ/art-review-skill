---
name: art-review
description: 独立的美术与 UI 视觉评测 Skill：先审上层 3 问（身份 / 手法 / 作用），再卡下层 4 检（干净 / 剪影 / 扩展与群像 / 真场景 1:1），强制执行参考锚点默认留空、1:1 两秒止损线、最多 3 条修改单与跨模型只读看图盲审脚本门禁（VERDICT: PASS|FAIL）。适用于像素画、角色设计、图标、App/Watch/游戏 UI 截图审计与美术精修。
---

# Art Review Skill（美术与视觉盲审）

先把美术判断拆成可复现、可反证、可拦截的硬检查，再用跨模型只读看图执行盲审。**禁止用“感觉不错 / 协调 / 高级感”放行。**

## 核心边界
- 本 Skill 只管**审美尺子与视觉盲审执行**，不管业务代码实现、仓库编排或任务队列。
- 若由总开发框架或 `jacobin` 调度，本 Skill 仅作为只读评审节点输出 `VERDICT: PASS|FAIL` 与最多 3 条修改单；**改代码/改图永远交回执行方（Worker）**。
- 项目专属的尺寸、配色、母版记录放在业务仓库自己的 profile 文档里（通过 `--requirements` 或 `--rubric` 叠加），不要写死进本 Skill。

## 执行流程（5 步）

1. **确认输入与参考锚点（默认不带）**
   - 必需：真实运行截图或合成矩阵图（`--matrix`）、明确需求与 `MUST_KEEP`（`--requirements`）、目标设备 `1:1` 尺寸。
   - **参考锚点（`--anchor`）**：仅在用户本次**明确指定**某张参考图时才传入；未指定时默认留空，严禁擅自把历史母版塞进去导致风格锁死。
2. **先审上层 3 问（定方向，错一项即 `FAIL`）**
   - 详见 [references/art-rubric.md](references/art-rubric.md#1-上层-3-问定方向--错一项即一票否决)：`身份` / `手法` / `作用`。
3. **再卡下层 4 检（保工艺下限）**
   - 详见 [references/art-rubric.md](references/art-rubric.md#2-下层-4-检脚本--独立-critic--保工艺下限)：`干净` / `剪影` / `扩展与群像` / `真场景 1:1`。
   - 涉及 AI 生成的像素画洗图时，叠加执行 §2.1 像素工程红线。
4. **运行跨模型只读看图盲审脚本**
   ```bash
   ./scripts/review-visual-codex.sh \
     --matrix <matrix.png> \
     --requirements '<本次需求与 MUST_KEEP>' \
     [--rubric <custom-rubric.md>] \
     [--anchor <explicit-ref.png>] \
     [--out <report.txt>]
   ```
   - 退出码 `0` 且输出末行严格等于 `VERDICT: PASS` 才算通过；否则视为 `FAIL` 或输出不可解析。
5. **遵守止损线收口**
   - 缩回目标设备 `1:1` 尺寸后，肉眼 2 秒内看不出的瑕疵一律放行；
   - 每次修改单最多 **3 条**：`部位 | 具体问题 | 最小改法`；
   - 同一底稿最多精修 **2 轮**，仍不过就换方案或交人拍板。
   - 若因静态截图无法证明动态行为（缩放抖动、帧率、真实数据逻辑），**必须诚实标注“无法仅凭静态截图确认”**，不得冒充已验证。

## 资产清单
- [references/art-rubric.md](references/art-rubric.md)：通用美术与视觉评审标准（含可选像素画 §2.1 工程红线）。
- [scripts/review-visual-codex.sh](scripts/review-visual-codex.sh)：只读 Codex CLI 跨模型看图盲审脚本（零副作用、严格末行判决校验）。
