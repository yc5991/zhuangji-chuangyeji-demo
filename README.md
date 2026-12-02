# 装机创业记

[![CI](https://github.com/yc5991/zhuangji-chuangyeji-demo/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/yc5991/zhuangji-chuangyeji-demo/actions/workflows/ci.yml)

[浏览器在线试玩](https://jiaqing.fun/zhuangji-chuangyeji/)

《装机创业记》是竖屏电脑品牌经营小游戏，正式名称依据用户于 2026 年 10 月 11 日的确认

[试玩下载](https://github.com/yc5991/zhuangji-chuangyeji-demo/releases/tag/demo-2026-10-11)包含浏览器版和微信版，浏览器版解压后双击启动入口，微信版导入开发者工具后填写自己的项目标识

浏览器三路线六个月试玩已完成，依据[验收报告](docs/six-month-demo.md)；微信模拟器完整验收、真机验收和真人体验时长仍待完成

<div align="center">

![游戏首页](art/preview/release-2026-10-11/title.png)

图 1 游戏正式标题页

</div>

[交付说明](docs/release-packaging.md)记录试玩包、项目素材包和验收资料包的用途，[清理清单](docs/cleanup-list.md)列出可以重新生成或归档后清理的文件

项目使用 Cocos Creator 3.8.8 开发，版本依据工程配置，主要素材由 Codex 绘制，Figma 用于切图

根据已确认的游戏规格，游戏定位为竖屏电脑品牌经营，Demo 试玩版本覆盖 2016 年 1—6 月，保留产品设计、高定委托和生产销售循环

[开发环境](docs/environment.md)记录工具与项目入口，[游戏规格](docs/spec.md)记录玩法和首版范围

[供应商品牌规范](docs/brands.md)整理 Demo 已选 12 家候选的包装名称、对话绰号和文案气质，名称来源为用户提案

[完整版供应商占位表](docs/supplier-registry.md)依据用户提供的品牌图片扩充名称与跨品类关系，新增占位保持在 Demo 商品之外

[商品系列提案](docs/product-names.md)列出正式品牌、系列、型号和现实参考，方便评审商品名称

[配件库设计草案 v0.3](docs/components-draft.md)固定 32 个采购条目，记录具体参考版本、游戏初值、兼容、月内事件、工作台和存档规则

`design` 目录保存对应数据，`npm run check:design` 验算条目数量、配置兼容、用途评分及样机成本，当前校验范围为数值模型

`design/catalog-2016-2020` 保存 2016—2020 年分阶段参考资料，`npm run check:suppliers` 核对来源记录、品牌覆盖、系列归属、供货月份和字段溯源，两项校验均须通过

[素材制作约定](docs/art-workflow.md)说明原图保存、切图和导入要求

[Figma 素材工作区](https://www.figma.com/design/1Pd44NBRzvtRWywj1V4bz5)包含原图与参考、素材切图、界面草稿三个页面

本地工具路径保存在 `.local/environment.json`，共享路径示例位于 `tools/environment.example.json`

`tools/check-environment.ps1` 检查本地工具，`tools/open-creator.ps1` 打开项目，`tools/build-cocos.ps1` 构建浏览器或微信小游戏版本

微信小游戏的 AppID 是平台分配的项目标识，构建微信版本时通过脚本参数或本地配置提供

## 本地开发与验证

需要 Node.js 20 以上；构建浏览器或微信版本还需要 Cocos Creator 3.8.8，并在 `.local/environment.json` 写入本机编辑器路径（示例见 `tools/environment.example.json`）。

```powershell
npm ci --no-audit --no-fund
npm test                 # 重新导出设计数据、编译 domain 层、运行 node:test
npm run check:types      # 类型检查：使用仓库内 vendor 的 Cocos 基配置与最小 cc 声明
npm run check:design     # 数值模型与设计数据
npm run check:suppliers  # 供应商与来源记录
npm run check:design-to-game
```

浏览器预览先运行 `npm run build:web`，再运行 `npm run preview`；微信构建使用 `npm run build:wechat`。`npm run check:types` 继承 `tools/tsconfig.cocos.json`（Cocos 基配置的 vendor 副本），引擎声明由 `types/cc.d.ts` 提供，因此干净克隆无需安装 Creator 即可执行。`npm run check:package` 需要先构建微信版本；`npm run check:six-month` 需要本机 `.local/playtests/v3` 浏览器试玩记录与 `build/` 产物，这些文件被忽略、不入库，缺失时脚本会明确跳过并列出缺件，而不是以 ENOENT 中断。CI 运行测试、类型检查与不需要 Creator 的校验。

## 许可证

代码以 MIT 许可证发布，见 [LICENSE](LICENSE)。`art/` 中的美术素材与第三方品牌名称仅用于本 Demo 展示，权利归各自所有者。

## 仓库瘦身（可选，执行前必须备份）

当前仓库把 285 MiB 美术素材直接入库，完整 clone 约 523 MiB。`tools/slim-repo.ps1` 把 `git filter-repo` 瘦身流程写成可执行脚本：

| 方案 | 做什么 | 瘦身后 clone 体积 |
|---|---|---:|
| A | 从全部历史移除 `art/` 与 `*.svg`/`*.fig`/`*.psd`，`assets/art` 的 PNG/JPG 转 Git LFS | 约 55—65 MiB |
| B | 在 A 的基础上再移除 `assets/art`，运行时美术改由 Release 素材包分发 | 约 8—25 MiB + 素材包 |

**执行前必须备份。** 脚本会先把所有 ref 镜像克隆到 `<WorkDir>/backup/mirror.git` 并额外打一份 `pre-slim.bundle`；备份验证通过前不要删除。该流程会重写全部历史，一旦丢失备份无法在本机恢复。

```powershell
# 只测量：不重写历史
pwsh tools/slim-repo.ps1 -SourceUrl https://github.com/yc5991/zhuangji-chuangyeji-demo.git -WorkDir D:\zj-slim -AnalyzeOnly

# 方案 A（或 -Plan B）；脚本不会 push、不会改远端、不会删除原仓库
pwsh tools/slim-repo.ps1 -SourceUrl https://github.com/yc5991/zhuangji-chuangyeji-demo.git -WorkDir D:\zj-slim -Plan A
```

脚本结束时只打印推到**新建空仓库**的验证命令。替换原远端需要 force-push 并让所有协作者重新 clone，属于需要单独协调的决定，不在脚本范围内。
