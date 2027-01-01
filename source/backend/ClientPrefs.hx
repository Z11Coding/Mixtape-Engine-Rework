package backend;

import flixel.input.gamepad.FlxGamepadInputID;
import flixel.input.keyboard.FlxKey;
import flixel.util.FlxSave;
import openfl.display.StageQuality;
import states.PlaylistState.PlaylistMetadata;
import states.TitleState;

// Add a variable here and it will get automatically saved
@:structInit class SaveVariables {
	public var downScroll:Bool = false;
	public var middleScroll:Bool = false;
	public var opponentStrums:Bool = true;
	public var showFPS:Bool = true;
	public var flashing:Bool = true;
	public var autoPause:Bool = true;
	public var antialiasing:Bool = true;
	public var noteSkin:String = 'Default';
	public var splashSkin:String = 'Default';
	public var noteColorStyle:String = 'Normal';
	public var strumLitStyle:String = 'Full Anim';
	public var splashAlpha:Float = 0.6;
	public var maxSplashLimit:Int = 16;
	public var noteSplashes:Bool = false;
	public var oppNoteSplashes:Bool = false;
	public var showNotes:Bool = true;
	public var ezSpam:Bool = true;
	public var dynamicSpawnTime:Bool = false;
	public var noteSpawnTime:Float = 1;
	public var maxNotes:Int = 0;
	public var lowQuality:Bool = false;
	public var trashMode:Bool = false;
	public var ultratrashMode:Bool = false;
	public var ogultratrashMode:Bool = false;
	public var enableColorShader:Bool = true;
	public var shaders:Bool = true;
	public var cacheOnGPU:Bool = false; // GPU Caching made by Raltyro // its buggy lol
	public var framerate:Int = 60;
	public var oppNoteAlpha:Float = 1;
	public var strumlineBackgroundOpacity:Int = 0;
	public var unlockFramerate:Bool = false;
	public var processPriority:String = 'Normal'; // Process priority: Idle, Below Normal, Normal, Above Normal, High, Realtime
	public var processPriorityForceLock:Bool = false; // Force-lock process priority to prevent external changes
	public var processPriorityMonitoring:Bool = false; // Enable continuous priority monitoring
	#if EFFICIENCY_MODE_ALLOWED
	public var efficiencyMode:Bool = false; // Enable Windows Efficiency Mode for power saving
	#end
	public var camZooms:Bool = true;
	public var hideHud:Bool = false;
	public var showRenderedText:Bool = false;
	public var freeplayOptionsOpen:Bool = false; // Remember if options menu was open in freeplay
	public var rainbowTime:Float = 5.0;
	public var opponentLightStrum:Bool = true;
	public var botLightStrum:Bool = true;
	public var playerLightStrum:Bool = true;
	public var oldSusStyle:Bool = false;

	// Dynamic Freeplay Loading Settings
	public var dynamicFreeplayLoading:String = 'Adaptive (Hybrid)'; // Sync Load / Adaptive (Hybrid) / Aggressive (On-Demand)
	public var showLoadingBar:Bool = true; // Display progress bar during loading
	public var allowScrollDuringLoad:Bool = true; // Allow user to scroll before all items loaded

	// Archipelago settings
	public var apNoteItemTextures:Bool = false; // Display item textures on AP check notes
	public var deathlink:Bool = false;
	public var traplink:Bool = false;
	public var confusionLocksDifficulty:Bool = true;
	// End of Archipelago settings

	public var noteOffset:Int = 0;
	public var arrowRGB:Array<Array<FlxColor>> = [
		[0xFFC24B99, 0xFFFFFFFF, 0xFF3C1F56],
		[0xFF00FFFF, 0xFFFFFFFF, 0xFF1542B7],
		[0xFF12FA05, 0xFFFFFFFF, 0xFF0A4447],
		[0xFFF9393F, 0xFFFFFFFF, 0xFF651038]];
	public var arrowRGBPixel:Array<Array<FlxColor>> = [
		[0xFFE276FF, 0xFFFFF9FF, 0xFF60008D],
		[0xFF3DCAFF, 0xFFF4FFFF, 0xFF003060],
		[0xFF71E300, 0xFFF6FFE6, 0xFF003100],
		[0xFFFF884E, 0xFFFFFAF5, 0xFF6C0000]];
	public var arrowRGBExtra:Array<Array<FlxColor>> = [
		[0xFFC24B99, 0xFFFFFFFF, 0xFF3C1F56],
		[0xFF00FFFF, 0xFFFFFFFF, 0xFF1542B7],
		[0xFF12FA05, 0xFFFFFFFF, 0xFF0A4447],
		[0xFFF9393F, 0xFFFFFFFF, 0xFF651038],
		[0xFFb6b6b6, 0xFFFFFFFF, 0xFF444444],
		[0xFFffd94a, 0xFFfffff9, 0xFF663500],
		[0xFFB055BC, 0xFFf4f4ff, 0xFF4D0060],
		[0xFFdf3e23, 0xFFffe6e9, 0xFF440000],
		[0xFF2F69E5, 0xFFf5f5ff, 0xFF000F5D],
		[0xFFC24B99, 0xFFFFFFFF, 0xFF3C1F56],
		[0xFF00FFFF, 0xFFFFFFFF, 0xFF1542B7],
		[0xFF12FA05, 0xFFFFFFFF, 0xFF0A4447],
		[0xFFF9393F, 0xFFFFFFFF, 0xFF651038],
		[0xFFb6b6b6, 0xFFFFFFFF, 0xFF444444],
		[0xFFffd94a, 0xFFfffff9, 0xFF663500],
		[0xFFB055BC, 0xFFf4f4ff, 0xFF4D0060],
		[0xFFdf3e23, 0xFFffe6e9, 0xFF440000],
		[0xFF2F69E5, 0xFFf5f5ff, 0xFF000F5D]];
	public var arrowRGBPixelExtra:Array<Array<FlxColor>> = [
		[0xFFE276FF, 0xFFFFF9FF, 0xFF60008D],
		[0xFF3DCAFF, 0xFFF4FFFF, 0xFF003060],
		[0xFF71E300, 0xFFF6FFE6, 0xFF003100],
		[0xFFFF884E, 0xFFFFFAF5, 0xFF6C0000],
		[0xFFb6b6b6, 0xFFFFFFFF, 0xFF444444],
		[0xFFffd94a, 0xFFfffff9, 0xFF663500],
		[0xFFB055BC, 0xFFf4f4ff, 0xFF4D0060],
		[0xFFdf3e23, 0xFFffe6e9, 0xFF440000],
		[0xFF2F69E5, 0xFFf5f5ff, 0xFF000F5D],
		[0xFFE276FF, 0xFFFFF9FF, 0xFF60008D],
		[0xFF3DCAFF, 0xFFF4FFFF, 0xFF003060],
		[0xFF71E300, 0xFFF6FFE6, 0xFF003100],
		[0xFFFF884E, 0xFFFFFAF5, 0xFF6C0000],
		[0xFFb6b6b6, 0xFFFFFFFF, 0xFF444444],
		[0xFFffd94a, 0xFFfffff9, 0xFF663500],
		[0xFFB055BC, 0xFFf4f4ff, 0xFF4D0060],
		[0xFFdf3e23, 0xFFffe6e9, 0xFF440000],
		[0xFF2F69E5, 0xFFf5f5ff, 0xFF000F5D]];

	//Quants
	public var quantRGB:Array<Array<FlxColor>> = [
		[0xFFF9393F, 0xFFFFFFFF, 0xFF651038], //4th
		[0xFF3A48F5, 0xFFFFFFFF, 0xFF0C3D60], //8th
		[0xFFB200FF, 0xFFFFFFFF, 0xFF57007F], //12th
		[0xFFFFD800, 0xFFFFFFFF, 0xFF4D4100], //16th
		[0xFFFF00DC, 0xFFFFFFFF, 0xFF740066], //24th
		[0xFFFF6A00, 0xFFFFFFFF, 0xFF652800], //32nd
		[0xFF00FFFF, 0xFFFFFFFF, 0xFF004B5E], //48th
		[0xFF12FA05, 0xFFFFFFFF, 0xFF0A4447], //64th
		[0xFFFF7F7F, 0xFFFFFFFF, 0xFF592C2C], //96th
		[0xFFD67FFF, 0xFFFFFFFF, 0xFF5F3870], //128th
		[0xFF00FF90, 0xFFFFFFFF, 0xFF003921], //192nd
		[0xFF7F3300, 0xFFFFFFFF, 0xFF401800], //256th
		[0xFF007F0E, 0xFFFFFFFF, 0xFF003404], //384th
		[0xFF230093, 0xFFFFFFFF, 0xFF0F0043], //512th
		[0xFFE7E7E7, 0xFFFFFFFF, 0xFF2A2A2A], //768th
		[0xFF00AB64, 0xFFFFFFFF, 0xFF00321E], //1024th
		[0xFF000000, 0xFFFFFFFF, 0xFF000000], //1536th
		[0xFFA69C52, 0xFFFFFFFF, 0xFF2F2D17], //2048th
		[0xFFFFF9AB, 0xFFFFFFFF, 0xFF45442F], //3072nd
		[0xFFFF6A00, 0xFFFFFFFF, 0xFF652800]]; //6144th

	public var ghostTapping:Bool = true;
	public var timeBarType:String = 'Time Left';
	public var scoreZoom:Bool = true;
	public var noReset:Bool = false;
	public var healthBarAlpha:Float = 1;
	public var hitsoundVolume:Float = 0;
	public var pauseMusic:String = 'Tea Time';
	public var editorMusic:String = 'None';
	public var checkForUpdates:Bool = true;
	public var comboStacking:Bool = true;
	public var changeNotes:Bool = false;
	public var showComboRating:Bool = true;
	public var showComboNum:Bool = true;
	public var showCombo:Bool = false;

	// Setup Guide Settings
	public var setupCompleted:Bool = false;
	public var setupSkipped:Bool = false;
	public var setupArchipelagoMode:Bool = false;
	public var apNoticeStyle:String = 'Notification';
	public var loadingState:String = 'Song Only';
	public var loadingScreenTheme:String = 'Mixtape';
	public var chartPreload:String = 'Off';
	public var apCompressed:Bool = false;
	public var gameplaySettings:Map<String, Dynamic> = [
		'scrollspeed' => 1.0,
		'scrolltype' => 'multiplicative',
		// anyone reading this, amod is multiplicative speed mod, cmod is constant speed mod, and xmod is bpm based speed mod.
		// an amod example would be chartSpeed * multiplier
		// cmod would just be constantSpeed = chartSpeed
		// and xmod basically works by basing the speed on the bpm.
		// iirc (beatsPerSecond * (conductorToNoteDifference / 1000)) * noteSize (110 or something like that depending on it, prolly just use note.height)
		// bps is calculated by bpm / 60
		// oh yeah and you'd have to actually convert the difference to seconds which I already do, because this is based on beats and stuff. but it should work
		// just fine. but I wont implement it because I don't know how you handle sustains and other stuff like that.
		// oh yeah when you calculate the bps divide it by the songSpeed or rate because it wont scroll correctly when speeds exist.
		// -kade
		'songspeed' => 1.0,
		'randomspeedchange' => false,
		'healthgain' => 1.0,
		'healthloss' => 1.0,
		'chartModifier' => 'Normal',
		'convertMania' => 3,
		'instakill' => false,
		'practice' => false,
		'botplay' => false,
		'showcase' => false,
		'gfMode' => false,
		'opponentplay' => false,
		'mixMode' => false,
		'oppDifficulty' => 5,
		'loopMode' => false,
		'loopModeC' => false,
		'loopPlayMult' => 1.05,
		'bothMode' => false,
		'maniaMode' => false,
		'legacyMode' => false,
		'legacyType' => '0.6.3'
	];

	// public var inputSystem:String = 'Native';

	public var comboOffset:Array<Int> = [0, 0, 0, 0, 0, 0];
	public var ratingOffset:Int = 0;
	public var marvWindow:Int = 22;
	public var sickWindow:Int = 45;
	public var goodWindow:Int = 90;
	public var badWindow:Int = 135;
	public var safeFrames:Float = 10;
	public var guitarHeroSustains:Bool = true;
	public var discordRPC:Bool = true;
	public var loadingScreen:Bool = true;
	public var language:String = 'en-US';

	#if MULTICORE_LOADING
	public var multicoreLoading:Bool = false;
	#end
	public var useMarvs:Bool = true;
	public var drain:Bool = true;
	public var modcharts:Bool = true;
	public var gimmicksAllowed:Bool = true;
	public var showCrash:Bool = true;
	public var ignoreTweenErrors:Bool = false;
	public var notePopup:Bool = false;
	public var audioBreak:Bool = false;
	public var holdSubdivs:Float = 2;
	public var drawDistanceModifier:Float = 1;
	public var optimizeHolds:Bool = true;
	public var camera3dEnabled:Bool = true;
	public var zScale:Float = 1.0;
	public var renderArrowPaths:Bool = false;
	public var styledArrowPaths:Bool = false;
	public var arrowPathFrameSkip:Int = 2;
	public var arrowPathBoundary:Int = 300;
	public var holdCacheEnabled:Bool = true;
	public var holdAlphaDivisions:Int = 20;
	public var seamlessHoldExtension:Float = 2.0;
	public var holdEndScale:Float = 1.0;
	public var preventScaledHoldEnd:Bool = false;
	public var columnSpecificModifiers:Bool = true;
	public var holdsBehindStrum:Bool = false;
	public var doubleGhosts:Bool = true;
	public var mixupMode:Bool = false;
	public var aiDifficulty:String = 'Average FNF Player';
	public var inputSystem:String = 'Native';
	public var volUp:String = 'Volup';
	public var volDown:String = 'Voldown';
	public var volMax:String = 'VolMAX';
	public var menuSong:String = 'TitleMania';
	public var username:Bool = false;
	public var stageGimmick:Bool = false;
	public var healthMode:String = 'Mixtape';
	public var iconBounce:String = 'Mixtape';
	public var pauseBPM:Int = 102;
	public var aprilFools:Bool = true;
	public var freeplayMenu:String = 'Mixtape';
	public var vsliceCharacterFiltering:Bool = false;
	public var freeplaySongPreviews:Bool = true;
	public var showMods:Bool = false;
	public var checkAPWorld:Bool = true;
	public var showcaseWarnings:Bool = true; // Show warnings when showcase mode is active
	public var skipMode:String = 'First Note';
	public var skipWhen:String = 'Freeplay';
	public var audioDisplayQuality:Int = 1;
	public var audioDisplayUpdate:Int = 50;
	public var allowVis:Bool = true;
	public var healthVis:Bool = true;
	public var visOpacity:Float = 0.7;
	public var chartEditorStyle:String = 'New';
	public var chartBackupSelection:String = 'Recent'; // 'Recent' or 'Choose'
	public var silentVol:Bool = false;
	public var editorMusVol:Float = 0.7;
	public var performanceCounter:String = 'fps-mem-peak';
	public var performanceBackground:Float = 0.3;
	public var inGameRatings:Bool = false;
	public var startHidden:Bool = false;
	public var showKeybindsOnStart:Bool = false;
	public var allowEvents:Bool = true;
	public var menuTheme:String = 'Light';
	public var showRenderText:Bool = false;
	public var garbageCollection:Bool = true;
	public var experimentalGC:Bool = false;
	public var dontAllowScriptOverride:Bool = true;
	public var scoreTextMode:String = 'VSlice';

	// P-Slice things
	public var favSongIds:Array<String> = [];
	public var lastFreeplayMod:String = '||bf';
	public var djCharacter:String = 'bf';
	public var wideScreen:Bool = false;
	public var ranking:String = 'Mixtape';
	public var naughtyness:Bool = false;

	// Experimental Settings
	public var useExperimentalNotePool:Bool = false;
	public var preloadSong:Bool = false;
	public var finalizeAtBirth:Bool = false;

	// UNO game settings
	public var unoCustomColors:Array<{color:Int, name:String}> = [];

	// Compiler Settings.
	public var showInitialMemoryUsage:Bool = true;
	public var SizeAccuracy:yutautil.CollectionUtils.Size = yutautil.CollectionUtils.Size.Auto;

	// Debug Settings
	public var developerMode:Bool = false;
	public var debugTypeAnalysis:Bool = true;
	public var showProgressInCMD:Bool = false;
	public var modchartDebugInfo:Bool = false;
	public var disableDebugTraces:Bool = false;
	public var disableHaxeTraces:Bool = false;
	public var traceMode:String = "CONSOLE"; // CONSOLE, GAME, or BOTH
	public var maxInGameTraces:Int = 100; // Maximum traces to keep in memory for in-game viewer
	public var ignoreThrows:Bool = false; // DANGEROUS: Ignores all throws in crash handler - only prevents crash escalation
	public var yscriptDebugMode:Bool = false; // Enable YScript execution tracing for debugging
	public var crashExpressionDeepSearch:Bool = false; // Improves crash-expression lookup by using position-aware source scanning (slower)
	public var sourceAccessDebug:Bool = false; // Allow debug access to source files to edit the game at runtime - EXTREMELY DANGEROUS, USE WITH CAUTION
	public var sourceAccessResourceMode:String = 'Any'; // Any, Compressed Only, Uncompressed Only

	// Plus Engine cool stuff
	public var accuracySystem:String = 'Wife3'; // 'Wife3', 'Psych', 'Mixtape, 'Simple', 'osu!mania', 'DJMAX', 'ITG'
	public var judgeDiff:String = 'J4'; // Judge Difficulty: J1 (easiest) to JUSTICE (hardest)
	public var fpsRework:Bool = false;
	public var badShitBreakCombo:Bool = false; // If true, Bad and Shit will break the combo
	public var judgementCounter:Bool = true;

	// Frame-based trace limiting system
	public var enableFrameTraceLimiting:Bool = false; // Enable frame-based trace limiting
	public var maxTracesPerFrame:Int = 5; // Maximum traces per frame before queuing
	public var useTraceThreading:Bool = false; // Use separate thread for trace processing

	public var playLists:Array<PlaylistMetadata> = [];

	//Warm-Up Stuff
	public var warmupCompleted:Bool = false;
	public var warmupMode:String = 'Ask';

	//SplashScreen
	public var memeSplash:Bool = false;
	public var skipSplash:Bool = false;

	//Score Text Settings
	public var showScore:Bool = true;
	public var showMisses:Bool = true;
	public var showRating:Bool = true;
	public var showRanking:Bool = true;
	public var showNPS:Bool = true;
	public var showHealth:Bool = true;
	public var showScoreText:Bool = true;

	public var gameQuality:String = 'MEDIUM';
	public var resolution:String = '1280x720';

	// H-Slice things
	public var ghostRange:Float = 0.01;
	public var skipGhostNotes:Bool = false;
	public var numberFormat:Bool = false;
	public var sortNotes:String = "After Note Finalized";
	public var processFirst:Bool = true;
	public var nanoPosition:Bool = false;
	public var fastSort:Bool = true;
	public var vsync:Bool = false;

	// H-Slice note-spawning and rendering options.
	public var showAfter:Bool = true;
	public var keepNotes:Bool = false;
	public var betterRecycle:Bool = true;
	public var hideOverlapped:Float = 0;
	public var skipSpawnNote:Bool = true;
	public var optimizeSpawnNote:Bool = true;
	public var spawnNoteEvent:Bool = true;
	public var skipNoteEvent:Bool = true;
	public var noteHitPreEvent:Bool = true;
	public var noteHitEvent:Bool = true;
	public var noteShaders:Bool = true;
}

class ClientPrefs {
	public static var data:SaveVariables = {};
	public static var defaultData:SaveVariables = {};

	//Every key has two binds, add your key bind down here and then add your control on options/ControlsSubState.hx and Controls.hx
	public static var keyBinds:Map<String, Array<FlxKey>> = [
		//Key Bind, Name for ControlsSubState
		'note_one1' 	=> [SPACE, NONE],

		'note_two1' 	=> [D, NONE],
		'note_two2' 	=> [K, NONE],

		'note_three1' 	=> [D, NONE],
		'note_three2' 	=> [SPACE, NONE],
		'note_three3' 	=> [K, NONE],

		'note_left' 	=> [A, LEFT],
		'note_down' 	=> [S, DOWN],
		'note_up' 		=> [W, UP],
		'note_right'	=> [D, RIGHT],

		'note_five1' 	=> [D, NONE],
		'note_five2' 	=> [F, NONE],
		'note_five3' 	=> [SPACE, NONE],
		'note_five4' 	=> [J, NONE],
		'note_five5' 	=> [K, NONE],

		'note_six1' 	=> [S, NONE],
		'note_six2' 	=> [D, NONE],
		'note_six3' 	=> [F, NONE],
		'note_six4' 	=> [J, NONE],
		'note_six5' 	=> [K, NONE],
		'note_six6' 	=> [L, NONE],

		'note_seven1' 	=> [S, NONE],
		'note_seven2' 	=> [D, NONE],
		'note_seven3' 	=> [F, NONE],
		'note_seven4' 	=> [SPACE, NONE],
		'note_seven5' 	=> [J, NONE],
		'note_seven6' 	=> [K, NONE],
		'note_seven7' 	=> [L, NONE],

		'note_eight1' 	=> [A, NONE],
		'note_eight2' 	=> [S, NONE],
		'note_eight3' 	=> [D, NONE],
		'note_eight4' 	=> [F, NONE],
		'note_eight5' 	=> [H, NONE],
		'note_eight6' 	=> [J, NONE],
		'note_eight7' 	=> [K, NONE],
		'note_eight8' 	=> [L, NONE],

		'note_nine1' 	=> [A, NONE],
		'note_nine2' 	=> [S, NONE],
		'note_nine3' 	=> [D, NONE],
		'note_nine4' 	=> [F, NONE],
		'note_nine5' 	=> [SPACE, NONE],
		'note_nine6' 	=> [H, NONE],
		'note_nine7' 	=> [J, NONE],
		'note_nine8' 	=> [K, NONE],
		'note_nine9' 	=> [L, NONE],

		'note_ten1' 	=> [A, NONE],
		'note_ten2' 	=> [S, NONE],
		'note_ten3' 	=> [D, NONE],
		'note_ten4' 	=> [F, NONE],
		'note_ten5' 	=> [G, NONE],
		'note_ten6' 	=> [SPACE, NONE],
		'note_ten7' 	=> [H, NONE],
		'note_ten8' 	=> [J, NONE],
		'note_ten9' 	=> [K, NONE],
		'note_ten10' 	=> [L, NONE],

		'note_elev1' 	=> [A, NONE],
		'note_elev2' 	=> [S, NONE],
		'note_elev3' 	=> [D, NONE],
		'note_elev4' 	=> [F, NONE],
		'note_elev5' 	=> [G, NONE],
		'note_elev6' 	=> [SPACE, NONE],
		'note_elev7' 	=> [H, NONE],
		'note_elev8' 	=> [J, NONE],
		'note_elev9' 	=> [K, NONE],
		'note_elev10' 	=> [L, NONE],
		'note_elev11' 	=> [PERIOD, NONE],

		'note_twel1' 	=> [Z, NONE],
		'note_twel2' 	=> [X, NONE],
		'note_twel3' 	=> [N, NONE],
		'note_twel4' 	=> [M, NONE],
		'note_twel5' 	=> [Q, NONE],
		'note_twel6' 	=> [W, NONE],
		'note_twel7' 	=> [O, NONE],
		'note_twel8' 	=> [P, NONE],
		'note_twel9' 	=> [D, NONE],
		'note_twel10' 	=> [F, NONE],
		'note_twel11' 	=> [J, NONE],
		'note_twel12' 	=> [K, NONE],

		'note_thir1' 	=> [A, NONE],
		'note_thir2'	=> [S, NONE],
		'note_thir3'	=> [D, NONE],
		'note_thir4'	=> [F, NONE],
		'note_thir5'	=> [C, NONE],
		'note_thir6'	=> [V, NONE],
		'note_thir7'	=> [SPACE, NONE],
		'note_thir8'	=> [N, NONE],
		'note_thir9'    => [M, NONE],
		'note_thir10'	=> [H, NONE],
		'note_thir11'	=> [J, NONE],
		'note_thir12'	=> [K, NONE],
		'note_thir13'	=> [L, NONE],

		'note_fort1' 	=> [A, NONE],
		'note_fort2' 	=> [S, NONE],
		'note_fort3' 	=> [D, NONE],
		'note_fort4' 	=> [F, NONE],
		'note_fort5' 	=> [SPACE, NONE],
		'note_fort6' 	=> [G, NONE],
		'note_fort7' 	=> [H, NONE],
		'note_fort8' 	=> [J, NONE],
		'note_fort9' 	=> [K, NONE],
		'note_fort10' 	=> [B, NONE],
		'note_fort11' 	=> [Z, NONE],
		'note_fort12' 	=> [X, NONE],
		'note_fort13' 	=> [C, NONE],
		'note_fort14' 	=> [V, NONE],

		'note_fift1'	=> [A, NONE],
		'note_fift2'	=> [S, NONE],
		'note_fift3'	=> [D, NONE],
		'note_fift4'	=> [F, NONE],
		'note_fift5'	=> [C, NONE],
		'note_fift6'	=> [V, NONE],
		'note_fift7'	=> [T, NONE],
		'note_fift8'  	=> [Y, NONE],
		'note_fift9' 	 => [U, NONE],
		'note_fift10'	=> [N, NONE],
		'note_fift11'	=> [M, NONE],
		'note_fift12'	=> [H, NONE],
		'note_fift13'	=> [J, NONE],
		'note_fift14'	=> [K, NONE],
		'note_fift15'	=> [L, NONE],

		'note_sixt1'	=> [A, NONE],
		'note_sixt2'	=> [S, NONE],
		'note_sixt3'	=> [D, NONE],
		'note_sixt4'	=> [F, NONE],
		'note_sixt5'	=> [Q, NONE],
		'note_sixt6'	=> [W, NONE],
		'note_sixt7'	=> [E, NONE],
		'note_sixt8'  	=> [R, NONE],
		'note_sixt9'  	=> [Y, NONE],
		'note_sixt10'	=> [U, NONE],
		'note_sixt11'	=> [I, NONE],
		'note_sixt12'	=> [O, NONE],
		'note_sixt13'	=> [H, NONE],
		'note_sixt14'	=> [J, NONE],
		'note_sixt15'	=> [K, NONE],
		'note_sixt16'	=> [L, NONE],

		'note_sevt1'	=> [A, NONE],
		'note_sevt2'	=> [S, NONE],
		'note_sevt3'	=> [D, NONE],
		'note_sevt4'	=> [F, NONE],
		'note_sevt5'	=> [Q, NONE],
		'note_sevt6'	=> [W, NONE],
		'note_sevt7'	=> [E, NONE],
		'note_sevt8'  	=> [R, NONE],
		'note_sevt9'	=> [SPACE, NONE],
		'note_sevt10' 	=> [Y, NONE],
		'note_sevt11'	=> [U, NONE],
		'note_sevt12'	=> [I, NONE],
		'note_sevt13'	=> [O, NONE],
		'note_sevt14'	=> [H, NONE],
		'note_sevt15'	=> [J, NONE],
		'note_sevt16'	=> [K, NONE],
		'note_sevt17'	=> [L, NONE],

		'note_ate1' 	=> [Q, NONE],
		'note_ate2' 	=> [W, NONE],
		'note_ate3' 	=> [E, NONE],
		'note_ate4' 	=> [R, NONE],
		'note_ate5' 	=> [A, NONE],
		'note_ate6' 	=> [S, NONE],
		'note_ate7' 	=> [D, NONE],
		'note_ate8' 	=> [F, NONE],
		'note_ate9' 	=> [V, NONE],
		'note_ate10' 	=> [B, NONE],
		'note_ate11' 	=> [H, NONE],
		'note_ate12' 	=> [J, NONE],
		'note_ate13' 	=> [K, NONE],
		'note_ate14' 	=> [L, NONE],
		'note_ate15' 	=> [U, NONE],
		'note_ate16' 	=> [I, NONE],
		'note_ate17' 	=> [O, NONE],
		'note_ate18' 	=> [P, NONE],

		'dodge'			=> [SPACE, NONE],

		'ui_left'		=> [A, LEFT],
		'ui_down'		=> [S, DOWN],
		'ui_up'			=> [W, UP],
		'ui_right'		=> [D, RIGHT],

		'accept'		=> [SPACE, ENTER],
		'back'			=> [BACKSPACE, ESCAPE],
		'pause'			=> [ENTER, ESCAPE],
		'reset'			=> [R, DELETE],

		'volume_mute'	=> [ZERO, NUMPADZERO],
		'volume_up'		=> [NUMPADPLUS, PLUS],
		'volume_down'	=> [NUMPADMINUS, MINUS],

		'debug_1'		=> [SEVEN],
		'debug_2'		=> [EIGHT],
		'debug_3'		=> [NINE],

		'fullscreen'	=> [F11],
		'screenshot'	=> [F2],
		'console'		=> [F6],
		'traceviewer'	=> [F3],

		'favorite'		=> [F],
		'bar_left'		=> [Q],
		'bar_right'		=> [E],

		'sidebar'		=> [GRAVEACCENT],
	];

	public static var gamepadBinds:Map<String, Array<FlxGamepadInputID>> = [
		'note_up'		=> [DPAD_UP, Y],
		'note_left'		=> [DPAD_LEFT, X],
		'note_down'		=> [DPAD_DOWN, A],
		'note_right'	=> [DPAD_RIGHT, B],

		'ui_up'			=> [DPAD_UP, LEFT_STICK_DIGITAL_UP],
		'ui_left'		=> [DPAD_LEFT, LEFT_STICK_DIGITAL_LEFT],
		'ui_down'		=> [DPAD_DOWN, LEFT_STICK_DIGITAL_DOWN],
		'ui_right'		=> [DPAD_RIGHT, LEFT_STICK_DIGITAL_RIGHT],

		'accept'		=> [A, START],
		'back'			=> [B],
		'pause'			=> [START],
		'reset'			=> [BACK],

		'debug_1'		=> [],
		'debug_2'		=> [],

		'sidebar'		=> [],
		'dodge'			=> [],
	];
	public static var defaultKeys:Map<String, Array<FlxKey>> = null;
	public static var defaultButtons:Map<String, Array<FlxGamepadInputID>> = null;

	public static inline function openChartEditor()
	{
		FlxG.switchState(Type.createInstance(ClientPrefs.ChartEditorClass(), []));
	}

	public static function ChartEditorClass():Class<Dynamic>
	{
		return switch (ClientPrefs.data.chartEditorStyle) {
			case "New":
				states.editors.ChartingState;
			case "Old":
				states.editors.ChartingStateOG;
			case "Mixtape":
				states.editors.MixtapeChartEditorState;
			default:
				FlxG.log.error("Invalid Chart Editor Style: " + ClientPrefs.data.chartEditorStyle);
				states.editors.ChartingState;
		};
	}

	public static function getBGImage(?yellow:Bool = false, ?blue:Bool = false):String
	{
		var result = switch (ClientPrefs.data.menuTheme) {
			case "Light":
				yellow ? 'menuBG' : blue ? 'menuBGBlue' : 'menuDesat';
			case "Dark":
				Paths.assetLocation('menuDark', null, null, null, true).modded ? 'menuDark'
				: Paths.assetLocation('menuBG', null, null, null, true).modded ? (yellow ? 'menuBG' : blue ? 'menuBGBlue' : 'menuDesat')
				: 'menuDark';
			default:
				FlxG.log.error("Invalid Menu Theme: " + ClientPrefs.data.menuTheme);
				yellow ? 'menuBG' : 'menuDesat';
		}
		trace('getBGImage will return: ' + result);
		return result;
	}

	public static function resetKeys(controller:Null<Bool> = null) //Null = both, False = Keyboard, True = Controller
	{
		if(controller != true)
			for (key in keyBinds.keys())
				if(defaultKeys.exists(key))
					keyBinds.set(key, defaultKeys.get(key).copy());

		if(controller != false)
			for (button in gamepadBinds.keys())
				if(defaultButtons.exists(button))
					gamepadBinds.set(button, defaultButtons.get(button).copy());
	}

	public static function clearInvalidKeys(key:String)
	{
		var keyBind:Array<FlxKey> = keyBinds.get(key);
		var gamepadBind:Array<FlxGamepadInputID> = gamepadBinds.get(key);
		while(keyBind != null && keyBind.contains(NONE)) keyBind.remove(NONE);
		while(gamepadBind != null && gamepadBind.contains(NONE)) gamepadBind.remove(NONE);
	}

	public static function loadDefaultKeys()
	{
		defaultKeys = keyBinds.copy();
		defaultButtons = gamepadBinds.copy();
	}

	public static function saveSettings() {
		for (key in Reflect.fields(data))
			Reflect.setField(FlxG.save.data, key, Reflect.field(data, key));

		#if ACHIEVEMENTS_ALLOWED Achievements.save(); #end
		FlxG.save.flush();

		//Placing this in a separate save so that it can be manually deleted without removing your Score and stuff
		var save:FlxSave = new FlxSave();
		save.bind('controls_v3', CoolUtil.getSavePath());
		save.data.keyboard = keyBinds;
		save.data.gamepad = gamepadBinds;
		save.flush();
		FlxG.log.add("Settings saved!");
	}

	public static function loadPrefs() {
		#if ACHIEVEMENTS_ALLOWED Achievements.load(); #end

		for (key in Reflect.fields(data))
			if (key != 'gameplaySettings' && Reflect.hasField(FlxG.save.data, key))
				Reflect.setField(data, key, Reflect.field(FlxG.save.data, key));

		if(Main.fpsVar != null)
			Main.fpsVar.visible = data.showFPS;

		#if (!html5 && !switch)
		FlxG.autoPause = ClientPrefs.data.autoPause;

		if(FlxG.save.data.framerate == null) {
			final refreshRate:Int = FlxG.stage.application.window.displayMode.refreshRate;
			data.framerate = Std.int(FlxMath.bound(refreshRate, 60, 240));
		}

		if (ClientPrefs.data.unlockFramerate) {
			FlxG.updateFramerate = 1000;
			FlxG.drawFramerate = 1000;
		} else if(data.framerate > FlxG.drawFramerate) {
			FlxG.updateFramerate = data.framerate;
			FlxG.drawFramerate = data.framerate;
		} else {
			FlxG.drawFramerate = data.framerate;
			FlxG.updateFramerate = data.framerate;
		}
		#end

		// Apply process priority setting
		#if windows
		if (data.processPriority != null && data.processPriority != '') {
			trace('Setting startup priority to: ${data.processPriority}');
			backend.window.Priority.setPriorityString(data.processPriority);

			// Start monitoring if enabled
			if (data.processPriorityMonitoring == true) {
				var priorityLevel = switch (data.processPriority.toLowerCase())
				{
					case "idle": 0;
					case "below normal", "belownormal", "below_normal": 1;
					case "normal": 2;
					case "above normal", "abovenormal", "above_normal": 3;
					case "high": 4;
					case "realtime", "real time", "real_time": 5;
					default: 2; // Default to Normal
				}

				trace('Starting priority monitoring with force-lock: ${data.processPriorityForceLock}');
				backend.window.Priority.startPriorityMonitoring(priorityLevel, data.processPriorityForceLock == true, 1000);
			}
		}
		#end

		if (data.fpsRework)
			FlxG.stage.window.frameRate = data.framerate;
		else
		{
			if (data.framerate > FlxG.drawFramerate)
			{
				FlxG.updateFramerate = data.framerate;
				FlxG.drawFramerate = data.framerate;
			}
			else
			{
				FlxG.drawFramerate = data.framerate;
				FlxG.updateFramerate = data.framerate;
			}
		}

		if(FlxG.save.data.gameplaySettings != null)
		{
			var savedMap:Map<String, Dynamic> = FlxG.save.data.gameplaySettings;
			for (name => value in savedMap)
				data.gameplaySettings.set(name, value);
		}

		// flixel automatically saves your volume!
		if(FlxG.save.data.volume != null)
			FlxG.sound.volume = FlxG.save.data.volume;
		if (FlxG.save.data.mute != null)
			FlxG.sound.muted = FlxG.save.data.mute;

		#if DISCORD_ALLOWED DiscordClient.check(); #end

		// controls on a separate save file
		var save:FlxSave = new FlxSave();
		save.bind('controls_v3', CoolUtil.getSavePath());
		if(save != null)
		{
			if(save.data.keyboard != null)
			{
				var loadedControls:Map<String, Array<FlxKey>> = save.data.keyboard;
				for (control => keys in loadedControls)
					if(keyBinds.exists(control)) keyBinds.set(control, keys);
			}
			if(save.data.gamepad != null)
			{
				var loadedControls:Map<String, Array<FlxGamepadInputID>> = save.data.gamepad;
				for (control => keys in loadedControls)
					if(gamepadBinds.exists(control)) gamepadBinds.set(control, keys);
			}
			reloadVolumeKeys();
		}
	}

	inline public static function getGameplaySetting(name:String, defaultValue:Dynamic = null, ?customDefaultValue:Bool = false):Dynamic
	{
		if(!customDefaultValue) defaultValue = defaultData.gameplaySettings.get(name);
		return /*PlayState.isStoryMode ? defaultValue : */ (data.gameplaySettings.exists(name) ? data.gameplaySettings.get(name) : defaultValue);
	}

	public static function reloadVolumeKeys()
	{
		TitleState.muteKeys = keyBinds.get('volume_mute').copy();
		TitleState.volumeDownKeys = keyBinds.get('volume_down').copy();
		TitleState.volumeUpKeys = keyBinds.get('volume_up').copy();
		toggleVolumeKeys(true);
	}
	public static function toggleVolumeKeys(?turnOn:Bool = true)
	{
		final emptyArray = [];
		FlxG.sound.muteKeys = turnOn ? TitleState.muteKeys : emptyArray;
		FlxG.sound.volumeDownKeys = turnOn ? TitleState.volumeDownKeys : emptyArray;
		FlxG.sound.volumeUpKeys = turnOn ? TitleState.volumeUpKeys : emptyArray;
	}
	public static function getQuality():StageQuality
		return @:privateAccess StageQuality.fromString(ClientPrefs.data.gameQuality);
}
