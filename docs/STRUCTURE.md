# 仓库结构

本文介绍目录用途和常见改动的位置。模块如何协作见[架构](ARCHITECTURE.md)。

```text
marknote/
├── AppScope/                         应用包名、版本、名称和图标
├── entry/                            HarmonyOS 应用模块
│   └── src/main/
│       ├── module.json5              Ability、文件关联和权限
│       ├── ets/
│       │   ├── entryability/         应用启动及系统文件打开入口
│       │   ├── pages/                首页、文稿、设置及公共界面组件
│       │   ├── document/             文稿会话、格式、编辑桥接、查找和编码
│       │   ├── i18n/                 界面文字资源读取
│       │   ├── model/                文稿及大纲数据结构
│       │   └── storage/              分块文件读写、文稿目录、草稿存储和本机状态
│       └── resources/rawfile/        构建生成的编辑器、预览页与许可证文本
├── renderer/                         离线预览源码及构建脚本
│   ├── package.json、package-lock.json  npm 依赖声明与锁定版本
│   ├── src/renderers/                各文稿格式的渲染器
│   ├── src/styles.css                预览样式
│   ├── scripts/                      安装依赖修复与打包资源
│   └── tests/                        启动恢复和编辑同步回归检查
├── editor/                           CodeMirror 离线编辑器源码、测试和构建脚本
├── shared/                           预览与编辑器共用的语言标识、配色与编辑消息类型
├── docs/                             功能、架构、隐私及发布文档
├── tools/                            资源检查与许可证声明生成
├── examples/                         Markdown、SVG 和 TeX 示例文稿
├── third_party/                      第三方依赖说明与补充许可证原文
│   └── upstream-licenses/            按依赖版本核验的上游许可证及声明
├── .github/workflows/                GitHub 自动化流程
├── README.md                         产品概览
├── CONTRIBUTING.md                   构建、验证与提交更改
├── AGENTS.md                         项目开发约定
├── build-profile.example.json5       构建配置模板
├── hvigorfile.ts                     应用构建入口
└── oh-package.json5                  OHPM 工程描述
```

## 常见改动

除特别注明的路径外，下表中的路径相对于 `entry/src/main/ets/`。

| 修改内容 | 主要位置 |
| --- | --- |
| 首页列表和新建菜单 | `pages/HomeView.ets`、`pages/Index.ets` |
| 文稿编辑、查找和保存 | `pages/DocumentView.ets`、`pages/DocumentFindBar.ets` |
| 文稿预览和大纲界面 | `pages/DocumentPreviewView.ets`、`pages/PreviewDispatch.ts`、`pages/DocumentOutlineView.ets` |
| 编辑工具栏 | `pages/FormatBarView.ets`、`document/FormatRegistry.ets`、`editor/src/editor-actions.ts` |
| 标题栏与滚动 | `pages/HdsMaterialStyles.ets`、`pages/PageScrollPolicy.ets`、`pages/DocumentScrollLayer.ets` |
| 搜索框、分段按钮与编辑工具栏材质 | `pages/ImmersiveMaterials.ets` |
| 设置页面 | `pages/SettingsPage.ets`、`pages/SettingsView.ets`、`pages/SettingsDetail.ets`、`pages/SettingsListRow.ets`、`pages/SettingsReadingFrame.ets`、`pages/LicenseText.ts` |
| 界面语言 | `i18n/AppText.ets`、`i18n/AppLanguage.ets`，以及 `entry/src/main/resources/` 下 `base`（简体中文）、`zh_Hant`、`bo`、`en_US`、`ja`、`ko`、`ru`、`ar`、`ug` 的 `element/string.json` |
| 菜单及跨页面操作 | `pages/DocumentMenus.ets`、`pages/DocumentBridge.ets`、`pages/MenuMaterialOptions.ets` |
| 普通与无痕文稿打开、保存、最近记录和草稿恢复 | `document/DocumentService.ets`、`document/DraftCoordinator.ets`、`document/StartupRecovery.ts`、`document/DocumentAnalysis.ets`、`document/RecentOrder.ts`、`storage/DocumentFiles.ets`、`storage/DocumentStream.ets`、`storage/DraftFile.ets`、`storage/LocalState.ets` |
| 默认目录、文件夹授权、目录读取和重名建议 | `storage/DocumentDirectory.ets`、`storage/LocalState.ets`、`pages/DocumentBrowserPage.ets`、`pages/Index.ets` |
| Markdown 和 LaTeX 本地图片 | `document/LocalImages.ets`、`pages/DocumentPreviewView.ets`，以及仓库根目录下的 `renderer/src/image-window.ts`、`renderer/src/renderers/markdown.ts` 和 `renderer/src/renderers/tex.ts` |
| Markdown 网页链接 | `pages/DocumentPreviewView.ets`、`pages/DocumentView.ets`，以及仓库根目录下的 `renderer/src/renderers/external-link.ts`、`renderer/src/preview-link-message.ts` |
| 文稿分享 | `document/DocumentShare.ets`、`pages/DocumentMenus.ets` |
| 文件编码与换行 | `document/TextEncoding.ets` |
| 格式注册与文件关联 | `document/FormatRegistry.ets`，仓库根目录下的 `entry/src/main/module.json5` 和 `renderer/src/renderers/` |
| LaTeX 图形预览 | 仓库根目录 `renderer/src/renderers/` 下的 `tex.ts`、`tikz-preview.ts` 和 `tikz.worker.ts` |
| 预览行为与样式 | 仓库根目录下的 `renderer/src/main.ts`、`renderer/src/renderers/` 和 `renderer/src/styles.css` |

`entry/src/main/resources/rawfile/preview/index.html` 和 `rawfile/licenses/` 中的许可证文件由预览构建生成并纳入版本库，供应用直接打包；修改预览或依赖后，按[构建与贡献](../CONTRIBUTING.md)中的步骤重新生成。依赖和许可证材料的管理方式见[第三方组件与许可证](../third_party/README.md)。

本机 `build-profile.json5`、签名材料、应用构建产物、缓存和包管理器安装的依赖不提交到版本库。
