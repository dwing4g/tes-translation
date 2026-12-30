@echo off
setlocal
pushd %~dp0

rem del topics.txt
rem ..\luajit ..\check_topic.lua topics.txt TR_Factions.txt tes3cn_TR_Factions.txt tes3cn_TR_Factions.fix.txt > errors.txt
rem ..\luajit ..\merge_topic.lua ..\TamrielRebuilt\topics_TD_TR.txt topics.txt topics_TD_TR_F.txt

..\luajit ..\check_topic.lua topics_TD_TR_F.txt TR_Factions.txt tes3cn_TR_Factions.txt tes3cn_TR_Factions.fix.txt > errors.txt

if %errorlevel% == 0 (
move /y tes3cn_TR_Factions.fix.txt tes3cn_TR_Factions.txt
echo tes3cn_TR_Factions.txt UPDATED!
)

pause
