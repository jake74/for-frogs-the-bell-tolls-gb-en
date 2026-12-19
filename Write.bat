::Roms
set baseImage=roms\Kaeru no Tame ni Kane wa Naru (Japan).gb
set newImage=roms\Kaeru no Tame ni Kane wa Naru (NEW).gb

::Folders
set projectFolder=%cd%
set spiroFolder=%projectFolder%\tools\spiro
set toolsFolder=%projectFolder%\tools

cd "%projectFolder%"

copy "%baseImage%" "%newImage%"

::Expand rom
"%toolsFolder%\armips.exe" "%projectFolder%\asm\expand.asm"

::Write script
"%SpiroFolder%\Spiro.exe" /ProjectDirectory "%projectFolder%" /Write /Verbose

::Apply Patches
"%toolsFolder%\armips.exe" "%projectFolder%\asm\main.asm"

"%toolsFolder%\rgbfix.exe" -p 62 -v "%newImage%"

"%newImage%"

@pause
