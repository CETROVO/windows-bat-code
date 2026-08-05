@echo off
title 磁盘填充实验 - 从1GB递减至1字节（支持指定盘符）
setlocal enabledelayedexpansion

:: 获取目标盘符（参数1，默认C:）
set DRIVE=%1
if "%DRIVE%"=="" set DRIVE=C:
:: 如果用户输入的是 D 而不是 D:，自动补上冒号
if not "%DRIVE:~-1%"==":" set DRIVE=%DRIVE%:

:: 验证盘符是否有效（检查是否存在）
if not exist "%DRIVE%\" (
    echo 错误：盘符 %DRIVE% 不存在或不可访问。
    pause
    exit /b 1
)

set TARGET_DIR=%DRIVE%\KILL_DISK
set LOG_FILE=%TARGET_DIR%\fill_log.txt
set FILE_COUNT=1

:: 创建隐藏目标文件夹
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"
attrib +h "%TARGET_DIR%"

:: 写入日志头
echo 开始时间：%date% %time% > "%LOG_FILE%"
echo 测试目录：%TARGET_DIR% >> "%LOG_FILE%"
echo 初始目标大小：1GB（1073741824 字节） >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

:: 初始大小：1GB
set /a current_size=1073741824

:main_loop
:: 尝试创建当前大小的文件
set FILE_NAME=%TARGET_DIR%\fill_%FILE_COUNT%.tmp
echo 尝试写入 %current_size% 字节（文件 %FILE_COUNT%）...
fsutil file createnew "%FILE_NAME%" %current_size% >nul 2>&1

if errorlevel 1 goto reduce_size

:: 写入成功：记录并继续
echo 写入成功：%current_size% 字节（文件 %FILE_COUNT%） >> "%LOG_FILE%"
set /a FILE_COUNT+=1
goto main_loop

:reduce_size
:: 写入失败：减小尺寸（减半，并确保至少为1）
if %current_size% LEQ 1 goto done
set /a current_size=current_size/2
if %current_size% EQU 0 set current_size=1
echo 写入失败，降低目标值至 %current_size% 字节 >> "%LOG_FILE%"
goto main_loop

:done
echo 无法写入任何字节。结束测试。 >> "%LOG_FILE%"
echo 结束时间：%date% %time% >> "%LOG_FILE%"
echo 总共创建了 %FILE_COUNT% 个文件。 >> "%LOG_FILE%"
echo 测试完成。日志已保存至 %LOG_FILE%
pause
