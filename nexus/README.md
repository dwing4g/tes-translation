本目录保存 Nexus Mods 网站发布的汉化版。它与根目录版同源，两个版本并列发布，少量名词和关键词的译法不同。日常开发以根目录为主，本目录的 `.txt` 文件仅供只读参考。

以下是发布版的整理步骤。批处理会覆盖文本，如需复现，请在保留相对目录结构的副本中运行。原流程中 `tes3cn_topic.bat` 和 `tes3cn_fix.bat` 各连续运行两次。

- Morrowind.cel
  - trim lines
  - sort lines
  - remove duplicated lines

- tes3cn_*.esp
  - tes3cn_dec.bat
  - tes3cn_trim.bat
  - tes3cn_topic.bat
  - tes3cn_topic.bat (二次执行可能有新的补充)
  - tes3cn_ext.bat
  - tes3cn_fix.bat
  - tes3cn_fix.bat (二次执行可能有新的修正)
