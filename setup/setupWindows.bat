@echo off
color 0d
cd ..
@echo on
echo Installing pre-req stuff
echo This might take a few moments depending on your internet speed.
haxelib --global git haxelib https://github.com/FunkinCrew/haxelib.git
haxelib --global git hmm  https://github.com/FunkinCrew/hmm.git
echo Now running Windows Setup Script...
call "./setup/windows.bat"
