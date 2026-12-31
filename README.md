# 《上古卷轴3-晨风》简体中文汉化工具链和文本

### 准备工作，将 esm/esp 转换成 txt

如果直接使用仓库中已有的 6 个 `txt` 文件，可以跳到[检查并补充关键词](#检查并补充关键词)。
如需重新导出，把原版的 3 个 `esm` 和汉化版的 3 个 `tes3cn_*.esp` 放到包含 `luajit.exe` 和转换脚本的仓库根目录。

在该目录打开 Windows 命令提示符（`cmd.exe`），依次运行以下命令。命令会覆盖同名文本，请先备份已有改动。避免用 Windows PowerShell 5.1 的 `>` 重定向这些命令，以免改变输出编码。
```bat
luajit tes3dec.lua Morrowind.esm        1252 raw > Morrowind.txt
luajit tes3dec.lua Tribunal.esm         1252 raw > Tribunal.txt
luajit tes3dec.lua Bloodmoon.esm        1252 raw > Bloodmoon.txt
luajit tes3dec.lua tes3cn_Morrowind.esp gbk  raw > tes3cn_Morrowind.txt
luajit tes3dec.lua tes3cn_Tribunal.esp  gbk  raw > tes3cn_Tribunal.txt
luajit tes3dec.lua tes3cn_Bloodmoon.esp gbk  raw > tes3cn_Bloodmoon.txt
luajit tes3trim.lua Morrowind.txt > Morrowind.trim.txt
luajit tes3trim.lua  Tribunal.txt >  Tribunal.trim.txt
luajit tes3trim.lua Bloodmoon.txt > Bloodmoon.trim.txt
move /y Morrowind.trim.txt Morrowind.txt
move /y  Tribunal.trim.txt  Tribunal.txt
move /y Bloodmoon.trim.txt Bloodmoon.txt
```
重新导出 `Morrowind.txt` 后，检查以下 `Choice` 语句的引号。仓库中的该行已修正。
```
 INFO.BNAM "Choice ""Give her the land deed' 1 ""Keep the land deed"" 2"
```
若存在上述错误，将选项 1 前的单引号改成两个半角双引号。
```
 INFO.BNAM "Choice ""Give her the land deed"" 1 ""Keep the land deed"" 2"
```

### 检查并补充关键词

关键词取自 `DIAL.DATA [00]` 对应的 `DIAL.NAME`，去掉末尾的 `$00`。`INFO.INAM` 是对话记录的 ID，不翻译。
`topics.txt` 每行一组映射，例如 `[ash statue] => [灰烬雕像]`。两侧的英文字母都用小写，原词和译名各自不能重复。

在根目录运行以下命令，检查三组原文、译文和 `topics.txt`。
```bat
luajit check_topic.lua topics.txt > errors.txt
```

如果 `topics.txt` 不存在，脚本只生成候选映射表就退出。核对映射后需再运行一次。

命令行显示进度、警告和检查汇总。出现 `ERROR:` 时，先修正错误再重新检查。
```
invalid topic file at line ... 该行映射格式错误
duplicated topic [xxx] at line ... 原词列中的 xxx 重复
duplicated checkTopic [xxx] at line ... 译名列中的 xxx 重复
undefined topic [xxx] 原文中的关键词 xxx 未在原词列定义
undefined check topic [xxx], ref [yyy] => [ID] 译文中的关键词 xxx 未在译名列定义，可能对应原词 yyy
```

即使退出码为 0，也要查看 `errors.txt`。`CHECK DONE` 中的两个计数依次对应以下问题。

- `NOT FOUND KEY` 表示找不到对应的译文记录，需核对对话名、关键词映射和 `INFO.INAM`。
- `TOPIC UNMATCHED` 表示原文提到的关键词在译文中未匹配。脚本会在修正版的正文末尾补上 `{译词一,译词二}`。这些补词会写入插件，打包前请核对。

### 最后将 txt 转换成 esp

脚本按文件生成修正版，只有需要写入修正时才会输出对应的 `tes3cn_*.fix.txt`。以下示例假设本次生成了全部 3 份修正版且已核对。某一份没有生成时，将该行的输入文件换成对应的 `tes3cn_*.txt`，不要误用上次留下的修正版。

```bat
luajit tes3enc.lua tes3cn_Morrowind.fix.txt tes3cn_Morrowind.fix.esp
luajit tes3enc.lua tes3cn_Tribunal.fix.txt  tes3cn_Tribunal.fix.esp
luajit tes3enc.lua tes3cn_Bloodmoon.fix.txt tes3cn_Bloodmoon.fix.esp
```

### 单独检查 Mod 的关键词

可以直接指定文件，无需修改 `check_topic.lua`。把新增关键词补入该 Mod 使用的词表，抽取、合成和检查时使用同一份映射。以下命令在 `TamrielRebuilt` 目录下运行。

```bat
..\luajit ..\check_topic.lua topics_TD_TR.txt TR_Mainland.txt tes3cn_TR_Mainland.txt tes3cn_TR_Mainland.fix.txt > errors.txt
```

### 转换脚本

根目录的批处理默认一次处理三部曲。编辑 `*.ext.txt` 后，请用 `tes3cn_mod.bat` 合成译文。**合成前不要运行 `tes3cn_ext.bat`**，否则会用旧译文覆盖刚修改的对照文件。

| 批处理 | 默认输入 | 输出或操作 |
|---|---|---|
| `tes3cn_dec.bat` | `tes3cn_*.esp` | `tes3cn_*.txt` |
| `tes3cn_trim.bat` | `tes3cn_*.txt` | 精简后覆盖译文 |
| `tes3cn_ext.bat` | 原文、译文、`topics.txt` | 重建 `tes3cn_*.ext.txt` |
| `tes3cn_fix.bat` | `tes3cn_*.ext.txt` | 原地修正译文标点和空格 |
| `tes3cn_mod.bat` | 原文、`tes3cn_*.ext.txt`、`topics.txt` | 重建 `tes3cn_*.txt` |
| `tes3cn_topic.bat` | 原文、译文、`topics.txt` | 检查关键词，退出码为 0 时尝试用修正版覆盖译文，运行前留意旧的 `.fix.txt` |
| `tes3cn_enc.bat` | `tes3cn_*.txt` | `tes3cn_*.enc.esp` |

`tes3dec.lua` 和 `tes3enc.lua` 也可用于 OpenMW 存档（`.omwsave`）及《上古卷轴 4/5》《辐射 3/新维加斯/4》的插件。处理《上古卷轴 5》和《辐射 4》的本地化插件时，还需读取独立的字符串表，见 [str_ext.lua](str_ext.lua)。

### 字符串格式

- `*.txt` 中的字符串两端加半角双引号，内部每个半角双引号写成两个。不可显示的字节用 `$XX` 转义，成对的 `\r\n` 换行保留原样。
- `*.ext.txt` 中的普通单行字符串不加外层引号。多行字符串和空串两端各加三个半角双引号（`"""`），内容中不能出现连续三个半角双引号。保留 `$` 转义和 `\r\n` 换行。译文为 `###` 表示尚未翻译，合成时沿用原文。

### 转义符号

`$XX` 表示一个十六进制字节。下列非 ASCII 字符按英文原版的 Windows-1252 解释。

- `$00` : NUL（常用于字符串末尾）
- `$0A` : (LF换行符)
- `$0D` : (CR换行符)
- `$85` : … (三点省略号)
- `$92` : ’ (右单引号)
- `$93` : “ (左双引号)
- `$94` : ” (右双引号)
- `$AD` : 软连字符 (GBK不支持)
- `$E9` : é (e上加第二声调)
- `$EF` : ï (i上面有两个点,GBK不支持)
- `$FA` : ú (u上加第二声调)
- `$$`  : $

### 关于编码和换行符

《晨风》英文原版 `esm/esp` 的字符串按 Windows-1252 读取，汉化版 `esp` 的字符串使用 GBK。根目录三部曲的中文工作文本、双语对照和 `topics.txt` 使用 GBK 编码和 CRLF（`\r\n`）换行。其他游戏的文本请保留各自的编码和换行格式。

### NexusMods 相关地址

- Unofficial Chinese Localisation for Morrowind by Pack Rat EN-CN: https://www.nexusmods.com/morrowind/mods/53885
- Tamriel Data(Tamriel_Data): https://www.nexusmods.com/morrowind/mods/44537
  - CHS: https://www.nexusmods.com/morrowind/mods/54231
  - Tamriel Rebuilt(TR_Mainland): https://www.nexusmods.com/morrowind/mods/42145
    - CHS: https://www.nexusmods.com/morrowind/mods/54240 https://www.nexusmods.com/morrowind/mods/56858
  - Project Tamriel: https://www.project-tamriel.com/
    - Skyrim Home Of The Nords(Sky_Main): https://www.nexusmods.com/morrowind/mods/44921
    - Project Cyrodiil(Cyr_Main): https://www.nexusmods.com/morrowind/mods/44922
    - High Rock: 3E427: (No Release Now)
    - Project Hammerfell: (No Release Now)
- OAAB Data(OAAB_Data): https://www.nexusmods.com/morrowind/mods/49042
  - CHS: https://www.nexusmods.com/morrowind/mods/53001
