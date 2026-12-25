@echo off
rem ===========================================================================
rem  SpiroVO2max - die vier Teile zu einer ladbaren Datei zusammenfuehren
rem ---------------------------------------------------------------------------
rem  Aufruf im PROJEKTORDNER SpiroCO2_V4, nachdem gebaut wurde:
rem
rem      .\merge.bat
rem
rem  Ergebnis: SpiroVO2max_V5.1.bin im Projektordner. Diese eine Datei kommt ins
rem  Repository neben flash.html und wird dort vom manifest genannt.
rem
rem  Seit V4.8 liegt die Seriennummer im EEPROM und nicht mehr im Code. Es gibt
rem  deshalb nur noch EINE Binaerdatei fuer alle Geraete - die Einstellung SN
rem  entfaellt hier. Nach dem ersten Laden wird die Nummer einmal am Geraet
rem  gesetzt: Settings > Serial Number. Danach ist sie gesperrt und ueberlebt
rem  jedes weitere Update.
rem
rem  Bei einer neuen Version nur VER unten aendern.
rem
rem  esptool wird gebraucht. Einmalig installieren mit:  pip install esptool
rem ===========================================================================

setlocal

set VER=V5.1
set PIOENV=ttgo-lora32-v1

rem --- Flash-Parameter -------------------------------------------------------
rem  Diese drei muessen zu dem passen, was PlatformIO beim normalen Upload in
rem  die Konsole schreibt. Dort steht die vollstaendige esptool-Zeile mit
rem  --flash_mode, --flash_freq und --flash_size. Einmal nachsehen und hier
rem  eintragen, falls sie abweichen.
set FMODE=dio
set FFREQ=40m
set FSIZE=4MB

rem ---------------------------------------------------------------------------
set BUILD=.pio\build\%PIOENV%
set BOOTAPP=%USERPROFILE%\.platformio\packages\framework-arduinoespressif32\tools\partitions\boot_app0.bin
set OUT=SpiroVO2max_%VER%.bin

if not exist "%BUILD%\firmware.bin" (
  echo FEHLER: %BUILD%\firmware.bin fehlt. Erst bauen, dann mergen.
  exit /b 1
)
if not exist "%BOOTAPP%" (
  echo FEHLER: boot_app0.bin nicht gefunden unter
  echo         %BOOTAPP%
  echo Pfad pruefen - der Paketordner kann je nach Plattformversion abweichen.
  exit /b 1
)

where esptool >nul 2>nul
if errorlevel 1 (
  echo FEHLER: esptool nicht gefunden. Einmalig installieren:  pip install esptool
  exit /b 1
)

echo Fuehre zusammen nach %OUT% ...
esptool --chip esp32 merge_bin -o "%OUT%" ^
  --flash_mode %FMODE% --flash_freq %FFREQ% --flash_size %FSIZE% ^
  0x1000  "%BUILD%\bootloader.bin" ^
  0x8000  "%BUILD%\partitions.bin" ^
  0xe000  "%BOOTAPP%" ^
  0x10000 "%BUILD%\firmware.bin"

if errorlevel 1 (
  echo.
  echo Fehlgeschlagen. Bei esptool ab Version 5 heisst der Befehl mit
  echo Bindestrich: merge-bin statt merge_bin. Dann diese Zeile oben aendern.
  exit /b 1
)

echo.
echo Fertig: %OUT%
echo Diese Datei ins Repository legen, neben flash.html und manifest.json.
echo Direkt laden ginge auch:  esptool --chip esp32 --port COM5 write_flash 0x0 %OUT%
endlocal
