@echo off
setlocal
pushd %~dp0

rem del topics.txt
rem ..\luajit ..\check_topic.lua topics.txt Cyr_Main.txt tes3cn_Cyr_Main.txt tes3cn_Cyr_Main.fix.txt > errors.txt
rem ..\luajit ..\merge_topic.lua ..\TamrielData\topics_TD.txt topics.txt topics_TD_Cyr.txt

..\luajit ..\check_topic.lua topics_TD_Cyr.txt Cyr_Main.txt tes3cn_Cyr_Main.txt tes3cn_Cyr_Main.fix.txt > errors.txt

if %errorlevel% == 0 (
move /y tes3cn_Cyr_Main.fix.txt tes3cn_Cyr_Main.txt
echo tes3cn_Cyr_Main.txt UPDATED!
)

pause
