@echo off
setlocal DisableDelayedExpansion
title Media Extension Standardizer -- Image to JPG
:: ==============================================================
::  IMAGE EXTENSION STANDARDIZER (IMAGE TO JPG)
::  Renames all recognized image file extensions to .jpg
::  Scope       : Script directory + ALL subdirectories (recursive)
::  Exclusion   : .jpg (already the target format)
::  Removed     : .gif is no longer processed
::  Conflict    : If a target .jpg already exists, the source file
::                is renamed to "BaseName (1).jpg", "BaseName (2).jpg", etc.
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
echo  [START]  Image Extension Standardizer
echo  [DIR]    "%~dp0"  (including all subfolders)
echo  ============================================================
echo.
for /r "%~dp0" %%f in (
*.png   *.webp  *.avif  *.jxl
*.jpeg  *.jpe   *.jfif
*.bmp   *.tiff  *.tif
*.mng
*.heic  *.heif  *.heics *.heifs
*.svg   *.svgz
*.ico   *.cur
*.psd   *.psb
*.tga   *.exr   *.hdr   *.dpx   *.cin
*.sgi   *.rgb   *.rgba
*.jp2   *.j2k   *.jpc   *.jpx   *.jpf   *.j2c
*.jxr   *.wdp   *.hdp
*.pcx   *.pnm   *.pbm   *.pgm   *.ppm   *.pam
*.xbm   *.xpm   *.wbmp  *.dds
*.ai    *.eps
*.raw   *.dng
*.cr2   *.cr3   *.crw
*.nef   *.nrw
*.arw   *.sr2   *.srf
*.raf
*.orf
*.rw2
*.pef   *.ptx
*.dcr   *.kdc   *.k25   *.dcs   *.drf
*.mrw   *.mdc   *.srw
*.3fr   *.fff
*.iiq   *.cap   *.eip
*.rwl   *.bay   *.erf
*.mef   *.mos   *.x3f
*.rwz
*.gpr
) do (
if /i not "%%~xf"==".jpg" (
call :RenameToJpg "%%f" "%%~dpf" "%%~nf"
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

:RenameToJpg
:: %1 = full path of the source file
:: %2 = directory of the source file (trailing backslash included)
:: %3 = base file name without extension
:: Renames the file to "<base>.jpg", or "<base> (N).jpg" when a file with
:: that name already exists. Delayed expansion stays OFF so file names keep
:: their literal "!" characters; only the suffix counter uses it.
if not exist "%~2%~3.jpg" (
ren "%~1" "%~3.jpg" 2>nul && (
echo  [OK]     "%~nx1"  --^>  "%~3.jpg"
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
if exist "%~2%~3 (!suffix!).jpg" (
set /a "suffix+=1"
goto RUN_loop
)
endlocal & set "RJ_SUFFIX=%suffix%"
ren "%~1" "%~3 (%RJ_SUFFIX%).jpg" 2>nul && (
echo  [DUP]    "%~nx1"  --^>  "%~3" ^(%RJ_SUFFIX%^).jpg  --  duplicate avoided
set /a "duplicates+=1"
) || (
echo  [FAIL]   "%~nx1"  --  Access denied or file locked
set /a "failed+=1"
)
goto :eof
