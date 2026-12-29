@echo off
setlocal DisableDelayedExpansion
title Media Extension Standardizer -- Video to MP4
:: ==============================================================
::  VIDEO EXTENSION STANDARDIZER (VIDEO TO MP4)
::  Renames all recognized video file extensions to .mp4
::  Scope       : Script directory + ALL subdirectories (recursive)
::  Exclusion   : .mp4 (already the target format)
::  Conflict    : If a target .mp4 already exists, the source file
::                is renamed to "BaseName (1).mp4", "BaseName (2).mp4", etc.
::                so it is still renamed -- no file is ever
::                overwritten or deleted.
::  Status tags : [OK] [DUP] [FAIL]
::  Standards   : Windows Batch -- Safe "!\" Handling + Error Handling
:: ==============================================================
set "count=0"
set "duplicates=0"
set "failed=0"
echo.
echo  [START]  Video Extension Standardizer
echo  [DIR]    "%~dp0"  (including all subfolders)
echo  ============================================================
echo.
set "found=0"
for /r "%~dp0" %%f in (
*.avi   *.mov   *.wmv   *.flv   *.f4v
*.mkv   *.webm  *.m4v   *.3gp   *.3g2
*.mpg   *.mpeg  *.mpe   *.m1v   *.m2v   *.mpv
*.m2t   *.m2ts  *.mts   *.ts    *.vob
*.ogv   *.ogm   *.divx  *.asf
*.rm    *.rmvb  *.nsv   *.amv   *.dat
*.mod   *.tod   *.dv    *.yuv   *.y4m   *.qt
*.mxf   *.gxf
*.r3d   *.braw  *.ari   *.crm
*.bik   *.roq
) do set /a "found+=1"
echo  [FOUND]  %found% file(s) will be renamed to .mp4 (extension only,
echo           NO format conversion) in this folder and ALL subfolders:
echo           "%~dp0"
echo  Nothing is overwritten; conflicts get a " (1)", " (2)" suffix.
echo  There is no undo log. Close this window or answer N to cancel.
echo.
if "%found%"=="0" (
echo  [INFO] Nothing to rename.
timeout /t 10
exit /b 0
)
choice /c YN /n /m "Rename %found% file(s) now? [Y/N]: "
if not errorlevel 1 goto :Cancelled
if errorlevel 2 goto :Cancelled
echo.
for /r "%~dp0" %%f in (
*.avi   *.mov   *.wmv   *.flv   *.f4v
*.mkv   *.webm  *.m4v   *.3gp   *.3g2
*.mpg   *.mpeg  *.mpe   *.m1v   *.m2v   *.mpv
*.m2t   *.m2ts  *.mts   *.ts    *.vob
*.ogv   *.ogm   *.divx  *.asf
*.rm    *.rmvb  *.nsv   *.amv   *.dat
*.mod   *.tod   *.dv    *.yuv   *.y4m   *.qt
*.mxf   *.gxf
*.r3d   *.braw  *.ari   *.crm
*.bik   *.roq
) do (
set "SRC=%%f"
set "SRC_DIR=%%~dpf"
set "SRC_BASE=%%~nf"
set "SRC_NAME=%%~nxf"
call :RenameToMp4
)
echo.
set /a "total=count+duplicates+failed"
echo  ============================================================
echo   Renamed   : %count%
echo   Suffixed  : %duplicates%
echo   Failed    : %failed%
echo   ------------------------------------------------------------
echo   Total     : %total%
echo  ============================================================
if not "%total%"=="%found%" echo  [NOTE] Confirmed %found% file(s) but processed %total%: files were added or removed between counting and renaming.
echo.
set "RC=0"
if %failed% GTR 0 set "RC=1"
timeout /t 10
exit /b %RC%

:Cancelled
echo.
echo  Cancelled. No files were renamed.
timeout /t 5
exit /b 2

:RenameToMp4
:: SRC = full path, SRC_DIR = directory (trailing backslash included),
:: SRC_BASE = base name without extension, SRC_NAME = name with extension.
:: Passed through the environment, not as call arguments, so a file name
:: containing %VAR% is never re-expanded by the call. Renames the file to
:: "<base>.mp4", or "<base> (N).mp4" when that name already exists.
:: Delayed expansion stays OFF so file names keep their literal "!"
:: characters, including in the suffix branch: the counter is a plain
:: %suffix% re-read on each goto loop pass. The ren result is tested
:: with errorlevel (not an && / || chain), so a later echo can never
:: turn a success into a second, failing count.
if not exist "%SRC_DIR%%SRC_BASE%.mp4" (
ren "%SRC%" "%SRC_BASE%.mp4" 2>nul
if errorlevel 1 (
echo  [FAIL]   "%SRC_NAME%"  --  could not rename (locked, permission, path too long or name conflict)
set /a "failed+=1"
) else (
echo  [OK]     "%SRC_NAME%"  --^>  "%SRC_BASE%.mp4"
set /a "count+=1"
)
goto :eof
)
set "suffix=1"
:RUN_loop
if exist "%SRC_DIR%%SRC_BASE% (%suffix%).mp4" (
set /a "suffix+=1"
goto RUN_loop
)
ren "%SRC%" "%SRC_BASE% (%suffix%).mp4" 2>nul
if errorlevel 1 (
echo  [FAIL]   "%SRC_NAME%"  --  could not rename (locked, permission, path too long or name conflict)
set /a "failed+=1"
) else (
echo  [DUP]    "%SRC_NAME%"  --^>  "%SRC_BASE%" ^(%suffix%^).mp4  --  duplicate avoided
set /a "duplicates+=1"
)
goto :eof
