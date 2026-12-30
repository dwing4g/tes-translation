@echo off
setlocal
pushd %~dp0

rem del topics.txt
rem ..\luajit ..\check_topic.lua topics.txt Tamriel_Data.txt tes3cn_Tamriel_Data.txt tes3cn_Tamriel_Data.fix.txt > errors.txt
rem ..\luajit ..\merge_topic.lua ..\nexus\topics.txt topics.txt topics_TD.txt

..\luajit ..\check_topic.lua topics_TD.txt Tamriel_Data.txt tes3cn_Tamriel_Data.txt tes3cn_Tamriel_Data.fix.txt > errors.txt

if %errorlevel% == 0 (
move /y tes3cn_Tamriel_Data.fix.txt tes3cn_Tamriel_Data.txt
echo tes3cn_Tamriel_Data.txt UPDATED!
)

pause
