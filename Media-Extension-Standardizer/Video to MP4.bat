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
pushd "%~dp0"
set "count=0"
set "duplicates=0"
set "failed=0"
echo.
echo  [START]  Video Extension Standardizer
echo  [DIR]    "%~dp0"  (including all subfolders)
echo  ============================================================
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
if /i not "%%~xf"==".mp4" (
call :RenameToMp4 "%%f" "%%~dpf" "%%~nf"
)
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
echo.
popd
timeout /t 10
endlocal
goto :eof

:RenameToMp4
:: %1 = full path of the source file
:: %2 = directory of the source file (trailing backslash included)
:: %3 = base file name without extension
:: Renames the file to "<base>.mp4", or "<base> (N).mp4" when a file with
:: that name already exists. Delayed expansion stays OFF so file names keep
:: their literal "!" characters; only the suffix counter uses it.
if not exist "%~2%~3.mp4" (
ren "%~1" "%~3.mp4" 2>nul && (
echo  [OK]     "%~nx1"  --^>  "%~3.mp4"
set /a "count+=1"
) || (
echo  [FAIL]   "%~nx1"  --  Access denied or file locked
set /a "failed+=1"
)
goto :eof
)
setlocal EnableDelayedExpansion
set "suffix=1"
:RUN_loop
if exist "%~2%~3 (!suffix!).mp4" (
set /a "suffix+=1"
goto RUN_loop
)
endlocal & set "RM_SUFFIX=%suffix%"
ren "%~1" "%~3 (%RM_SUFFIX%).mp4" 2>nul && (
echo  [DUP]    "%~nx1"  --^>  "%~3" ^(%RM_SUFFIX%^).mp4  --  duplicate avoided
set /a "duplicates+=1"
) || (
echo  [FAIL]   "%~nx1"  --  Access denied or file locked
set /a "failed+=1"
)
goto :eof

