@ECHO OFF
RMDIR /S /Q "temp_build"
MKDIR "temp_build"
graphicbank\compress_new.exe spr.chr temp_build\spr.toku
REM asm6f_64.exe bankA.asm temp_build\bankA.bin
REM asm6f_64.exe bankB.asm temp_build\bankB.bin
asm6f_64.exe main.asm temp_build\output.bin
REM python split_16kib.py temp_build\output.bin temp_build\
REM asm6f_64.exe vector.asm temp_build\vector.bin

asm6f_64.exe -m HK97_NES.asm HK97_NES.nes
REM DEL /Q spr.toku >NUL 2>NUL
PAUSE
EXIT /B