### 以 Tamriel Rebuilt 为例从 esm/esp 生成汉化初始状态

以下命令在 `TamrielRebuilt` 目录下用 `cmd.exe` 运行。已有译文时跳过初始化，直接从[开始翻译](#开始翻译)继续，以免覆盖词表和对照文本。

1. 从 [Tamriel Rebuilt 的 Nexus Mods 页面](https://www.nexusmods.com/morrowind/mods/42145) 下载主文件,
   并从其压缩包中取出`TR_Mainland.esm`放到当前目录(即TamrielRebuilt子目录).

2. 在当前目录运行下面命令, 把`TR_Mainland.esm`转换为`TR_Mainland.txt`:

   `..\luajit ..\tes3dec.lua TR_Mainland.esm 1252 raw > TR_Mainland.txt`

   如果`esm/esp`文件比较大, 需要耐心等待. 转换完成后, 后续文本处理只需用到导出的文件.

3. 再运行下面命令, 从`TR_Mainland.txt`提取cel文件, 生成`TR_Mainland.cel`:

   `..\luajit ..\tes3ext_cel.lua TR_Mainland.txt > TR_Mainland.cel`

4. 再运行下面命令, 从`TR_Mainland.txt`精简掉跟汉化无关的内容, 生成`TR_Mainland.trim.txt`:

   `..\luajit ..\tes3trim.lua TR_Mainland.txt > TR_Mainland.trim.txt`

5. 再运行下面命令, 把`TR_Mainland.trim.txt`改名并覆盖`TR_Mainland.txt`:

   `move /y TR_Mainland.trim.txt TR_Mainland.txt`

6. 从`TR_Mainland.txt`提取关键词. 仅当`topics.txt`不存在时才会生成初始词表, 已有词表请保留:

   `..\luajit ..\check_topic.lua topics.txt TR_Mainland.txt TR_Mainland.txt TR_Mainland.fix.txt`

7. 再运行下面命令, 从`TR_Mainland.txt`生成初始的对照文本文件`tes3cn_TR_Mainland.ext.txt`:

   `..\luajit ..\tes3ext.lua TR_Mainland.txt TR_Mainland.txt topics.txt tes3cn_TR_Mainland.ext.txt`

### 开始翻译

1. 如下方式翻译修改`topics.txt`的每一行:

   `[a new dealer] => [一个新经销商]`

   修改`topics.txt`后, 与 Tamriel Data 的词表合并. 确认输出`saving`并核对差异后, 将新表`topics_TD_TR.new.txt`改名为`topics_TD_TR.txt`, 替换旧表.

   `..\luajit ..\merge_topic.lua ..\TamrielData\topics_TD.txt topics.txt topics_TD_TR.new.txt`

2. 如下方式翻译修改`tes3cn_TR_Mainland.ext.txt`的`###`部分, `###`表示上一行文字尚未翻译.
   翻译时需注意多行文本和转义方法, 见[上层说明](../README.md)的`字符串格式`和`转义符号`两段.
```
> SCPT.SCTX TR_m3_Aim_SecretWallSc m2
Yes
是
```

### 从对照文本生成 esp 格式汉化补丁

1. 使用合并词表`topics_TD_TR.txt`, 从原文和对照文本生成`tes3cn_TR_Mainland.txt`:

   `..\luajit ..\tes3mod.lua TR_Mainland.txt tes3cn_TR_Mainland.ext.txt topics_TD_TR.txt tes3cn_TR_Mainland.txt`

   可能会输出一些警告(WARN)和错误(ERROR)信息, 如有错误信息, 说明无法生成出正常的`tes3cn_TR_Mainland.txt`.
   可按警告和错误提示修正并重做此步.

2. 用同一份合并词表检查关键词. 核对控制台输出和`errors.txt`, 如需修正译文, 修改对照文本后重新生成并检查.

   `..\luajit ..\check_topic.lua topics_TD_TR.txt TR_Mainland.txt tes3cn_TR_Mainland.txt tes3cn_TR_Mainland.fix.txt > errors.txt`

3. 再运行下面命令, 从`tes3cn_TR_Mainland.txt`生成`tes3cn_TR_Mainland.esp`:

   `..\luajit ..\tes3enc.lua tes3cn_TR_Mainland.txt tes3cn_TR_Mainland.esp`

### NexusMods 相关地址

- Tamriel Data CN: https://www.nexusmods.com/morrowind/mods/54231
- Tamriel Rebuilt CN: https://www.nexusmods.com/morrowind/mods/54240
