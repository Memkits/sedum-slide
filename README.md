## Sedum Slide

在线源码浏览：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=Memkits/sedum-slide" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>

### 0.61.0 使用者影响

开发与构建需配对 Calcit / `@calcit/procs` 0.61.0，并重新安装依赖、生成前端资源。配套正式版本为 Respo 0.20.7、UI 0.16.12、Reel 0.11.18、Markdown 0.9.15、Feather 0.6.19、JS-FFI 0.2.34，传递 Router 0.12.24。编辑、存档与语音入口保持原有行为；本轮未调用真实语音服务。旧存档和编辑器状态保留明确的开放解码边界，正则对象使用受检转换；仍有 1 处既有 nil 统计项。

以下是 0.44.0 的历史迁移记录。

使用者影响：CLI / `@calcit/procs` 成对升级到正式 **0.44.0**，模块统一为正式 Respo **0.19.13**、UI **0.15.7**、Reel **0.11.5**、Markdown **0.9.5**、Feather **0.6.9**、JS-FFI **0.2.19**，传递 Router **0.12.11**。须严格整图更新、重新生成 JS 并刷新，不混用旧 runtime 或旧 alpha 模块。App 候选版本为 0.2.0。

本轮保留 Markdown 分页、编辑/标题选择、页码/空页删除、存档、键盘、HUD 和语音策略。真实 `hud!` 页面错误提示保留，不改成 raise。事件回调采用实际 RespoEvent、名义 Op 和原字段检查，缺席子节点使用 Option，浏览器根在 managed memo frame 内构建/渲染。旧间距迁为方向 API；原 `=< 20 0` 实际只设置 width，保持为 `space-x 20`。

应用派发接收 `ResolvedOp = Op | reel.typed/Control`，用穷尽匹配分别记录业务操作和应用 Reel 控制。业务视图派发 `Op`，Reel 面板和快捷键通过显式回调发送 `Control`。组件状态路径和存档的顶层状态键使用 CoordKey union，允许 Tag、String 或 Number。混合组件状态的值沿用原数据，提词器继续使用原定位样式。

清理已知 String 的强转，焦点使用 Respo 已提供的 DOM 合同，滚动使用已有 writable DOM 字段；Date/Highlight.js 用现有 external-object trait 的浅层成员检查。原 String/局部滚动桥接 trait 两个内部定义退役，grab-headline 去掉不再需要的 JS FFI feature。unsafe **10→1**，剩余一处是已有 RegExp 构造的 opaque 边界，不用空 trait 检查宣称其已验证。浅层成员检查不证明所有返回值或宿主身份。状态操作使用 `Option (Map Tag String)`：输入传 `Some` 草稿、提交传 `None` 清空。updater 在存档边界还原原有 nil；当前 codeNil 为 **1**。组件共享状态采用 Respo 的开放 `States` 合同，存档入口使用泛型并逐字段解码。

此前 0.35.1 验证包含 384 个全定义、九个应用 namespace 的 60 个定义、完整 strict diagnostics=[]、deprecated/dynamic-method=0、Caps 七模块和工具链配对、immutable、canonical 及 Vite 构建通过。原项目无附带单元测试，不把空集记为通过，也不新增防御性测试矩阵。

Demo http://r.tiye.me/Memkits/sedum-slide/

A small slide tool to be less disturbing.

Keyboard events:

| Strokes         | Usages                            |
| --------------- | --------------------------------- |
| Left            | Previous page                     |
| Right           | Next page                         |
| Command e       | Edit current page(or toggle back) |
| Command Shift E | Edit whole pages(or toggle back)  |
| Command i       | View headlines                    |

Clicks on pager:

- click on time: creates new page
- click on page: reset to zero

### Workflow

https://github.com/calcit-lang/respo-calcit-workflow

Use paired formal Calcit/procs 0.61.0 with canonical calcit.cirru/deps.cirru.
Run `caps --ci --strict`, `yarn install --immutable`, then `yarn dev` or `yarn build`.
Development compiles once before Vite; run `calcit calcit.cirru -w` separately for edits, without concurrently.

原 CI 保留 canonical、全部定义、九个应用 namespace 的公开合同、完整 strict、deprecated 零及构建。COS Action v1.3.0 仅使用内置 verify，PR 按编号/run/attempt 隔离；原生产前缀、服务器目录、队列及 15/10 分钟超时保持。不增加验证脚本、测试矩阵、预算或编译器特例，不恢复 compact.cirru/package.cirru，不提交 js-out。

Store、Op 与 `reel.typed/State Op Store` 保留真实名义数据；不把 Reel 当 Map，不将字符串/Map/回调强转成已验证类型。Respo 混合 key 子状态继续是明确开放边界；不为换依赖放宽门禁或宣称零 Dynamic。

编辑器使用当前单 Enum 操作和三参数 effect 生命周期，修复旧聚焦 effect 的运行时越界；输入与键盘字段在边界检查，保留翻页、单页/全文编辑、标题索引及原页码/空页删除策略。旧 Map 与新 Struct 存档都恢复为规范 Store；损坏存档会提示错误并暂停自动保存，避免覆盖原始值。存储 key 仍是 `sedum-slide`，保存时机仍为离开页面及原 60 秒循环。

编辑快捷键同时识别 KeyboardEvent.key 的 e/E，修复 Shift 导致大写 E 时 Command-Shift-E 不生效的问题；单页/全文编辑往返已在实际页面验证。

语音保持原 SDK、region、voice 和调度；朗读文本通过 Markdown 0.9.5 的 `scan-blocks` / `BlockToken` 匹配文本块，不再重复解码匿名块。Azure key 缺失时不发起调用，正文中的 XML 特殊字符按纯文本转义。历史验收使用过离线 SDK stub；本轮不调用语音服务，也不把历史结果算作新的 SDK/Azure、音频或浏览器全屏验收。

已反馈上游：[effect 参数门禁](https://github.com/Respo/respo.calcit/issues/277)、[Markdown 文本块类型投影](https://github.com/Respo/respo-markdown.calcit/issues/81)、[翻页 DOM 告警](https://github.com/Respo/respo.calcit/issues/276)。这些两条 Respo issue 已关闭；原标题/段落到代码块的 already-removed 告警在本轮未复现，不隐藏告警或强制重挂载。此前 Markdown 0.8.1 的 `split-block` 需要消费端解码匿名块；当前 0.9.5 已有具名 `BlockToken` 与 `scan-blocks`，此处使用具名文本块，不扩充编译器规则。SSML 正文转义修复见 [#60](https://github.com/Memkits/sedum-slide/issues/60)。

此前全新回环来源与独立 Chrome 使用合成三页 Markdown 验收拆分、左右翻页、代码高亮、单页提交、全文往返和实际 ⌘Enter、标题选择、刷新恢复及 Reel Reset，页面异常和 console warn/error 均为空。未调用语音、复制或全屏，未加载远程 content URL，不读取真实存档或文件。此前 #276 的 DOM 告警在本合成流程未复现，不等同确认所有场景根因修复。坏存档、HUD 编译错误和真实服务未重新注入验收；restore-storage!/保存 guard/main!/reload! 的实现保持。

### License

MIT
