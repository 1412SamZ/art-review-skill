# art-review

独立的美术与 UI 视觉评测 Skill：把「先审方向，再卡工艺，最后用跨模型只读看图做硬门禁」打包成可跨项目复用的独立仓库。

## 定位边界
- **不绑定单一业务仓**（项目专属尺寸/色表/母版记录通过 `--requirements` 或自定义 `--rubric` 传入）。
- **不合并进 `jacobin` 核心**（`jacobin` 管工程协作与通用流水线；上层总 App 开发框架可同时引入 `jacobin` 和本 Skill）。

## 使用

```bash
./scripts/review-visual-codex.sh \
  --matrix path/to/matrix.png \
  --requirements "目标尺寸与 MUST_KEEP 清单"
```

可选参数：`--rubric <file>`、`--anchor <explicit-ref.png>`（默认不传）、`--out <report.txt>`、`--model <model>`（默认 `gpt-6.3-astra`，可用 `ART_REVIEW_MODEL` 覆盖）。
