@echo off
color 0d
cd ..
@echo on
echo Setting dependencies...
echo This might take a few moments depending on your internet speed and if the library version isn't installed.
haxelib set FlxPartialSound git
haxelib set astc-compressor git
haxelib set extension-agesignals git
haxelib set extension-androidtools 2.2.2
haxelib set dox 1.6.0
haxelib set extension-haptics git
haxelib set extension-iapcore git
haxelib set extension-iarcore git
haxelib set extension-webviewcore git
haxelib set flixel git
haxelib set flixel-addons git
haxelib set flixel-animate git
haxelib set format 3.8.0
haxelib set svg 1.1.3
haxelib set funkin.vis git
haxelib set tink_core 1.26.0
haxelib set hamcrest 3.0.0
haxelib set haxe-concurrent git
haxelib set haxeui-core git
haxelib set haxeui-flixel git
haxelib set hxcpp git
haxelib set hxcpp-debug-server git hxcpp-debug-server
haxelib set hxdiscord_rpc 1.3.0
haxelib set hxjsonast git
haxelib set hxgamemode 1.0.1
haxelib set hxp 1.3.0
haxelib set hxvlc 2.3.5
haxelib set json2object git
haxelib set jsonpatch 1.1.0
haxelib set jsonpath git
haxelib set lime git
haxelib set openfl git
haxelib set polymod git
haxelib set thx.core git
haxelib set thx.semver git
haxelib set tjson 1.4.0
haxelib set hxnoise git
haxelib set linc_luajit git
haxelib set hscript-iris git
haxelib set hscript 2.7.0
haxelib set hxpy git
haxelib set moonchart-prism git
haxelib set helder.set 0.3.1
haxelib set yaml 2.0.1
haxelib set hxWebSockets 1.4.0
haxelib set actuate 1.9.0
haxelib set tentools git
haxelib set systools git
haxelib set deflatex 1.0.0
haxelib set faxe git
haxelib set flxsoundfilters git
REM Add more haxelib set commands here if you add more versioned libraries above
echo All required library versions have been set.
