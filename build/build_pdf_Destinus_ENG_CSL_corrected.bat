@echo off
setlocal EnableExtensions

REM Expected structure:
REM project\Destinus_SolidMotorTestFacility_EN.md
REM project\refs_Destinus.bib
REM project\build\acta-astronautica.csl
REM project\img_Destinus\...
REM project\build\build_pdf_Destinus_ENG.bat
REM Optional: project\build\header.tex

set "SCRIPT_DIR=%~dp0"
set "ROOT=%SCRIPT_DIR%.."

REM Also support placing this BAT beside the Markdown file.
if not exist "%ROOT%\Destinus_SolidMotorTestFacility_EN.md" (
  set "ROOT=%SCRIPT_DIR%"
)

set "IN=%ROOT%\Destinus_SolidMotorTestFacility_EN.md"
set "OUT=%ROOT%\Destinus_SolidMotorTestFacility_EN.pdf"
set "HEADER=%SCRIPT_DIR%header.tex"
set "LOG=%SCRIPT_DIR%build_Destinus_ENG.log"

if not exist "%IN%" (
  echo [ERROR] Markdown not found: "%IN%"
  goto END
)

if not exist "%ROOT%\refs_Destinus.bib" (
  echo [ERROR] Bibliography not found: "%ROOT%\refs_Destinus.bib"
  goto END
)

if not exist "%SCRIPT_DIR%acta-astronautica.csl" (
  echo [ERROR] CSL file not found: "%SCRIPT_DIR%acta-astronautica.csl"
  goto END
)

where pandoc >nul 2>&1
if errorlevel 1 (
  echo [ERROR] pandoc was not found on PATH.
  goto END
)

where lualatex >nul 2>&1
if errorlevel 1 (
  echo [ERROR] lualatex was not found on PATH.
  goto END
)

where pandoc-crossref >nul 2>&1
if errorlevel 1 (
  echo [ERROR] pandoc-crossref was not found on PATH.
  goto END
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "TODAY=%%i"

REM Run from the project root so images and bibliography paths resolve.
pushd "%ROOT%"

echo === Working directory ===
cd
echo === Input  === "%IN%"
echo === Output === "%OUT%"
echo === Log    === "%LOG%"
echo.

REM Include header.tex only if it exists.
if exist "%HEADER%" (
  pandoc "%IN%" -o "%OUT%" ^
    --resource-path=".;img_Destinus" ^
    --pdf-engine=lualatex ^
    --include-in-header="%HEADER%" ^
    --filter pandoc-crossref ^
    --toc ^
    --toc-depth=3 ^
    -N ^
    -M "date=Updated date: %TODAY%" ^
    --csl="%SCRIPT_DIR%acta-astronautica.csl" ^
    --citeproc ^
    --verbose > "%LOG%" 2>&1
) else (
  pandoc "%IN%" -o "%OUT%" ^
    --resource-path=".;img_Destinus" ^
    --pdf-engine=lualatex ^
    --filter pandoc-crossref ^
    --toc ^
    --toc-depth=3 ^
    -N ^
    -M "date=Updated date: %TODAY%" ^
    --csl="%SCRIPT_DIR%acta-astronautica.csl" ^
    --citeproc ^
    --verbose > "%LOG%" 2>&1
)

set "EC=%ERRORLEVEL%"
popd

echo === pandoc exit code: %EC% ===
if not "%EC%"=="0" (
  echo [ERROR] Build failed. See "%LOG%"
  goto END
)

if exist "%OUT%" (
  echo [OK] Generated: "%OUT%"
) else (
  echo [ERROR] Output PDF was not found. See "%LOG%"
)

:END
echo.
echo Press any key to close.
pause >nul
endlocal
