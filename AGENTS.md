# AGENTS.md — tes-translation 项目分析与操作指南

> 面向后续接手分析/修改本仓库的 AI 与人类协作者。
> 生成日期：2026-12-30。

---

## 1. 项目概览

- **是什么**：**《上古卷轴3：晨风》(TES3 / Morrowind) 及大型 Mod 的简体中文本地化工程**，核心是一套基于 LuaJIT 的自研文本化工具链（二进制 `.esm/.esp` ↔ 纯文本）；另含《上古卷轴4：湮灭重制版》(UE `.locres`)、Fallout 4、Starfield、Skyrim 的字符串抽取/合并/翻译辅助脚本，以及一批 OpenMW Mod 的 `l10n` YAML 汉化。
- **核心方法**：二进制/本地化文件 → 纯文本 → 与原文件做键值对照（`*.ext.txt`）→ 翻译对照文件 → 合成回文本/二进制。
- **运行方式**：无构建系统、无测试套件；全部靠手工或 `.bat` 调用 `luajit xxx.lua ...`。整体面向 Windows（`luajit.exe`、`zlib1.dll`、`.bat`、FFI `__stdcall`、`curl`）。
- **版本控制**：远端 `gitee` 与 `github`（`dwing/tes-translation`、`dwing4g/tes-translation`），主分支 `main`，另有 `QuickLoot` 分支。`.gitattributes` 为 `* -text`（禁用 EOL 转换），因为大量文件是 **GBK + CRLF**，必须原样保留。

---

## 2. 工作流

### 2.1 基础游戏（Morrowind / Tribunal / Bloodmoon，详见 `README.md`）

1. **解包**：把 3 个原版 `esm` 和汉化 `tes3cn_*.esp` 放一起，`tes3dec.lua`（原版 `1252 raw`，汉化 `gbk raw`）导出 6 个 txt；对原版 3 个 txt 跑 `tes3trim.lua` 后覆盖。
2. **修正已知错误**：`Morrowind.txt` 中 `INFO.BNAM "Choice ""Give her the land deed' 1 ""Keep the land deed"" 2"` 的单引号应改为双引号（见 README）。
3. **校验关键词**：`luajit check_topic.lua topics.txt > errors.txt`；有 `ERROR:` 先修 `topics.txt`；成功产出 `tes3cn_*.fix.txt`。
4. **应用 topic 修正**：`tes3cn_topic.bat`（仅当 `check_topic` 退出码为 0 时才 `move /y *.fix.txt *.txt`）。
5. **翻译**：编辑 `tes3cn_*.ext.txt`，把 `###` 替换为中文（可先/后跑 `tes3fix.bat` 规范标点）。
6. **合成**：`tes3ext.bat` 重建对照 → `tes3mod.bat` 生成 `tes3cn_*.txt` → `tes3enc.bat` 生成 `tes3cn_*.enc.esp`。
7. **回读/精简**：`tes3cn_dec.bat`（esp→txt）、`tes3cn_trim.bat`（txt 精简后覆盖）。

### 2.2 大型 Mod 子目录

`TamrielData/`、`TamrielRebuilt/`、`Sky_Main/`、`Cyr_Main/`、`OAABData/`、`TamrielRebuiltFactions/` 是同一套流程的独立副本，bat 用 `..\luajit ..\*.lua` 调用根目录脚本（bat 内含 `pushd %~dp0`，**必须在子目录内运行**）。

| 文件/目录 | 作用 |
|---|---|
| `<Name>.txt` | Mod 原文抽取并 trim 后的英文文本（如 `Tamriel_Data.txt`、`TR_Mainland.txt`） |
| `tes3cn_<Name>.txt` | 汉化工作 txt（`tes3mod` 或 `check_topic` fix 产物） |
| `tes3cn_<Name>.ext.txt` | **主要手工翻译对象**（双语对照） |
| `topics.txt` | 本 Mod 本地话题映射 |
| `topics_TD*.txt` / `topics_OD.txt` | 与 Tamriel Data 等合并后的实际使用表（映射关系见 §5.4） |
| `*.cel` / `*.2609.cel` | 地名术语表（不同版本快照） |
| `l10n/<Mod>/en.yaml`、`zh_CN.yaml` | OpenMW 官方多语言 YAML 的汉化版本（部分带 `.2608.yaml` 等快照） |
| `tes3cn_*.bat` | dec/trim/ext/fix/mod/topic/enc 封装；子目录的 `enc` 直接输出 `.esp`，根目录 `tes3cn_enc.bat` 输出 `.enc.esp` |

**新增一个 Mod**（完整示例见 `TamrielRebuilt/README.md`）：`tes3dec` 导出 → `tes3ext_cel` 生成 cel → `tes3trim` 精简覆盖 → 删除旧 `topics.txt` 并运行 `check_topic.lua topics.txt <原.txt> <原.txt> <原.fix.txt>` 自动生成初版 topics → 翻译 topics 与 `tes3ext` 生成的 ext → `tes3mod` → `tes3enc`。

### 2.3 批量/AI 翻译辅助

- **拆分批次**：`tes3ext2.lua` 把 ext 拆成按 tag 的纯文本/按话题的 INFO 文件，便于表格或 AI 逐条翻译；`tes3mod2.lua` 按行一一对应把译文合并回 ext（行数不一致会报错）。
- **AI 翻译**：`openai.lua`（通用 OpenAI 兼容客户端）+ `openai.trans.lua`（翻译预设，加载术语表并校验代码块行数）处理 `.cel` 或拆分后的文本。
- **术语库**：`terms_ext.lua` → `terms_split.lua` → `terms_merge.lua` 产出 `terms_td_tr_f.csv` 等供 AI/人工复用。

---

## 3. 目录与文件职责

| 路径 | 职责 |
|---|---|
| `README.md` | 基础游戏流程、字符串转义、编码约定、Nexus 链接（必读） |
| `luajit.exe` / `luajit` / `zlib1.dll` | Windows LuaJIT 与 zlib；`tes3dec.lua` 用 FFI 加载 `zlib1` 解压记录 |
| `tes3*.lua`、`check_topic*.lua`、`str_*.lua`、`terms_*.lua`、`openai*.lua` 等 | 工具脚本，见 §4 |
| `Morrowind.txt` / `Tribunal.txt` / `Bloodmoon.txt` | 原版 esm 解出的英文文本（Windows-1252，已 trim） |
| `tes3cn_*.txt` / `tes3cn_*.ext.txt` | 汉化工作 txt / 双语对照（GBK；ext 是主要编辑对象） |
| `tes3cn_*.esp` / `tes3cn_*.enc.esp` / `*.fix.txt` / `*.fix.ext.txt` | 生成物；`.esp` 默认被 `.gitignore` 忽略（`mods/` 下两个 `.esm` 是强制跟踪的例外） |
| `topics.txt` | 基础游戏话题映射（`[英文] => [中文]`，GBK/CRLF） |
| `Morrowind.cel` 等 `*.cel` | 地名词表 `英文\t中文`；术语/校对参考，不参与 `tes3ext/mod` 注入 |
| `terms.json` / `terms.csv` / `terms_td_tr_f.csv` | Paratranz 原始术语 JSON、转换后 CSV、AI 用合并术语表 |
| `items.lua`、`count.xlsx` | 物品描述参考数据（Nexus 46842）、人工统计表；不参与主流程 |
| `errors.txt`、`name.txt` | 校验日志/`tes3name.lua` 重定向输出（均不作为正式产物） |
| `work.eeWorkspace`、`Quicksave - 4.omwsave*`、`test*.omwsave*` | EmEditor 工作区、OpenMW 存档测试样本及解出文本（本地未跟踪文件） |
| `Cyr_Main/` `Sky_Main/` `TamrielData/` `TamrielRebuilt/` `TamrielRebuiltFactions/` `OAABData/` | 大型 Mod 汉化工作目录（§2.2） |
| `nexus/` | NexusMods 发布快照：独立 `tes3cn_*.txt/.ext.txt/.esp`、`topics.txt`、`Morrowind.cel`、bat（见 `nexus/README.md`） |
| `mods/` | 22 个 OpenMW Mod 汉化（多改 `l10n/<ModId>/zh_CN.yaml`）；`PatchForPurists`、`UnofficialMorrowindPatch` 为插件 diff 流程（§6.1） |
| `OblivionRemastered/` | 湮灭重制版 UE `.locres` 子工程（§6.2） |
| `Fallout4/`、`Starfield/` | 仅存 `*.ext.txt` 对照（§6.3） |
| `Textures/` | 中文菜单/按钮 dds 贴图资源 |

根目录 bat 一览（均 `pushd %~dp0` + `pause`）：`dec`（esp→txt）、`trim`（txt→精简覆盖）、`ext`（原+译+topics→ext）、`fix`（ext 标点规范，原地）、`mod`（原+ext→译 txt）、`topic`（`check_topic` 成功后覆盖 txt）、`enc`（txt→esp）。

---

## 4. 工具参考

### 4.1 TES3 主流程脚本

| 脚本 / 用法 | 行为与要点 |
|---|---|
| `tes3dec.lua <文件> [1252\|gbk\|jis\|utf8] [raw] > out.txt` | 通用解包器，支持 TES3/4/5、Fallout3/NV/4、OpenMW `.omwsave`；按 `stringTags/binaryTags` 判断字符串或 `[HEX]`；编码参数决定如何识别字符串（原版 `1252`、汉化 `gbk`、omwsave `utf8`）。`raw` 输出 `-ACTI`/`{GRUP`/` FIELD "v"`，后续脚本只认 raw；非 raw 带偏移量。`escapeKeys` 白名单处理个别名字中的 0xE9/0xFA 等字节。统计输出到 stderr。 |
| `tes3trim.lua <in.txt> > <trim.txt>` | 只保留 `reserved` 类（`ACTI…WEAP`、`DIAL INFO GMST SCPT` 等），丢弃 `CELL/LAND/PGRD` 等；不改原文件，需重定向后 `move` 覆盖。 |
| `check_topic.lua topics.txt [src.txt dst.txt fix.txt] > errors.txt` | 无 `topics.txt` 时自动生成初版映射；存在时校验映射/关键词呼应，不匹配处把 `{译词,...}` 追加到译文行尾写入 `fix.txt`（无错则不生成）。可传单组文件参数；默认处理 Morrowind/Tribunal/Bloodmoon（缺失时尝试 `../` 前缀）。`delete_tags = CELL, LAND, PGRD` 在 fix 时删除这些行。报 `ERROR` 时退出码非 0，bat 不覆盖 txt。规则见 §5.4。 |
| `tes3ext.lua <原.txt> <译.txt> [topics.txt] <out.ext.txt>` | 生成双语对照；原/译可用 `+` 连接多个 txt。输出名以 `.diff.txt` 结尾进入 diff 模式（只输出差异、不报未匹配警告），用于 Mod/补丁差分。抽取 `NAME→FNAM`、`BOOK FNAM+TEXT`、`CLAS/RACE/BSGN FNAM+DESC`、`GMST.STRV`、`FACT.FNAM/RNAM`、`MGEF/SKIL.DESC`、`INFO.NAME/BNAM` 等；脚本内 `SCTX/BNAM` 用 `extScr` 抽取 `MessageBox/Say/Choice`（键后缀 `m1/s1/c1`）。topics 以 `[中文]=>[英文]` 反向使用；`noTrans` 白名单跳过确认无需翻译项。输出规则见 §5.3。 |
| `tes3fix.lua <in.txt>` | **原地**规范 `*.ext.txt` 中文标点/空格（全角句读、`%PCxxx` 周围、多余空格等），保留行尾 `{...}` 并只处理正文；GBK 编码脚本；`fixQuot` 当前未启用（直接 `return line`）。打印 `done! (N fixed)`。 |
| `tes3mod.lua <原.txt> <译.ext.txt> [topics.txt] <out.txt>` | 按 ext 替换 `NAME/FNAM/DESC/TEXT/STRV/RNAM/INFO.NAME/INFO.BNAM/SCTX` 等字段，并在脚本/对话（`AddTopic/MessageBox/Say/Choice`）中做话题/文本替换；topics 以 `[英文]=>[中文]` 正向使用。特殊处理：`CLAS.FNAM` 空值、`FACT.RNAM` 序号、`DIAL.DATA [00]` 行的话题名替换、`modScr` 逐行扫描（保留 `;` 注释）。打印替换计数与 WARN（见 §5.5）。 |
| `tes3enc.lua <in.txt> <out.esm\|esp>` | 写回二进制，自动回填 `GRUP`/`XXXX` 长度并忽略 `<`/`>` 压缩标记。参数含 `tes3cn` 时报告非 GB2312 字符；`goodGBK` 是「霞鹜文楷 GB」允许的非 GB2312 字符白名单（呣、啰、嘚…），更换字体时维护。输入须为 GBK 字节。 |

### 4.2 辅助/校验/术语工具

**批量与 AI**
- `tes3ext2.lua`：把 ext 拆成按 tag 的批次文件（`*.FNAM/DESC/SCTX` 等纯文本；`INFO/` 下按话题输出 `.k.txt/.e.txt` 每行一条；`BOOK/` 按书名一文件）并生成 `terms.csv`；多行用 `<n/>` 标记。**GBK 脚本**。
- `tes3mod2.lua`：把同结构译文文件（行数需一致）按指定 tag 合并回 ext（UTF-8↔本地代码页转换）；参数 `ext 文件 tag 原文.txt 译文.txt`。
- `openai.lua`：通过 `curl` + Windows FFI 调 OpenAI 兼容接口（默认 `http://127.0.0.1:8080/v1/chat/completions`，即 llama-server）；`luajit openai.lua [settings.lua] in.txt out.txt` 按行批量，自动控制上下文（临时文件 `openai.tmp.json`）。
- `openai.trans.lua`：翻译预设；硬编码读取当前目录 `terms_td_tr_f.csv` 构建术语树并注入提示词，要求输出 ```` ``` ```` 代码块且行数一致，过滤 `<think>`。修改时同步检查 `filter_lines_in/filter_line_out` 的换行逻辑。

**校验/一致性**
- `tes3check.lua [minLen=20] [maxLen]`：检查 ext 中相同原文的不同译文，打印到 stdout。
- `tes3match.lua "英文词" "中文词"`：在 3 个基础 ext 中查找"出现英文但未出现指定译文"的条目。
- `tes3forbid.lua`：扫描 `topics.txt`、`Morrowind.cel`、基础 ext、`terms.csv`，按 `forbids` 的字符串/函数规则报告禁用译名（改译名规范时维护，**GBK**）。
- `tes3merge.lua old.txt new.txt patch_from.txt patch_to.txt`：把两个 ext 版本的差异合并进补丁/发布版，冲突仅计数。
- `tes3name.lua`：从 `NPC_.FNAM` 抽取人名并检查一致性（`fixed` 词表 + 词频），stdout 输出（常用 `> name.txt`）。**GBK**。
- `tes3quest.lua`：用 ext 任务名翻译覆盖生成 `mods/SkyrimStyleQuest/Scripts/SSQN/qnamelist_cn.lua`。
- `check_topic2.lua`（ext 中译文含译词而原文缺失对应英文词）、`check_topic3.lua`（统计/筛选 `{...}` 话题标注数量）。`check_topic3.lua` 为 **GBK**。

**地名（`.cel`）与 topic**
- `tes3ext_cel.lua`：从 raw txt 的 `-CELL/CELL.NAME` 与脚本 `PositionCell` 提取地名，输出 `原文\t原文` 的 `.cel`。
- `diff_cel.lua A.cel B.cel`：输出 `- / +` 差异。
- `merge_cel.lua A.cel [B.cel ...] AB.cel`：合并，`ADD/OVERWRITE` 常量控制是否只取 A/覆盖。
- `trim_cel.lua A.cel [B.cel ...] Z.cel`：从 Z 中删除 A/B 已有条目（原地写 Z）。
- `merge_topic.lua A.txt [B.txt ...] AB.txt`：合并 topics（冲突报错、保留已有非自身映射、排序输出）；bat 注释有 `merge_topic.lua ..\nexus\topics.txt topics.txt topics_TD.txt` 示例。
- `update_topic.lua topicA.txt topicB.txt`：用 A 覆盖更新 B（原地写 B）。

**术语与词频**
- `terms_ext.lua terms.json terms.csv`：Paratranz JSON → 三列 CSV。
- `terms_split.lua <terms.csv|*.cel> <out.csv>`：拆分 `'s`/逗号列表/`·` 等为细粒度术语（含 `addIgnored/subIgnored` 例外）。**GBK**。
- `terms_merge.lua <out.csv> <in1.csv> ... [-] ...`：合并去重计数为 `译1[n]|译2[m]` 格式，`-` 后表示 ifAbsent。
- `words.lua`：读 `../ECDICT/ecdict.csv` 生成 `words.txt`；当前默认调用 `calcWords()` 统计未翻译英文词频输出 `words1.txt`（切换调用 `extWords()`）。

**其他游戏字符串与杂项**
- `str_dec.lua <STRINGS|ILSTRINGS|DLSTRINGS> <out.txt>`：解包为 `<index> text`（`.strings` 无长度前缀自动识别）。
- `str_enc.lua <in.txt> <out>`：重新打包为对应字符串文件（重复串去重）。
- `str_ext.lua <esm.txt> <en前缀> <zh前缀> <out.ext.txt>`：对齐 Skyrim/Fallout4/Starfield 的 `esm txt + *.strings.txt` 生成 ext（`tags` 表定义字段类别，多行 `'''`，缺失 `<NA>`；前缀用 `-` 表示无译文）。
- `str_mux.lua <input.1.ext.txt> ... <output.mux.ext.txt>`：多列译文合并为混合 ext。
- `mods/yaml_trans.lua`：用 `"key": "译文"` 对照表（arg1）回填 OpenMW 模板 yaml（arg2）生成 arg3（默认覆盖 arg2）。
- `mods/PatchForPurists/filterdiff.py` / `sortdiff.py`：解析 `> key` + 原文 + 修正文 diff 文本（UTF-8，仅标准库）。`--prefix` 删除指定前缀条目；`sortdiff.py` 按字符频次绝对差降序输出（产物 `sort.diff.txt` 未跟踪）。

---

## 5. 格式、编码与规则（**修改前必读**）

### 5.1 编码与换行

- **GBK(CP936) + CRLF**：所有数据 `.txt`、`*.ext.txt`、`topics*.txt`、`terms*.csv`。原版抽取文本（`Morrowind.txt` 等）为 **Windows-1252**（非 ASCII 用 `$XX` 转义）。
- `.cel` 为 GBK + LF（`英文\t中文`）；`README.md`、多数 Lua、`OblivionRemastered/ai_prompt.txt` 为 UTF-8。
- **GBK 编码的 Lua 脚本（含中文字面量，禁止以 UTF-8 重存）**：`check_topic3.lua`、`terms_split.lua`、`tes3ext2.lua`、`tes3fix.lua`、`tes3forbid.lua`、`tes3name.lua`。LuaJIT 对字节透明，但中文字符串比较依赖原字节。
- 编辑/脚本处理时明确指定编码且不做转换（Python 用 `encoding='gbk'/'utf-8'` + `newline=''`）。

### 5.2 raw `.txt`（`tes3dec` 格式）

```
-ACTI
 NAME "item_id"
 FNAM "显示名称"
-INFO
 INFO.INAM "123$00"
 INFO.NAME "..."
```
- 字符串两端 `"`，内部 `"` 写 `""`；不可显示字节写 `$XX`：`$0A` LF、`$0D` CR、`$85` …、`$92` ’、`$93` “、`$94` ”、`$AD` soft hyphen、`$E9` é、`$EF` ï、`$FA` ú、`$$` 表示 `$`；`\r\n` 可原样。
- 二进制为 `[HEX ...]`；`#` 开头为注释行（`tes3dec` 为 `INFO.SCVR` 条件生成注释说明）。
- 多行字符串在 ext 中用 `"""..."""`（TES3）或 `'''...'''`（Skyrim/Fallout/Starfield）包裹，内容不得含对应三连引号。

### 5.3 `.ext.txt` 双语对照

```
> KEY
English original
中文翻译 或 ###
```
- 块间空行分隔；`###` = 未翻译（沿用原文）；多行/空串用三引号。
- 键示例：`NPC_.FNAM <name>`、`BOOK.TEXT <name>`、`INFO.NAME <小写对话名或 greeting 0> <INFO.INAM数字ID>`、`SCPT.SCTX <script> m1/s1/c1`、`FACT.RNAM <name> <idx>`；Skyrim/Fallout/Starfield 键含 `<idx>`/`<i idx>`/`<d idx>`；Oblivion 为 `ST_Kind::LOC_XX_...`。
- **`INFO.INAM` 当前是数字 ID（`$00` 结尾），不是话题文字，禁止翻译**；对话话题在 `DIAL.NAME`（§5.4）。
- **`{译词1,译词2}` 后缀**：`check_topic` 生成的"译文缺少关键词呼应"待办标注，`tes3fix` 保留并只改正文。**`tes3mod.lua` 不会剥离它**（实测会原样写进 `INFO.NAME`），出 esp 前必须处理并从 ext 译文删除；仓库 ext 中现存数千条属正常待办。
- `tes3mod2.lua` 拆分/回填用 `<n/>` 作行分隔占位符；`str_mux` 混合格式另有 `<NA>`。

### 5.4 关键词（topic）专题规则

- **定义**：只有 `DIAL` 且 `DIAL.DATA [00]`（Topic）的 `DIAL.NAME`（去尾部 `$00`）是关键词。`DIAL.DATA` 01 Voice / 02 Greeting / 03 Persuasion / 04 Journal **不进入 topics 体系，不要翻译其 `DIAL.NAME`**（否则 `unmatched DIAL.NAME`）。`INFO.INAM` 是数字匹配 ID，不译。
- **映射文件**：每行 `[英文原词] => [中文译名]`，GBK+CRLF、无 BOM、行尾无多余字符；左侧英文**必须全小写**（脚本用 `lowerGBK` 仅折叠 ASCII，大写会 `undefined topic`）；右侧 ASCII 字母亦保持小写一致。译名内避免 `[ ]`、换行、`$`、`$00`，避免生僻非 GB2312 字符（会显示在 UI）。
- **严格双向唯一**：同表内左、右两侧都不得重复（`duplicated topic` / `duplicated checkTopic` / `merge_topic` 冲突）。两个英文话题不得译成同一中文名（语义相同也要区分）；重复关键词曾导致任务卡死（提交 `6349b90`）。未翻译话题可写 `[x] => [x]`，但不能缺行。
- **两种方向**：`tes3ext` 用 `[中文]=>[英文]`（还原 `DIAL.NAME` 以拼 `INFO.NAME` 键）；`tes3mod` 用 `[英文]=>[中文]`（改写 `DIAL.NAME` 与脚本 `AddTopic` 等）。任一环节用旧表都会键不匹配。
- **全链路同步**：改 `topics*.txt` → `check_topic` 无 `ERROR` → `tes3cn_topic.bat` 覆盖 txt → `check_topic` 重建/`tes3ext` 重建 ext → 同步正文中文话题名与术语表（`terms*.csv`、`.cel`、`tes3forbid.lua`）→ `tes3mod` → `tes3enc`。不要手改 `tes3cn_*.txt` 的 `DIAL.NAME` 却不更新 topics/ext。
- **子项目表层级**：根 `topics.txt`（基础游戏）；各子项目本地 `topics.txt` + 合并表——`TamrielData/topics_TD.txt`、`TamrielRebuilt/topics_TD_TR.txt`、`Sky_Main/topics_TD_Sky.txt`、`Cyr_Main/topics_TD_Cyr.txt`、`TamrielRebuiltFactions/topics_TD_TR_F.txt`、`OAABData/topics_OD.txt`。合并表由 `merge_topic.lua` 生成；改上游表后需重新合并下游并确认 bat 引用表名。跨表已有不一致（`[1000-drake pledge]` 根表“承诺金”、OAAB 表“押金”），以目标流程所用表为准。
- **正文呼应**：`check_topic` 扫描 `INFO.NAME` 中出现的 topic，译文须出现对应中文译名，缺失则向 `*.fix.txt` 行尾追加 `{译名,...}`。中文按 GBK 子串匹配（无词边界），译名避免过短/过泛（如“事”“工作”“卫兵”）导致误判；含空格/连字符/撇号的原词（`1000-drake pledge`、`kagrenac's enchantments`）合法。
- **`AddTopic` 必须可映射**：`check_topic` 对 txt 中 `AddTopic ""xxx""` 查不到映射报 `WARN: not found topic at line`（`;AddTopic""` 注释行除外）；`tes3mod` 改脚本时找不到会报 `not found topic(1/2/3)` 并保留英文，导致中文版指向不存在的话题、破坏任务/话题解锁；发布前应清零此类 WARN。
- **自检**：`check_topic` 无 `ERROR`/未处理 `TOPIC UNMATCHED`；`tes3mod` 无 `not found topic`/`unmatched translation key`；`tes3enc` 无非预期 GB2312 告警；辅以 `tes3forbid/tes3check/tes3name`。

### 5.5 常见告警与错误

- `check_topic.lua`：`ERROR:`（topics 无效/重复/未定义）中断流程；`WARN: not found topic at line`、`unmatched DIAL.NAME`、stdout 的 `TOPIC UNMATCHED`/`NOT FOUND KEY` 需人工核对。
- `tes3ext.lua`：`unmatched key`、`unused key`、`duplicated key`、`ERROR: found """ in string`。
- `tes3mod.lua`：`unmatched translation key`（ext 原文与当前 txt 不一致，常见于 Mod 更新）、`not found translation key`（ext 缺条目）、`not found topic`、`unused key`、`unmatched lines(N)`。
- `tes3enc.lua`：`chars not in GB2312: [...]`（提示）；`ERROR: invalid header/param/binary at line N`（txt 被破坏/手改错）。
- `tes3fix.lua`：`ERROR: unknown end/mark`（原文标点组合不在 `trans`）、`unexpected half char`（GBK 半个字符）、`WARN: too many space in translation`。
- **大量 `WARN` 属正常**，需区分“真缺翻译”和“原文版本变动”；`ERROR:`/`error()` 才会中断。

---

## 6. 各子工程说明

### 6.1 TES3 子目录、`nexus/` 与 `mods/`

- **子目录**：结构/流程见 §2.2；其中 `TamrielRebuilt/l10n`、`TamrielData/l10n` 是随 Mod 发布的 OpenMW 多语言 YAML 快照（`en.yaml`、`zh_CN.yaml` 及 `.2608.yaml` 版本）。
- **`nexus/`**：发布快照。`nexus/README.md` 记录发布顺序（`Morrowind.cel` 去重排序；`tes3cn_*.esp` → dec/trim/topic/ext/fix）。其中的 `.txt/.ext.txt/.esp` 是发布版本，勿与根目录工作文件混淆；bat 位于 `nexus/`，引用 `..\tes3*.lua`，无 enc 脚本。
- **`mods/`（OpenMW Mod）**：
  - 多数 Mod 翻译 `l10n/<ModId>/zh_CN.yaml`（部分有 `en.yaml`/`ru.yaml`）；只改 value，保持 key/缩进/引号/`\n` 转义与 `en.yaml` 对应；`yaml_trans.lua` 可批量回填。`DynamicActors` 等为无引号标识符 + 多行拼接，`BetterBars` 等为带引号平铺键。
  - `PatchForPurists/`、`UnofficialMorrowindPatch/`：插件补丁模式，含 `.esm`、`*.txt/.diff.txt` 与 `tes3cn_dec/diff/trim.bat`。用根目录 `tes3ext.lua "Morrowind.txt+Tribunal.txt+Bloodmoon.txt" <Mod.txt> ../../topics.txt <Mod.diff.txt>` 生成差异（`PatchForPurists` 先 `tes3trim`），翻译 diff 后再构建汉化补丁；配套 `filterdiff.py`/`sortdiff.py`。
  - 其余 Mod 目录自带 `.omwscripts`、`scripts/`、l10n 及贴图/网格/声音等原 Mod 资源，**不要为汉化擅改资源**。
  - `QuickLoot` 分支对应该 Mod，但当前 `main` 已含该目录，切换/合并前先看 `git log`。

### 6.2 `OblivionRemastered/`（UE `.locres`）

- 外部工具（非本仓库源码，见脚本注释）：`repak.exe`、`UE4localizationsTool.exe`+`Csv.dll`、`UnrealLocres.exe`、`oo2core_9_win64.dll`；`.pak`、`*_P/`、`oo2core_9_win64.dll` 被 `.gitignore` 忽略。
- 流程：`Game.en.locres`/`Game.locres` → `UE4localizationsTool export` 得 `*.locres.txt`（`key=value`）→ `luajit tes4ext.lua Game.en.locres.txt Game.locres.txt Game.ext.txt`（键 `ST_Kind::LOC_XX_...`，`<lf>` 转换行，多行 `"""`）。补丁解包：`extract_patch.bat` → `Game.fix.ext.txt`；`extract_patch_tc.bat` → 繁体 `Game.tc.ext.txt`。回写：`make_patch.bat` 用 `UE4localizationsTool import Game.locres.txt` → `Game_NEW.locres` 放入 `zh-Hans_P/.../zh-Hans/Game.locres` → `repak pack zh-Hans_P`（注释保留 UnrealLocres CSV 备选流程）。字体资源见 `make_patch.bat` 注释（`NotoSerifSC-*.ufont`）。
- `tes4ext.lua` 参数顺序为 `en_txt locres_txt out_ext`（与 `tes3ext` 不同）；`tes4trim.lua` 是**未完成 TODO 骨架**，不可用。
- `ai_prompt.txt`：英→简中 AI 翻译提示词模板；`misc.txt`：用 `tes3dec` 批量解 Oblivion DLC/补丁 esp 的命令及日志。
- `Game.ja.locres(.txt)`、`Game.ru.locres(.txt)` 为未跟踪的其他语言参考，勿提交/覆盖。

### 6.3 `Fallout4/`、`Starfield/`

- 仅 `*.ext.txt`（Fallout4+6 DLC+`LondonWorldSpace.ext.txt`；Starfield 单文件），由 `tes3dec`+`str_dec`+`str_ext` 产出（命令见 `str_ext.lua` 顶部注释）；多行 `'''`，缺失 `<NA>`。

---

## 7. 修改约束（AI 硬约束清单）

1. **编码**：不得重编码/统一换行；GBK 数据与 §5.1 的 GBK 脚本必须按原字节编辑。
2. **不要手改二进制**：`.esm/.esp` 只由 `tes3enc`/外部工具生成；`.esp` 默认被忽略，覆盖前确认。
3. **原地写入风险**：`tes3fix.lua`、`tes3mod2.lua`、`merge_cel.lua`、`trim_cel.lua`、`update_topic.lua`、`terms_merge.lua` 与各 `.bat`（`move /y`）会覆盖文件；未跟踪/忽略产物无法靠 `git checkout` 恢复，改动前先备份或复制到临时目录测试。
4. **工作目录敏感**：脚本依赖相对路径（`topics.txt`、`tes3cn_*.ext.txt`、`terms_td_tr_f.csv`、`../ECDICT/ecdict.csv`、`mods/SkyrimStyleQuest/...`），必须在数据目录执行；bat 已 `pushd %~dp0`。
5. **解包参数**：原版 `1252`、汉化 `gbk`、存档 `utf8`；`tes3trim/ext/fix/mod` 只接受 `tes3dec raw` 文本。
6. **topic 变更**：严格遵循 §5.4 全链路，不单改一处；注意 `{}` 标注不得留在最终 ext 译文（§5.3）。
7. **译名规范**：同步维护 `topics*.txt`、`*.cel`、`terms*.csv`、`tes3forbid.lua`、`tes3name.lua` 并跑校验脚本。
8. **区分 WARN/ERROR**：处理策略见 §5.5。
9. **未跟踪/生成物**：`errors.txt`、`*.esp`、`~$*`、`OblivionRemastered` 的 `pak/_P/dll`、`openai.tmp.json` 已忽略；当前 `git status` 还有本地实验文件（`name.txt`、`tes3cn.txt`、`tes3cn.ext.txt`、`tes3cn_Morrowind1.txt`、`test*.omwsave*`、`Quicksave*`、`work.eeWorkspace`、`OblivionRemastered/Game.{ja,ru}.*`、`PatchForPurists/sort.diff.txt` 等），勿当正式产物；**不要 `git clean -fdx`**。
10. **大文件/性能**：`TR_Mainland.txt` ~69MB、`tes3cn_TR_Mainland.txt` ~65MB、`Morrowind.txt` ~21MB；全量脚本可能耗时数秒到数分钟，调试先用小样本/副本。
11. **AI 翻译脚本**：依赖本机 `curl` 与本地 OpenAI 兼容服务，失败报 `callAiFile failed`；`openai.trans.lua` 硬编码 `terms_td_tr_f.csv`，改提示词/解析时同步核对换行与空行逻辑。
12. **外部资源**：`OblivionRemastered` 工具为他方软件；`mods/` 含原 Mod 版权资源与强制跟踪的 `.esm`，勿擅改或传播。
13. **平台**：项目假设 Windows（bat、`move /y`、`2>nul`、FFI、zlib1）；bash 下等价命令需自行调整。
14. **Git**：有双远端与 `QuickLoot` 分支；不 amend/强推已推送历史（除非用户明确要求）。

---

## 8. 常用命令速查

```bat
:: 基础游戏（根目录；实际 .bat 已封装）
luajit tes3dec.lua Morrowind.esm 1252 raw ^> Morrowind.txt
luajit tes3trim.lua Morrowind.txt ^> Morrowind.trim.txt ^&^& move /y Morrowind.trim.txt Morrowind.txt
luajit check_topic.lua topics.txt ^> errors.txt
luajit tes3ext.lua Morrowind.txt tes3cn_Morrowind.txt topics.txt tes3cn_Morrowind.ext.txt
luajit tes3fix.lua tes3cn_Morrowind.ext.txt
luajit tes3mod.lua Morrowind.txt tes3cn_Morrowind.ext.txt topics.txt tes3cn_Morrowind.txt
luajit tes3enc.lua tes3cn_Morrowind.txt tes3cn_Morrowind.esp

:: 子目录示例（TamrielData）
cd TamrielData
..\luajit ..\check_topic.lua topics_TD.txt Tamriel_Data.txt tes3cn_Tamriel_Data.txt tes3cn_Tamriel_Data.fix.txt ^> errors.txt
..\luajit ..\tes3ext.lua Tamriel_Data.txt tes3cn_Tamriel_Data.txt topics_TD.txt tes3cn_Tamriel_Data.ext.txt
..\luajit ..\tes3mod.lua Tamriel_Data.txt tes3cn_Tamriel_Data.ext.txt topics_TD.txt tes3cn_Tamriel_Data.txt
..\luajit ..\tes3enc.lua tes3cn_Tamriel_Data.txt tes3cn_Tamriel_Data.esp

:: 拆分批次 / 合并回 ext
luajit tes3ext2.lua tes3cn_Morrowind.ext.txt ~$ext2
luajit tes3mod2.lua tes3cn_Morrowind.ext.txt ACTI.FNAM ~$ext2\ACTI.FNAM.txt ~$ext2\ACTI.FNAM.c.txt

:: 校验 / 术语 / AI
luajit tes3check.lua 20
luajit tes3forbid.lua
luajit tes3name.lua ^> name.txt
luajit tes3match.lua "Dwemer" "锻莫"
luajit terms_ext.lua terms.json terms.csv
luajit terms_split.lua terms.csv terms_split.csv
luajit terms_merge.lua terms.csv part1.csv part2.csv - terms.csv
luajit openai.lua openai.trans.lua input.txt output.txt
```

> cmd 中 `^>`/`^&` 为转义写法；bash 直接用 `>`、`&&`。
