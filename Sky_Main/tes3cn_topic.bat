@echo off
setlocal
pushd %~dp0

rem del topics.txt
rem ..\luajit ..\check_topic.lua topics.txt Sky_Main.txt tes3cn_Sky_Main.txt tes3cn_Sky_Main.fix.txt > errors.txt
rem ..\luajit ..\merge_topic.lua ..\TamrielData\topics_TD.txt topics.txt topics_TD_Sky.txt

..\luajit ..\check_topic.lua topics_TD_Sky.txt Sky_Main.txt tes3cn_Sky_Main.txt tes3cn_Sky_Main.fix.txt > errors.txt

if %errorlevel% == 0 (
move /y tes3cn_Sky_Main.fix.txt tes3cn_Sky_Main.txt
echo tes3cn_Sky_Main.txt UPDATED!
)

pause
