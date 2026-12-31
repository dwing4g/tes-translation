# tes-translation 协作指南

本仓库以《上古卷轴 3：晨风》、及其官方资料片《Tribunal》和《Bloodmoon》、各种流行 Mod 的简体中文汉化为主。LuaJIT 工具把插件拆成带记录结构的文本，按键对齐原文和译文，再把译文写回原版结构。**日常翻译改 `tes3cn_*.ext.txt`，对话关键词另由 `topics*.txt` 控制。** 两者一起决定对话内容和话题能否正常解锁。

先读 [根目录 README](README.md) 了解原始转换、转义和资源出处。新 Mod 参考 [Tamriel Rebuilt 的初始化示例](TamrielRebuilt/README.md)，Nexus Mods 发布版的来源和整理步骤见 [nexus 的说明](nexus/README.md)。实际输入、输出和词表以目标目录批处理里**未被 `rem` 注释**的命令为准。

## 1. 先确定要改哪一份

根目录和 `nexus/` 是同源、并列发布的两个汉化版本，少量名词和对话关键词的译法有差异。**日常开发以根目录为主，`nexus/` 下的所有 `.txt` 文件仅供只读参考**，包括 `*.ext.txt` 和 `topics.txt`。不要自动同步两个版本的译名，也不要在 `nexus/` 中运行会覆盖文本的批处理。

| 位置 | 用途 |
|---|---|
| 根目录 | 基础三部曲的英文原文、中文工作文本、双语对照、词表和共用 Lua 脚本 |
| `nexus/` | Nexus Mods 网站发布的汉化版本，使用根目录的英文原文，可查阅其译文、双语对照和词表 |
| `TamrielData/`、`TamrielRebuilt/`、`TamrielRebuiltFactions/`、`Sky_Main/`、`Cyr_Main/`、`OAABData/` | 各自维护原文、对照和话题表，调用上级脚本。具体文件名见第 3 节 |
| `mods/`、`Textures/` | OpenMW Mod 本地化、补丁差异和菜单贴图。翻译时只动目标文本，保留原 Mod 脚本及资源 |
| `OblivionRemastered/`、`Fallout4/`、`Starfield/` | 其他游戏的本地化资料，格式和入口见第 5 节 |

用 `git ls-files` 确认版本库范围，跳过路径中以 `~$` 开头的项目。动手前检查目标文件已有的改动。许多**生成的文本也受版本控制**，不要为改一条译文顺带重建整套数据、清理工作区或手改二进制。

## 2. TES3 常用流程

### 继续翻译或校对

1. 找到目标 `tes3cn_<名称>.ext.txt`。保留 `> 键` 和原文，编辑译文。`###` 表示未翻译，合成时沿用原文。需要统一标点时才用 `tes3fix.lua`，它会原地改写对照，主要处理单行译文。
2. 用 `tes3mod.lua` 从英文原文、对照和当前话题表合成中文工作文本。**不要在这之前运行 `tes3cn_ext.bat`**，它会从旧工作文本重建并覆盖对照。反过来，若最新修改只在工作文本中，先用 `tes3ext.lua` 另存对照并比较，再做合成。
3. 对合成结果运行 `check_topic.lua`，按第 3 节检查报告和本轮修正。需要调整正文时回到对照，并重新合成。确认实际要打包的文本后，再用 `tes3enc.lua` 输出插件。

下例在根目录的 **Windows cmd** 中执行，演示单文件合成和检查。先确认示例输出名未被占用。命令中的 `>` 是重定向符，Windows PowerShell 5.1 的 `>` 会转换文本编码，处理原始字节时用 cmd 或批处理。

```bat
luajit tes3mod.lua Morrowind.txt tes3cn_Morrowind.ext.txt topics.txt tes3cn_Morrowind.review.txt
luajit check_topic.lua topics.txt Morrowind.txt tes3cn_Morrowind.review.txt tes3cn_Morrowind.review.fix.txt > review.log
```

单文件适合定位问题。基础三部曲共享话题，核对差异并将改动合入正式工作文本后，用 `luajit check_topic.lua topics.txt > errors.txt` 一起检查三组文件。此命令不读上例的 `.review.txt`。打包命令为 `luajit tes3enc.lua 输入文本 输出插件`，若本轮没有生成修正版，使用已核对的中文工作文本。

### 从插件初始化或更新

- `tes3dec.lua` 解包须带 `raw`。英文原版用 `1252 raw`，汉化插件用 `gbk raw`。需要地名时先在完整文本上运行 `tes3ext_cel.lua` 提取 `CELL.NAME` 和 `PositionCell`，再用 `tes3trim.lua` 精简。精简会丢弃 `CELL/LAND/PGRD` 等记录，保留完整原文以备核对。
- 重新导出 `Morrowind.txt` 时按 README 修正 `Give her the land deed` 后接选项 `1` 的引号。库中该行已修正，另有选项 `3` 的同名文本。
- 首次建表时，给 `check_topic.lua` 一个**尚不存在的新表名**，按顺序传入英文文本、已有中文文本和修正输出名。没有译本时两份输入都用英文文本。脚本会用首条 `INFO.INAM` 辅助推断对应关系，输出候选表后立即返回。核对缺失或多个候选项，保留已有人工译名，不要删除旧表。
- 用 `tes3ext.lua 原文.txt 工作文本.txt 话题表.txt 新对照.ext.txt` 抽取对照。无译本时同样用两份英文输入。更新 Mod 时先比较新旧键、原文和译文，尤其留意脚本选项序号变化。`tes3merge.lua 旧对照 新对照 待更新对照 输出对照` 可按键迁移译文差异，冲突保留待更新版本并计数。

根目录 `tes3cn_*.bat` 一次处理三部曲。`dec` 和 `trim` 默认处理中文文本，`enc` 输出 `.enc.esp`，`dec` 读取的是 `.esp`，回读时核对文件名。大型 Mod 的 `enc` 直接输出 `.esp`。批处理用 `pushd %~dp0` 定位，手动调用时进入数据目录，子目录通常用 `..\luajit ..\脚本.lua`。`OAABData/` 已有原文和对照，需先用 `mod` 生成中文工作文本，才能据此检查或反向抽取。

## 3. 对话关键词（topic）

### 先分清名称、ID 和正文

以根目录的 `ash statue` 为例，以下几处属于同一个话题。

| 位置 | 实际内容与用途 |
|---|---|
| `Morrowind.txt` | `DIAL.NAME "ash statue$00"` 后接 `DIAL.DATA [00]`，定义话题 |
| `topics.txt` | `[ash statue] => [灰烬雕像]`，去掉末尾 `$00`，表内英文小写 |
| `tes3cn_Morrowind.ext.txt` | `> INFO.NAME ash statue 1430113310772418621`，沿用英文对话名和 `INFO.INAM` 数字 ID，仅翻译下方正文 |
| `tes3cn_Morrowind.txt` | `DIAL.NAME "灰烬雕像$00"`，`INFO.INAM` 保持原值。脚本里的 `AddTopic ""Ash Statue""` 也应变成 `AddTopic ""灰烬雕像""` |

**只有 `DIAL.DATA [00]` 定义 topic。** `[01]` Voice、`[02]` Greeting、`[03]` Persuasion、`[04]` Journal 的 `DIAL.NAME` 保持原样。其下可翻译的 `INFO.NAME` 正文照常处理。`INFO.INAM` 是匹配 ID，不翻译，也不能只凭它跨话题匹配。

- **词表格式**为每行一组 `[英文] => [译名]`，无 BOM、空行或行尾注释。两侧 ASCII 字母小写，保留原词中的连字符和撇号。左列和右列各自唯一。暂不翻译可用 `[x] => [x]`，不要让两个话题共用一个译名。重复关键词曾导致任务卡死，见提交 `6349b90`。
- **OpenMW 匹配时保留首尾空格**。自动发现话题和对话高亮都使用 `KeywordSearch`，默认按 `DIAL.NAME` 匹配正文，忽略 ASCII 大小写，不做 trim。`AddTopic` 直接按话题 ID 查找，首尾空格也必须一致。
- **英文原词保留空格，中文译名去掉首尾空格**。例如 `[telvanni mouths ] => [泰瓦尼的发言人]`，左侧 `]` 前的空格来自原版，词表和对照键中都要保留。合成时 `DIAL.NAME` 和 `AddTopic` 都按右侧译名写入。若中文译名也带尾空格，就匹配不到“泰瓦尼的发言人。”中的关键词。
- **抽取与合成方向相反**。`tes3ext.lua` 用译名反查英文名，构造 `INFO.NAME`、`INFO.BNAM` 等键。`tes3mod.lua` 用英文查译名，替换 `[00]` 的 `DIAL.NAME` 及 `SCPT.SCTX`、`INFO.BNAM` 中的 `AddTopic`。两者省略表参数时读当前目录的 `topics.txt`。正文仍取自对照，改词表不会自动替换句子里的旧译名。
- **改名顺序**。需要从旧工作文本提取译文时，先用旧表提取。再改本地表、核对合并表，按上下文修改对照里引用此话题的正文。用新表运行 `mod`，在新工作文本上运行 `check_topic`。直接拿新表检查旧译本可能报 `undefined check topic`。抽查话题定义、正文和脚本引用三处是否一致。

### 选对话题表

根目录和 `nexus/` 各读本目录的 `topics.txt`。下表中的 Mod 也各有本地 `topics.txt`，但 `ext`、`mod`、`topic` 实际使用第三列。第四列来自 `tes3cn_topic.bat` 的合并示例，**这些命令是注释，不会自动运行**。

| 目录 | 原文文件名 | 实际使用表 | 与本地表合并的上游 |
|---|---|---|---|
| `TamrielData/` | `Tamriel_Data.txt` | `topics_TD.txt` | `nexus/topics.txt` |
| `TamrielRebuilt/` | `TR_Mainland.txt` | `topics_TD_TR.txt` | `TamrielData/topics_TD.txt` |
| `TamrielRebuiltFactions/` | `TR_Factions.txt` | `topics_TD_TR_F.txt` | `TamrielRebuilt/topics_TD_TR.txt` |
| `Sky_Main/` | `Sky_Main.txt` | `topics_TD_Sky.txt` | `TamrielData/topics_TD.txt` |
| `Cyr_Main/` | `Cyr_Main.txt` | `topics_TD_Cyr.txt` | `TamrielData/topics_TD.txt` |
| `OAABData/` | `OAAB_Data.txt` | `topics_OD.txt` | 批处理未给出合并来源，核对现表 |

改上游时沿依赖关系检查受影响的下游。`merge_topic.lua 上游表 本地表 新表` 优先采用已有译名，译名冲突时打印 `ERROR` 并跳过写出，**仍可能返回 0**。先输出到新路径，确认出现 `saving` 并比较差异。`update_topic.lua A B` 只用 A 更新 B 中已有的同名项，原地覆盖 B。

合并前要检查括号内的空格。例如 `sea of ghosts` 在 `nexus/topics.txt` 的译名前有一个空格，与 `TamrielData/topics.txt` 的 `幽魂之海` 直接合并会冲突。需要处理这类冲突时，在副本中调整合并输入，保留 Nexus 版原表。

### 读懂 `check_topic.lua`

检查对象是原文和中文工作文本。脚本按 `INFO.INAM @ DIAL.NAME` 配对，从本次加载的原、译文本各自建立话题集合，再比较正文命中。合并表里有某词，不代表这次单文件检查会扫描到它。脚本跳过 Voice 正文，对首条带 `INFO.QSTN [01]` 标记的任务名也有特殊处理。

| 输出 | 判断与处理 |
|---|---|
| `ERROR: invalid topic file`、`duplicated topic/checkTopic`、`undefined topic/check topic` | 分别检查行格式、左/右列重复、原/译文本中的话题是否有映射。表中可以有当前插件没用到的词。这些错误会中止检查 |
| `NOT FOUND KEY` | 按 ID 和对话名核对两侧记录、版本及表。根目录的 `11111 test journal` 为 `[04]`，但表中也有同名映射，脚本优先查表，导致两条测试日志按中文名查找失败。不要据此改日志 ID |
| `TOPIC UNMATCHED` | 找到了记录，但英文正文命中的话题在译文中未匹配。查原句、对应译名和上下文，注意短词、词形、重叠和误匹配。尽量把准确译名自然写入正文 |
| `WARN: not found topic at line` 或 `tes3mod` 的 `not found topic(1/2/3)` | 检查拼写、依赖和用表。`(1)/(2)` 是带引号或不带引号的 `AddTopic`，`(3)` 是话题定义。合成可能保留英文。检查器能识别表中任一侧，未报警也要核对合成结果 |
| `CHECK DONE (n1 + n2 errors)` | 两项依次为缺键和正文未匹配数。详情写到标准输出，进度、警告和汇总主要写到标准错误。退出码为 0 也可能有这两类问题，`fixed 0 texts` 只表示本次计数的修正没有变化 |

**花括号里的补词会进入插件。** 检查时先忽略旧的尾缀 `{词一,词二}`，按正文仍缺的译词重新生成。`tes3fix.lua` 保留尾缀，`tes3mod.lua` 不会剥离它，按 README 直接编码修正版也会保留它。工作稿中已有大量补词，不要批量删除。整理最终对照时，逐条把必要的关键词融入正文，确认误匹配项，清除已处理的尾缀并复查。

**不要盲目移动修正文件。** 只有对应文件存在待写修正时才生成 `.fix.txt`，单有缺键不保证写出。写出时还会过滤 `CELL/LAND/PGRD` 等行。`tes3cn_topic.bat` 仅看退出码就尝试 `move /y`，可能找不到文件或误用旧文件。先确认是本轮输出并比较差异，采纳后把需要保留的改动同步回对照，避免下次 `mod` 覆盖。

## 4. 格式与验证

`.gitattributes` 用 `* -text` 禁用 Git 换行转换。按目标文件的实际字节编辑，禁止整库统一编码或换行。

| 文件 | 编码与格式 |
|---|---|
| TES3 中文工作文本、对照、话题表 | 通常为 GBK（CP936）+ CRLF。原版插件按 Windows-1252 解读。raw 中可能有无法按 GBK 严格解码的字节，遇到时按字节局部修改，不用替换字符重存 |
| `*.cel`、根目录 `terms*.csv` | 现有中文表为 GBK + LF。地名表用制表符分列，供术语参考，`mod` 不直接读取 |
| Lua 和 Markdown | 本文和根 README 为 UTF-8 + LF。`check_topic3.lua`、`terms_split.lua`、`tes3ext2.lua`、`tes3fix.lua`、`tes3forbid.lua`、`tes3name.lua` 含 GBK 字面量，保持 GBK + LF |
| OpenMW YAML、其他游戏文本 | 分别核对。YAML 有 LF 和 CRLF 两种。`Fallout4/`、`Starfield/` 对照为 UTF-8 + LF，`OblivionRemastered/` 的 UTF-8 对照中存在混合换行 |

- **raw** 用 `-记录名` 和带前导空格的 `记录名.字段名`。字符串外加 `"`，内部 `"` 写成 `""`。保留 `$00`、`$XX` 字节转义和 `$$` 字面美元符号，二进制字段保持 `[HEX ...]`。转义表见 README。
- **TES3 对照**每块依次为 `> 键`、原文、译文，块间空行。空串或多行用 `"""` 包裹，内容不能有连续三个双引号。保留变量、格式符、书籍标记和脚本参数。`m1/s1/c1` 分别是 `MessageBox/Say/Choice` 的文本序号。
- **检查合成结果**。`unmatched translation key` 表示键相同、原文已变，脚本仍会写入旧译文。`not found translation key` 也可能来自 `###`。对 `unused key`、`duplicated key`、`unmatched lines` 查看上下文并和改动前比较。`tes3enc.lua` 在输入路径含 `tes3cn` 时会提示部分非 GB2312 字符，结合 `goodGBK` 和目标字体核对。
- **验证改动**。仓库没有统一测试入口。先用副本或新输出名试跑，比较变更前后的键、译文、告警和字节差异。涉及转换脚本时可用 `mod → ext` 往返核对，涉及打包时用 `enc → dec gbk raw` 回读。提交前检查 `git diff --stat` 和目标文件的实际差异。

## 5. 其他入口

- **校对**。`check_topic2.lua 话题表 对照` 反查译文出现而原文未命中的话题，`check_topic3.lua 对照 3` 筛选含多个补词的行。`tes3check.lua`、`tes3match.lua`、`tes3forbid.lua`、`tes3name.lua` 分别查同文异译、指定词对、禁用译名和人名，默认针对基础游戏。改译名时按涉及范围核对术语表、地名表和校验规则。
- **批量翻译**。`tes3ext2.lua` 拆分对照，事先建好输出目录及 `BOOK/`、`INFO/`。`openai.lua` 配合 `openai.trans.lua` 按文件名选择提示词，读取当前目录 `terms_td_tr_f.csv`，默认连接本机兼容服务。`tes3mod2.lua 对照 标签 原文批次 译文批次` 按行配对后按原文回填，译文按 UTF-8 转本地代码页，保留行序及 `<n/>`。它会原地改对照，同一原文的不同语境要人工复核。
- **术语**。`terms_ext.lua`、`terms_split.lua`、`terms_merge.lua` 用于抽取、拆分和合并。`terms_merge.lua` 的**第一个参数是输出**，读取输入前就打开写入，不能与输入同名。地名另有 `diff_cel.lua`、`merge_cel.lua`、`trim_cel.lua`，后者改写最后一个文件。
- **OpenMW**。`mods/` 及 Tamriel Data、Tamriel Rebuilt 的 `l10n/` 优先对照同版本 `en.yaml`，只改 `zh_CN.yaml` 的值，保留键内空格、缩进、占位符和转义。`mods/yaml_trans.lua` 只适合双引号平铺键，省略第三个参数会覆盖模板。`tes3quest.lua` 会重写 SkyrimStyleQuest 的中文任务名表。
- **插件差异**。`mods/PatchForPurists/`、`mods/UnofficialMorrowindPatch/` 参考各自的 `tes3cn_diff.bat`。`tes3ext.lua` 可用 `+` 连接三部曲原文，输出名以 `.diff.txt` 结尾时进入差异模式。这里对照的是原版和补丁。
- **其他游戏**。`OblivionRemastered/tes4ext.lua` 从两份 `.locres.txt` 生成对照，`make_patch.bat` 实际导入 `Game.locres.txt` 后用 `repak` 打包。Skyrim、Fallout 4、Starfield 的独立字符串表见 `str_ext.lua` 文件头，配合 `str_dec.lua`、`str_enc.lua`、`str_mux.lua`，多行使用 `'''`。
