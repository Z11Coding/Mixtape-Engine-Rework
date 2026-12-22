@echo off
color 0d
cd ..
@echo on
echo Installing dependencies...
echo This might take a few moments depending on your internet speed.
haxelib git FlxPartialSound https://github.com/FunkinCrew/FlxPartialSound e664e49e4dc86e44825040fdcdcc8e9c8972cccf
haxelib git astc-compressor https://github.com/KarimAkra/astc-compressor 6c0fa6f46d3547ca58859b6ede87e659018a7ff5
haxelib git extension-agesignals https://github.com/FunkinCrew/extension-agesignals 02ae38ae64e72abc2654c6be70eec4988cb8c1ed
haxelib install extension-androidtools 2.2.2
haxelib install dox 1.6.0
haxelib git extension-haptics https://github.com/LimeExtensions/extension-haptics 8978b34b437f943a0d164bd6b3d8b69bd0025081
haxelib git extension-iapcore https://github.com/LimeExtensions/extension-iapcore fd22c391be8bb59ded6c0b3f5fcc5f6358dd8897
haxelib git extension-iarcore https://github.com/LimeExtensions/extension-iarcore a78e49fe69feecef9abcdbcfd08ccc510ed00c6c
haxelib git extension-webviewcore https://github.com/LimeExtensions/extension-webviewcore 82f84ca88261dbdeca9a5276c594dac5209886ca
haxelib git flixel https://github.com/FunkinCrew/flixel 85273538e0c9e9273d7830c232d62e78be8d7439
haxelib git flixel-addons https://github.com/FunkinCrew/flixel-addons 922bcc04bb8eac7dd69fc208877d94c8dc239dd2
haxelib git flixel-animate https://github.com/FunkinCrew/flixel-animate f3f211c82187c17d19492cc4ad1c287cbd05840e
haxelib install format 3.8.0
haxelib install svg 1.1.3
haxelib git funkin.vis https://github.com/FunkinCrew/funkVis b6717304eb154f7b1201ca56b789c01b6a43439f
haxelib install tink_core 1.26.0
haxelib install hamcrest 3.0.0
haxelib git haxe-concurrent https://github.com/FunkinCrew/haxe-concurrent 3624fbd33e315b0684696bf310798a56d524a8f5
haxelib git haxeui-core https://github.com/FunkinCrew/haxeui-core 9488d7705f1123a2fde83b5009c7b24384839d5c
haxelib git haxeui-flixel https://github.com/FunkinCrew/haxeui-flixel 00623c8b893f56bff6a70feff9ef9a435705678c
haxelib git hxcpp https://github.com/FunkinCrew/hxcpp 16b6ad69cde1eb9d16eac29a319bc0ccb4dce925
haxelib git hxcpp-debug-server https://github.com/FunkinCrew/hxcpp-debugger 7459934666a473a4cc4d066ba4a93ef92f1ce94c hxcpp-debug-server
haxelib install hxdiscord_rpc 1.3.0
haxelib git hxjsonast https://github.com/nadako/hxjsonast 20e72cc68c823496359775ac1f06500e67f189d5
haxelib install hxgamemode 1.0.1
haxelib install hxp 1.3.0
haxelib install hxvlc 2.3.5
haxelib git json2object https://github.com/FunkinCrew/json2object 316eaefbbe6ea4aad9726611662a75605c2f6b20
haxelib install jsonpatch 1.1.0
haxelib git jsonpath https://github.com/EliteMasterEric/jsonpath 23f5821ed0a5241c10afe2fa12bfb6ae4fb8f17f
haxelib git lime https://github.com/FunkinCrew/lime c5f07ea9b548ccac51d73ade3f4e4c02def4f830
haxelib git openfl https://github.com/FunkinCrew/openfl a9c473b10bc18af9d0101d9837aa96b8bfacc047
haxelib git polymod https://github.com/FunkinCrew/polymod 0d9b5d69b0988437273f421ee9e59849ce53a260
haxelib git thx.core https://github.com/fponticelli/thx.core 2bf2b992e06159510f595554e6b952e47922f128
haxelib git thx.semver https://github.com/FunkinCrew/thx.semver d7ed6011c506130702ef4953a9ec8ecc86b32210
haxelib install tjson 1.4.0
haxelib git hxnoise https://github.com/whuop/hxNoise 80eee9f6ff8c6aa3e1fa51b12827d34916730abb
haxelib git linc_luajit https://github.com/Psych-Slice/linc_luajit-mobile bc8cb0bd3fa76d07dbd05a9c613fa7a2141bf548
haxelib git hscript-iris https://github.com/Psych-Plus-Haxelib/hscript-iris 072a78e6caf0501f58385121c60ad5a2079c8244
haxelib install hscript 2.7.0
haxelib git hxpy https://github.com/Mark-bitde/hxpy d025a9a97d2ba97cf25162fa990594066495734d
haxelib git moonchart-prism https://github.com/bananaTiko/moonchart-prism f4f5e824b9685c811a83ba440290a1fbe66f68a3
haxelib install helder.set 0.3.1
haxelib install yaml 2.0.1
haxelib git hxWebSockets https://github.com/ianharrigan/hxWebSockets 264e1a630b15c8f28f3407dbded16c8dc20db796
haxelib install actuate 1.9.0
haxelib git tentools https://github.com/TentaRJ/tentools 6a8077182dfb949ed64e11075cda641687231379
haxelib git systools https://github.com/haya3218/retools 2055163b700afeaf8f566c32442148cdbc429e44
haxelib run lime rebuild systools windows
haxelib install deflatex 1.0.0
haxelib git faxe https://github.com/EnigmaEngine/faxe 859487a05041e55d2b29810e12f21dfb051cfd2a
haxelib git flxsoundfilters https://github.com/TheZoroForce240/FlxSoundFilters a89bb537684111a6ff85737981f4b2d8ef4b4f68
haxelib git linc_dialogs https://github.com/ceramic-engine/linc_dialogs.git b41039d882b3aa9d077fcc98b9db1201c6b3157e
haxelib install openflCamera 1.0.7
haxelib install openflMicrophone 1.0.1
echo Finished!
pause
