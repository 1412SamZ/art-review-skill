# art-review

独立的美术与 UI 视觉评测 Skill：把「先审方向，再卡工艺，最后用跨模型只读看图做硬门禁」打包成可跨项目复用的独立仓库。

## 定位边界
- **不绑定单一业务仓**（项目专属尺寸/色表/母版记录通过 `--requirements` 或自定义 `--rubric` 传入）。
- **不合并进通用工程协作底座**（需要时由总 App 开发框架按需调用）。

## 使用

```bash
./scripts/review-visual-codex.sh \
  --matrix path/to/matrix.png \
  --requirements "目标尺寸与 MUST_KEEP 清单"
```

可选参数：`--rubric <file>`、`--anchor <explicit-ref.png>`（默认不传）、`--out <report.txt>`、`--model <model>`（默认 `gpt-6.3-astra`，可用 `ART_REVIEW_MODEL` 覆盖）。

## 验证状态（诚实分层）
| 模块 | 当前状态 | 证据 / 说明 |
| --- | --- | --- |
| 评审标准与盲审逻辑（`art-rubric` + Codex 看图判决） | `runtime_verified` | 原逻辑已在 Watch 46mm 三组实机矩阵（办公室/DLC、滚动双联、Cover Flow）跑通 `VERDICT: PASS` |
| 独立封装后的 `scripts/review-visual-codex.sh` | `artifact_verified` | `bash -n`、frontmatter、相对链接与零业务残留检查通过；待新路径首次直调实证 |
