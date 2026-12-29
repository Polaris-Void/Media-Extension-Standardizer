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
set "count=0"
set "duplicates=0"
set "failed=0"
echo.
echo  [START]  Image Extension Standardizer
echo  [DIR]    "%~dp0"  (including all subfolders)
echo  ============================================================
echo.
set "found=0"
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
) do set /a "found+=1"
echo  [FOUND]  %found% file(s) will be renamed to .jpg (extension only,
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
set "SRC=%%f"
set "SRC_DIR=%%~dpf"
set "SRC_BASE=%%~nf"
set "SRC_NAME=%%~nxf"
call :RenameToJpg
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

:RenameToJpg
:: SRC = full path, SRC_DIR = directory (trailing backslash included),
:: SRC_BASE = base name without extension, SRC_NAME = name with extension.
:: Passed through the environment, not as call arguments, so a file name
:: containing %VAR% is never re-expanded by the call. Renames the file to
:: "<base>.jpg", or "<base> (N).jpg" when that name already exists.
:: Delayed expansion stays OFF so file names keep their literal "!"
:: characters, including in the suffix branch: the counter is a plain
:: %suffix% re-read on each goto loop pass. The ren result is tested
:: with errorlevel (not an && / || chain), so a later echo can never
:: turn a success into a second, failing count.
if not exist "%SRC_DIR%%SRC_BASE%.jpg" (
ren "%SRC%" "%SRC_BASE%.jpg" 2>nul
if errorlevel 1 (
echo  [FAIL]   "%SRC_NAME%"  --  could not rename (locked, permission, path too long or name conflict)
set /a "failed+=1"
) else (
echo  [OK]     "%SRC_NAME%"  --^>  "%SRC_BASE%.jpg"
set /a "count+=1"
)
goto :eof
)
set "suffix=1"
:RUN_loop
if exist "%SRC_DIR%%SRC_BASE% (%suffix%).jpg" (
set /a "suffix+=1"
goto RUN_loop
)
ren "%SRC%" "%SRC_BASE% (%suffix%).jpg" 2>nul
if errorlevel 1 (
echo  [FAIL]   "%SRC_NAME%"  --  could not rename (locked, permission, path too long or name conflict)
set /a "failed+=1"
) else (
echo  [DUP]    "%SRC_NAME%"  --^>  "%SRC_BASE%" ^(%suffix%^).jpg  --  duplicate avoided
set /a "duplicates+=1"
)
goto :eof
