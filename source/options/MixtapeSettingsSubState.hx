package options;
import archipelago.substates.InfoPanelSubstate;
import states.freeplay.vslice.PlayerRegistry;
class MixtapeSettingsSubState extends BaseOptionsMenu
{
	public static var curBPMList:Array<Int> =  [0, 160, 160, 88, 160, 90, 105, 130, 100, 160, 180, 100, 125, 170, 140];
	var perfOpt:Option;
	var lastSourceAccessDebug:Bool;
	var lastSourceAccessResourceMode:String;
	var ghostRate:Option;
	var timerMethod:Option;
	public function new()
	{
		lastSourceAccessDebug = ClientPrefs.data.sourceAccessDebug;
		lastSourceAccessResourceMode = ClientPrefs.data.sourceAccessResourceMode;

		title = 'Mixtape Settings.';
		rpcTitle = 'Mixtape Settings'; // for Discord Rich Presence

		var option:Option = new Option('---GAMEPLAY---',
			"Options that will modify the gameplay of th engine to your liking.",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Ghost Doubles',
			"If checked, when hitting more than one note, a ghost of the character will appear.",
			'doubleGhosts',
			BOOL);
		addOption(option);

		var option:Option = new Option('Base Stage Gimmicks',
			"if checked, each weeks gimmick will activate.",
			'stageGimmick',
			BOOL);
		addOption(option);

		var option:Option = new Option('Health System Mode',
			"Switch how the health bar works",
			'healthMode',
			STRING,
			[
				"OG",
				"Mixtape",
				"Kade",
				"Tabi",
				"Double",
				"Lives",
				"Lives + HealthBar",
				"Random",
			]);
		if (Achievements.isUnlocked('freaky_bar'))
			option.options.insert(7, "Amalgam");
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Icon Bop',
			"How do you prefer the icons to bop",
			'iconBounce',
			STRING,
			[
				"Base",
				"Mixtape",
				"Dave and Bambi",
				"Old Psych",
				"Strident Crisis",
				"Plank Engine",
				"Golden Apple",
				"VS Steve",
			]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Input System',
		"The input system you wish to use.",
		'inputSystem',
		STRING,
		[
			"Native",
			"Native-old",
			"Andromeda (legacy)",
			"Troll Engine"
			//"BEAT! Engine",
			//"Kade Engine",
			//"ZoroForce EK",
			//"Mic'ed Up Engine",
			//"YoshiEngine",
			//"Kade Engine Community",
			//"Rhythm"
		]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('No Antimash',
			"If checked, makes spamming much easier to do.", 'ezSpam', BOOL);
		addOption(option);

		var option:Option = new Option('Ranking System',
		"The ranking system you wish to use.\nMixtape: Accuracy-Based ranking system with more through ranks.\nV-Slice: Score, Accuracy and Miss based ranking system with simplistic ranks.\n(Keep in mind, both systems save separately, so your score on one system wont transfer to the other!)",
		'ranking',
		STRING,
		[
			"Mixtape",
			"V-Slice",
			// Maybe other ranking systems in the future?
		]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Intro Skip When',
		"Choose when the intro can be skipped.",
		'skipWhen',
		STRING,
		[
			"Freeplay",
			"Story",
			"Freeplay & Story",
			"None"
		]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Intro Skip To',
		"The note skipped to when the intro is skipped.",
		'skipMode',
		STRING,
		[
			"First Note",
			"First BF Note"
		]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Show Keybinds on Start Song',
			"If checked, your keybinds will be shown on the strum that they correspond to when you start a song.",
			'showKeybindsOnStart',
			BOOL);
		addOption(option);

		var option:Option = new Option('In-Game Rating',
			"If checked, the ratings will be in-game instead of on the hud.",
			'inGameRatings',
			BOOL);
		addOption(option);

		var option:Option = new Option('Start Hidden',
			"If checked, the hud will be invisible during the countdown.",
			'startHidden',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Rendered Text',
			"If checked, adds text that shows\nthe amount of notes loaded currently/Max amount of notes loaded total/Max amount of notes currently in the notes array.",
			'showRenderText',
			BOOL);
		addOption(option);

		var option:Option = new Option('Mix-Up Mode',
			"Have you ever hear of Funky Friday/Friday Night Bloxin'?\nWell is essentially that, except it's single player.",
			'mixupMode',
			BOOL);
		//addOption(option);

		var option:Option = new Option('Opp. Difficulty',
			"ONLY WORKS IF MIX-UP MODE IS ON!!!\nSet the level of how badly the opponent beats your butt.",
			'aiDifficulty',
			STRING,
			[
			"Baby Mode",
			"Easier",
			"Normal",
			"Harder",
			"Hardest",
			"Average FNF Player",
			"Dont"]
		);
		//addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('No Antimash',
			"If checked, makes spamming much easier to do.", 'ezSpam', BOOL);
		addOption(option);

		var option:Option = new Option('Show Rating Pop-Up',
			"If checked, \"Rating Pop-Up\" shows up every time you hit notes.\nUnchecking reduces a little bit of memory usage.",
			'showComboRating',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Combo Number Pop-Up',
			"If checked, \"Combo Number Pop-Up\" shows up every time you hit notes.\nUnchecking reduces a little bit of memory usage.",
			'showComboNum',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Combo Pop-Up',
			"If checked, \"Combo Pop-Up\" shows up every time you hit notes.\n(I don't think anyone checks this option)",
			'showCombo',
			BOOL);
		addOption(option);

		var option:Option = new Option('Combo <-> Notes',
			"If checked, the score pop-up become a note counter instead combo.\nIt counts both opponent and player note hits.",
			'changeNotes',
			BOOL);
		addOption(option);

		var option:Option = new Option('---NOTE RENDERING---',
			"Change how the engine handles all dem notes!",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Automatic Note Spawn Time',
			"If checked, the Notes' spawn time will instead depend on the scroll speed. \nUseful if you don't want notes just spawning out of thin air.", 'dynamicSpawnTime', BOOL);
		addOption(option);

		final option:Option = new Option('Note Spawn Time', // Name
      'Changes how early/close a note needs to be before it appears on screen.', // Description
      'noteSpawnTime', // Save data variable name
      FLOAT); // Variable type
    option.scrollSpeed = 2;
    option.minValue = 0.01;
    option.maxValue = 10;
    option.changeValue = 0.1;
    option.displayFormat = '%vX';
    addOption(option);

		var option:Option = new Option('Better Recycling',
			"If checked, the game will use NoteGroup's recycle system.\nIt boosts game performance massively.",
			'betterRecycle',
			BOOL);
		addOption(option);

		final option:Option = new Option('Max Rendered Notes: ',
			"The max amount of notes that the game can render onscreen.\nTo remove this limit, set it to 0.",
			'maxNotes',
			INT);
    addOption(option);
    option.scrollSpeed = 2000;
    option.minValue = 0;
    option.maxValue = 99999;
    option.displayFormat = '%v Notes';

		var option:Option = new Option('Invisible overlapped notes:',
			"I thought It would be nice because I implemented skipping feature\nI won't care about cheating anymore",
			'hideOverlapped',
			FLOAT);
		option.displayFormat = "%v pixel";
		option.scrollSpeed = 10.0;
		option.minValue = 0.0;
		option.maxValue = 10.0;
		option.changeValue = 0.1;
		option.decimals = 1;
		addOption(option);

		var option:Option = new Option('Process Notes before Spawning',
			"If checked, it process notes before they spawn.\nIt boosts game performance massively.\nIt is recommended to enable this option.",
			'processFirst',
			BOOL);
		addOption(option);

		 var option:Option = new Option('Skip Process for Spawned Note',
			"If checked, enables Skip Note Function.\nIt boosts game performance massively, but it only works in specific situations.\nIf you don't understand, enable this.",
			'skipSpawnNote',
			BOOL);
		addOption(option);

		 var option:Option = new Option('Optimize Process for Spawned Note',
			"If checked, it judges whether or not to do hit process\nimmediately when a note spawned. It boosts game performance massively,\nbut it only works in specific situations. If you don't understand, enable this.",
			'optimizeSpawnNote',
			BOOL);
		addOption(option);

		var option:Option = new Option('Enable Spawn Note Callback',
			"If unchecked, the game will not send spawn event\non Lua/HScript for spawned notes. Improves performance.",
			'spawnNoteEvent',
			BOOL);
		addOption(option);

		var option:Option = new Option('noteHitEvents for Skipped Notes',
			"If unchecked, the game will not send any hit event\non Lua/HScript for skipped notes. Improves performance.",
			'skipNoteEvent',
			BOOL);
		addOption(option);

		var option:Option = new Option('noteHitPreEvent',
			"If unchecked, the game will not send any noteHitPreEvent on Lua/HScript.",
			'noteHitPreEvent',
			BOOL);
		addOption(option);

        var option:Option = new Option('noteHitEvent',
			"If unchecked, the game will not send any noteHitEvent on Lua/HScript.\nNot recommended to disable this option.",
			'noteHitEvent',
			BOOL);
		addOption(option);

		var option:Option = new Option('Accurate Song Position',
			"If checked, songPosition supports microSeconds.\nBut It doesn't support for very old CPUs.",
			'nanoPosition',
			BOOL);
		option.onChange = onChangeCounterMethod;
		timerMethod = option;
		addOption(option);

		var option:Option = new Option('Note Shaders', //Name
			"If unchecked, disables note shaders.\nPlease use the noteSkin older than psych v0.6.x!", //Description
			'noteShaders',
			BOOL);
		addOption(option);

		final option:Option = new Option('Enable Note Colors',
		'If unchecked, notes won\'t be able to use your currently set colors.',
		'enableColorShader',
    BOOL);
    addOption(option);

		var option:Option = new Option('Remove Overlapped Notes',
			"If checked, the game will remove notes which are hidden behind the others.\nRange is controlled by the option below.",
			'skipGhostNotes',
			BOOL);
		addOption(option);

		var option:Option = new Option(' - Threshold:',
			"Threshold of the option above.\nYou can set it in millisecond.",
			'ghostRange',
			FLOAT);
		option.displayFormat = '%v ms';
		option.scrollSpeed = 0.1;
		option.minValue = 0.001;
		option.maxValue = 1000;
		option.changeValue = 0.001;
		option.decimals = 3;
		addOption(option);
		option.onChange = onRangeUpdateRate;
		ghostRate = option;

		var option:Option = new Option('Faster Sort',
			"If checked, It sorts only visible objects.",
			'fastSort',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Notes again after Skip',
			"If checked, it tries preventing notes from showing only halfway through.",
			'showAfter',
			BOOL);
		addOption(option);

        var option:Option = new Option('Keep Notes in Screen',
		 	"If checked, notes will display from top to bottom, even if they are skippable.\nIf unchecked, it improves performance, especially if a lot of notes are displayed.",
		 	'keepNotes',
		 	BOOL);
		addOption(option);

		var option:Option = new Option('Sort Notes:',
			"Choose which way the notes array is sorted every frame when notes are added.\nSetting to \'Never\' improves performance, especially if a lot of notes are displayed.\nDefault: \"After Note Finalized\"",
			'sortNotes',
			STRING,
			[
				'Never',
				'After Note Spawned',
				'After Note Processed',
				'After Note Finalized',
				'Reversed',
				'Chaotic',
				'Random',
				'Shuffle',
			]); //Variable type
		addOption(option);

		var option:Option = new Option('---SCORE TEXT---',
			"Make that giant line of text meet your needs and NOT take up the whole screen",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Show Score Text',
			'Pretty self explanitory, huh?',
			'showScoreText',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Score',
			'Pretty self explanitory, huh?',
			'showScore',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Misses',
			'Pretty self explanitory, huh?',
			'showMisses',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Rating',
			'Pretty self explanitory, huh?',
			'showRating',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Ranking',
			'Toggles the Rank Indicator on the bottom left of your screen',
			'showRanking',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show NPS',
			'Pretty self explanitory, huh?',
			'showNPS',
			BOOL);
		addOption(option);

		var option:Option = new Option('Show Health',
			'Pretty self explanitory, huh?',
			'showHealth',
			BOOL);
		addOption(option);


		var option:Option = new Option('---MODCHART---',
			"Modify how the modchart system runs!\n(Not all options affect both modchart systems!)",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Enable 3D Cameras',
			'Enables or disables 3D camera functionality.\nDisabling this may improve performance by skipping 3D transformations.',
			'camera3dEnabled',
			BOOL);
		addOption(option);

		var option:Option = new Option(
			'Optimized Holds',
			"If checked, smooth holds will have fewer calls to the modchart system for position info.\nBest to leave this on, unless you have a high-end PC and require the highest accuracy rendering for, some reason.",
			'optimizeHolds',
			BOOL
		);
		addOption(option);

		var option:Option = new Option('Z-Axis Scale',
			'Scales the Z-axis values to control perceived depth.\nHigher values increase depth, lower values flatten it.',
			'zScale',
			FLOAT);
		option.scrollSpeed = 10;
		option.minValue = 0.1;
		option.maxValue = 5.0;
		option.changeValue = 0.1;
		option.decimals = 1;
		addOption(option);

		var option:Option = new Option('Render Arrow Paths',
			'Renders the trajectory lines of arrows.\nWARNING: This affects performance due to path computation.',
			'renderArrowPaths',
			BOOL);
		addOption(option);

		var option:Option = new Option('Styled Arrow Paths',
			'Applies visual styles to arrow paths (color, scale, alpha).\nOnly works when "Render Arrow Paths" is enabled.',
			'styledArrowPaths',
			BOOL);
		addOption(option);

		var option:Option = new Option('Arrow Path Quality',
			'Controls path rendering frequency.\nLower = Smoother paths (better quality, worse FPS)\nHigher = Faster rendering (lower quality, better FPS)\n(Recommended: 2-3)',
			'arrowPathFrameSkip',
			INT);
		option.scrollSpeed = 1;
		option.minValue = 1;
		option.maxValue = 6;
		option.changeValue = 1;
		option.decimals = 0;
		addOption(option);

		var option:Option = new Option('Arrow Path Boundary',
			'Pixels outside screen to still render paths.\nLower = Better FPS, Higher = Less pop-in\n(Recommended: 300)',
			'arrowPathBoundary',
			INT);
		option.scrollSpeed = 10;
		option.minValue = 0;
		option.maxValue = 1000;
		option.changeValue = 50;
		option.decimals = 0;
		addOption(option);

		var option:Option = new Option('Draw Dist. Mult',
			"A multiplier to note's draw distance. Higher number means notes can be seen from further away, less means closer.\nNote that with higher numbers, draw distance is still capped by the spawn distance (which is only modifiable by modcharts) so it's only recommended to lower this value for low-end PCs.\nKEEP IN MIND, ANYTHING PAST X2 IS UNTESTED AND WILL MOST LIKELY BREAK SOMETHING!\nYOU HAVE BEEN WARNED!!!",
			'drawDistanceModifier',
			FLOAT);
		option.displayFormat = 'x%v';
		option.decimals = 1;
		option.changeValue = 0.1;
		option.minValue = 0.8;
		option.maxValue = 10;
		option.scrollSpeed = 20;
		addOption(option);

		var option:Option = new Option('Hold Subdivisions',
			"How many divisions are in a hold note with smooth holds.\nMore means smoother holds, but more of a performance hit.",
			'holdSubdivs',
			INT
		);
		option.displayFormat = '%v';
		option.changeValue = 1;
		option.minValue = 1;
		option.maxValue = 8;
		option.scrollSpeed = 20;
		addOption(option);

		var option:Option = new Option('Hold End Scale',
			'Scales the size of hold note endings.\nAdjust for visual preference.',
			'holdEndScale',
			FLOAT);
		option.scrollSpeed = 10;
		option.minValue = 0.1;
		option.maxValue = 3.0;
		option.changeValue = 0.1;
		option.decimals = 1;
		addOption(option);

		var option:Option = new Option('Prevent Scaled Hold Ends',
			'Prevents scaling the hold note endings.\nWARNING: May affect performance with many holds on screen.',
			'preventScaledHoldEnd',
			BOOL);
		addOption(option);

		var option:Option = new Option('Column Specific Modifiers',
			'Enables column-specific modifiers.\nDisabling may improve performance by reducing calculations.',
			'columnSpecificModifiers',
			BOOL);
		addOption(option);

		var option:Option = new Option('Holds Behind Strums',
			'Shows sustain notes behind the strum line.\nVisual preference option.',
			'holdsBehindStrum',
			BOOL);
		addOption(option);

		var option:Option = new Option('---FREEPLAY---',
			"Wanna switch up freeplay? Well here ya go!",
			'',
			LABEL);
		addOption(option);

		var freemenus:Array<String> = ['Mixtape', 'Osu', 'Base Game', 'Dynamic'];
		for (theme in Mods.loadFileList('custom_freeplays/', ['.hx']))
			freemenus.push(theme);
		var option:Option = new Option('Freeplay Menu:',
			"Which freeplay menu do you prefer?\n(This has no effect on Archipelago Mode)\nBase Game: V-Slice style menu with enhanced features\nDynamic: Experimental freeplay with streaming song load",
			'freeplayMenu',
			STRING,
			freemenus);
		addOption(option);
		option.displayFormat = '< %v >';

		var playerIds:Array<String> = PlayerRegistry.instance.listAllEntryIds();
		var option:Option = new Option('DJ Character:',
			"Which freeplay DJ do you prefer?\n(This has no effect on Archipelago Mode)",
			'djCharacter',
			STRING,
			playerIds);
		addOption(option);
		option.displayFormat = '< %v >';
		option.onChange = function() {onChangeDJ(option.curOption);};

		var option:Option = new Option('Showcase Mode Warnings',
			"If checked, warnings will be displayed in freeplay menus when showcase mode is enabled.\nThese warnings only appear when NOT in Archipelago mode.",
			'showcaseWarnings',
			BOOL);
		addOption(option);

		var option:Option = new Option('Dynamic Loading Mode',
			"Control how songs are loaded in freeplay:\nOff: Sync Load - All songs load at startup (original behavior)\nAdaptive: Hybrid preload ~20 songs + load remaining on-demand\nAggressive: On-demand only - Songs load as you scroll",
			'dynamicFreeplayLoading',
			STRING,
			[
				'Off (Sync Load)',
				'Adaptive (Hybrid)',
				'Aggressive (On-Demand)'
			]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Show Loading Progress Bar',
			"If checked, a progress bar will be displayed while songs are loading in freeplay.",
			'showLoadingBar',
			BOOL);
		addOption(option);

		var option:Option = new Option('Allow Scroll During Load',
			"If checked, you can scroll through freeplay while songs are still loading.\nIf unchecked, scrolling is blocked until all songs are loaded.",
			'allowScrollDuringLoad',
			BOOL);
		addOption(option);

		var option:Option = new Option('---SPLASH SCREEN---',
			"cuz why not",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Skip Splash Screen',
			"If checked, the splash screen will be skipped on startup.",
			'skipSplash',
			BOOL);
		addOption(option);

		var option:Option = new Option('Play Memes on Splash Screen',
			"If checked, the splash screen will play memes instead of the normal splash screen.\n(HAS MOD FOLDER SUPPORT!)",
			'memeSplash',
			BOOL);
		addOption(option);

		var option:Option = new Option('Warm-Up Mode',
			"Select how you would like the warm-ups to be treated",
			'warmupMode',
			STRING,
			[
				'Ask',
				'Always',
				'Skip',
				'Playlist Select'
			]);
		option.onChange = function() {};
		addOption(option);

		var option:Option = new Option('---MENUS---',
			"Getting tired of the same-old same-old?\nWell try out some other menus and options!",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Chart Editor Style',
			"Choose the style of the chart editor.\nNew: Modern Psych Engine editor\nOld: Original chart editor\nMixtape: Advanced editor with Archipelago-style UI, animations, and analytics",
			'chartEditorStyle',
			STRING,
			[
				'New',
				'Old',
				'Mixtape'
			]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Backup Selection Mode',
			"Choose how backup files are loaded in Chart Creator Menu.\nRecent: Automatically load the most recent backup\nChoose: Show a list to pick from",
			'chartBackupSelection',
			STRING,
			[
				'Recent',
				'Choose'
			]);
		addOption(option);
		option.displayFormat = '< %v >';

		var loadingThemes:Array<String> = ['Psych', 'Mixtape'];
		var option:Option = new Option('Loading Screen Theme:',
			"Which loading screen theme do you prefer?\nPsych: The classic loading screen\nMixtape: A new loading screen based on the splash screen with animated logo",
			'loadingScreenTheme',
			STRING,
			loadingThemes);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Menu Music:',
			"What song do you prefer for the Main Menu?\n(And like 90% of every other menu as well)",
			'menuSong',
			STRING,
			['None', 'Pause Menu', 'Panix Press', 'TitleMania', 'Base Game']);
		addOption(option);
		option.displayFormat = '< %v >';
		option.onChange = onChangeMenuMusic;

		var option:Option = new Option('Pause Music:',
			"What song do you prefer for the Pause Screen?",
			'pauseMusic',
			STRING,
			['None', 'Breakfast', 'Breakfast (Pixel)', 'Breakfast (Pico)', 'girlfriendsRingtone', 'stayFunky', 'Tea Time', 'Celebration', 'Drippy Genesis', 'Reglitch', 'False Memory', 'Funky Genesis', 'Late Night Cafe', 'Late Night Jersey', 'Silly Little Sample Song']);
		addOption(option);
		option.displayFormat = '< %v >';
		option.onChange = onChangePauseMusic;

		var option:Option = new Option('Editor Music:',
			"What song do you prefer for the Editors?",
			'editorMusic',
			STRING,
			[
				'None',
				'Pause Menu',
				FlxG.random.bool(0.3) ? 'Menu Menu' : "Menu Music",
				'Artistic Expression',
				'DSI Shop',
				'Mii Theme',
				'Wii Shop',
				'Sneaky Adventure',
				'SkyDecay 5',
				'Ice Flow',
				'Monkeys Spinning Monkeys',
				'Quirky Dog',
				'Carefree',
				'Scheming Weasel',
				'Local Forecast',
				'Sneaky Snitch',
				'Fluffing a Duck'
			]);
		addOption(option);
		option.displayFormat = '< %v >';
		option.onChange = onChangeEditorMusic;

		var option:Option = new Option('Editor Music Volume:',
			"How loud do you want the music to be?",
			'editorMusVol',
			FLOAT);
		option.scrollSpeed = 20;
		option.minValue = 0;
		option.maxValue = 5; // Because 1 just isn't enough sometimes
		option.decimals = 1;
		option.changeValue = 0.1;
		addOption(option);

		var option:Option = new Option('Menu Theme',
			"Select the theme you want to use\n(Has not effect on the chart editor theme)",
			'menuTheme',
			STRING,
			["Light", "Dark"]);
		option.displayFormat = '< %v >';
		option.onChange = function() {if (ClientPrefs.data.menuTheme == "Dark") Achievements.unlock('much_better');};
		addOption(option);

		var option:Option = new Option('---MISC.---',
			"Random Options that do various things.",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Three Digits Delimiter',
			'If checked, it will improves the visibility of large numbers, such as 1000 or more.',
			'numberFormat',
			BOOL);
		addOption(option);

		var option:Option = new Option('Enable Garbage Collection',
			"If checked, Your memory usage will be normalized, but you'll have lag spikes.\nBut, unchecked, little to no lag spikes, but higher average memory usage.",
			'garbageCollection',
			BOOL);
		option.onChange = function() {MemoryUtil.init();};
		addOption(option);

		#if windows
		var option:Option = new Option('Process Priority',
			"Sets the process priority level for better performance control.\nHigher priorities give more CPU time but can affect system responsiveness.\nChanges take effect immediately.",
			'processPriority',
			STRING,
			['Idle', 'Below Normal', 'Normal', 'Above Normal', 'High', 'Realtime']);
		option.displayFormat = '< %v >';
		option.onChange = function() {
			backend.window.Priority.setPriorityString(ClientPrefs.data.processPriority);

			// Update monitoring if enabled
			if (ClientPrefs.data.processPriorityMonitoring) {
				var priorityLevel = switch (ClientPrefs.data.processPriority.toLowerCase())
				{
					case "idle": 0;
					case "below normal", "belownormal", "below_normal": 1;
					case "normal": 2;
					case "above normal", "abovenormal", "above_normal": 3;
					case "high": 4;
					case "realtime", "real time", "real_time": 5;
					default: 2;
				}
				backend.window.Priority.setTargetPriority(priorityLevel);
			}
		};
		addOption(option);

		var option:Option = new Option('Priority Monitoring',
			"If checked, continuously monitors the process priority for external changes.\nUseful for detecting when Task Manager changes the priority.",
			'processPriorityMonitoring',
			BOOL);
		option.onChange = function() {
			if (ClientPrefs.data.processPriorityMonitoring) {
				// Start monitoring
				var priorityLevel = switch (ClientPrefs.data.processPriority.toLowerCase())
				{
					case "idle": 0;
					case "below normal", "belownormal", "below_normal": 1;
					case "normal": 2;
					case "above normal", "abovenormal", "above_normal": 3;
					case "high": 4;
					case "realtime", "real time", "real_time": 5;
					default: 2;
				}
				backend.window.Priority.startPriorityMonitoring(priorityLevel, ClientPrefs.data.processPriorityForceLock, 1000);
			} else {
				// Stop monitoring
				backend.window.Priority.stopPriorityMonitoring();
			}
		};
		addOption(option);

		var option:Option = new Option('Priority Force-Lock',
			"If checked, automatically restores the priority if changed externally.\nRequires Priority Monitoring to be enabled to function.",
			'processPriorityForceLock',
			BOOL);
		option.onChange = function() {
			if (ClientPrefs.data.processPriorityMonitoring) {
				backend.window.Priority.setForceLock(ClientPrefs.data.processPriorityForceLock);
			}
		};
		addOption(option);

		#if EFFICIENCY_MODE_ALLOWED
		var option:Option = new Option('Efficiency Mode',
			"Enables Windows Efficiency Mode for reduced power consumption and heat generation.\nLowers process priority and optimizes for battery life.\nIdeal for laptop users or when running on battery power.",
			'efficiencyMode',
			BOOL);
		option.onChange = function() {
			#if windows
			var success = backend.window.EfficiencyMode.setEfficiencyMode(ClientPrefs.data.efficiencyMode);
			if (!success && ClientPrefs.data.efficiencyMode) {
				ClientPrefs.data.efficiencyMode = false; // Revert if failed
			}
			#end
		};
		addOption(option);
		#end
		#end

		var option:Option = new Option('Allow Visualizers',
			"If unchecked, the visualizers will be turned off.",
			'allowVis',
			BOOL);
		addOption(option);

		var option:Option = new Option('Allow Visualizers on health bar',
			"If unchecked, the visualizers on the health bar will be turned off.",
			'healthVis',
			BOOL);
		addOption(option);

		var option:Option = new Option('Visualizer Opacity',
			"The opacity the visualizer. (THIS AFFECTS ALL VISUALIZERS!)",
			'visOpacity',
			FLOAT);
		option.scrollSpeed = 20;
		option.minValue = 0;
		option.maxValue = 1;
		option.decimals = 1;
		option.changeValue = 0.1;
		addOption(option);

		var option:Option = new Option('Audio Display Quality',
			"The analytical quality of music data for the visualizer.",
			'audioDisplayQuality',
			INT);
		option.scrollSpeed = 20;
		option.minValue = 1;
		option.maxValue = 4;
		addOption(option);

		var option:Option = new Option('Audio Display Update',
			"The reaction interval of the music analyzer for the visualizer.",
			'audioDisplayUpdate',
			INT);
		option.displayFormat = '%vMS';
		option.scrollSpeed = 20;
		option.minValue = 0;
		option.maxValue = 200;
		addOption(option);

		var option:Option = new Option(
			'Silent Volume Noise',
			"If checked, The volume wont make noise when you turn up/down the volume",
			'silentVol',
			BOOL
		);
		addOption(option);

		var option:Option = new Option(
			'Raise Volume Sound',
			"The sound that plays when you change the volume.",
			'volUp',
			STRING,
			[
			"beep",
			"bfBeep",
			"cancelMenu",
			"clickText",
			"confirmMenu",
			"dialogue",
			"dialogueClose",
			"GF_4",
			"hitsound",
			"Metronome_Tick",
			"pixelText",
			"scrollMenu",
			"snd_hurt1",
			"txtSans",
			"Volup"]
		);
		addOption(option);
		option.onChange = onChangeSoundUp;
		option.displayFormat = '< %v >';

		var option:Option = new Option(
			'Lower Volume Sound',
			"The sound that plays when you change the volume.",
			'volDown',
			STRING,
			[
			"beep",
			"bfBeep",
			"cancelMenu",
			"clickText",
			"confirmMenu",
			"dialogue",
			"dialogueClose",
			"GF_4",
			"hitsound",
			"Metronome_Tick",
			"pixelText",
			"scrollMenu",
			"snd_hurt1",
			"txtSans",
			"Voldown"]
		);
		addOption(option);
		option.onChange = onChangeSoundDown;
		option.displayFormat = '< %v >';

		var option:Option = new Option(
			'Max Volume Sound',
			"The sound that plays when you reach max volume.",
			'volMax',
			STRING,
			[
			"beep",
			"bfBeep",
			"cancelMenu",
			"clickText",
			"confirmMenu",
			"dialogue",
			"dialogueClose",
			"GF_4",
			"hitsound",
			"Metronome_Tick",
			"pixelText",
			"scrollMenu",
			"snd_hurt1",
			"txtSans",
			"VolMAX"]
		);
		addOption(option);
		option.onChange = onChangeSoundMax;
		option.displayFormat = '< %v >';

		var option:Option = new Option('Check the Archipelago World',
			"If checked, the engine will check the current version of the Friday Night Funkin Archipelago World at launch.",
			'checkAPWorld',
			BOOL);
		addOption(option);

		var option:Option = new Option('Allow Username Detection',
			"Uncheck this to prevent the game from leaking your computer name. Usually a good idea for streamers.",
			'username',
			BOOL);
		addOption(option);

		var option:Option = new Option('Break The Sticker Audio',
			"Literally just locks the sound to a funny bug I found.",
			'audioBreak',
			BOOL);
		addOption(option);

		var option:Option = new Option('Enable Time-Specific Events',
			"If checked, things that are day/month related (Pride Month, Christmas, etc.) will be turned off.\n(ANY SONGS THAT ARE SPECIFIC TO AN EVENT/HOLIDAY WILL ALWAYS BE ABLE AVAILABLE IF THIS IS TURNED OFF!).",
			'allowEvents',
			BOOL);
		addOption(option);

		var option:Option = new Option(
			'Loading Preference: ',
			"When a song is loading, select how much to load.",
			'loadingState',
			STRING,
			[
			"Nothing",
			"Song Only",
			"Everything"]
		);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Enable Artemis', // even tho only one person asked, it here
			"Got An RGB Keyboard Like A Razer Cynosa Chroma Gaming Keyboard?\n
			Turn This Bad Boy On To Get Your Keyboard In The Action Too!\n
			(YOU MUST HAVE ARTEMIS INSTALLED AND THE PROFILE SET TO MIXTAPE FOR IT TO WORK!)\n
			(YOU WILL BE SENT TO THE TITLE SCREEN WHEN YOU LEAVE IF THIS IS ON!)", 'enableArtemis', BOOL);
		//addOption(option); maybe one day
		var option:Option = new Option('---EXPERIMENTAL---',
			"These settings are experimental and may not work correctly!",
			'',
			LABEL);
		addOption(option);

		var option:Option = new Option('Experimental Garbage Collection',
			"If checked, enables experimental GC control that disables garbage collection in menus and gameplay to prevent hangs,\nbut enables it during loading with forced cleanup. May improve stability on some systems.",
			'experimentalGC',
			BOOL);
		option.onChange = function() {backend.GarbageController.updateFromPrefs();};
		addOption(option);

		/*var option:Option = new Option('Use Experimental Note Pool',
			"If checked, all notes will be generated and managed through an optimized NotePool system for better performance.\nWARNING: This is experimental and may cause issues!",
			'useExperimentalNotePool',
			BOOL);
		addOption(option);
		option.onChange = onChangeExperimentalNotePool;*/

		var option:Option = new Option('Preload Song',
			"If checked, songs will be preloaded using ASync processing when loading into PlayState for improved performance.\nWARNING: This is experimental and may cause issues!",
			'preloadSong',
			BOOL);
		addOption(option);

		var option:Option = new Option('Finalize at Birth',
			"If checked, preloaded notes will only be finalized when they spawn into the playfield. This improves memory efficiency when preloading songs.",
			'finalizeAtBirth',
			BOOL);
		addOption(option);

		var option:Option = new Option('Chart Loading',
			"How do you prefer the charts load?",
			'chartPreload',
			STRING,
			[
				"Off",
				"No Threadding",
				"On"
			]);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('---DEBUG---',
			"For Devs who want a more refined creation experence!\n(or for people who are sick of the traces)",
			'',
			LABEL);

		addOption(option);



		var option:Option = new Option('Disable Debug Traces',
			"If checked, debug trace outputs will be disabled for better performance.",
			'disableDebugTraces',
			BOOL);
		addOption(option);

		var option:Option = new Option('Disable Haxe Traces',
			"If checked, Haxe trace() function calls will be disabled for better performance.",
			'disableHaxeTraces',
			BOOL);
		addOption(option);

		var option:Option = new Option('Trace Mode',
			"Choose where traces appear: Console (traditional), Game (in-game viewer), or Both",
			'traceMode',
			STRING,
			['CONSOLE', 'GAME', 'BOTH']);
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('Max In-Game Traces',
			"Maximum number of traces to keep in the in-game viewer (higher = more memory)",
			'maxInGameTraces',
			INT
		);
		option.displayFormat = '%v traces';
		option.changeValue = 10;
		option.minValue = 50;
		option.maxValue = 500;
		option.scrollSpeed = 20;
		addOption(option);

		var option:Option = new Option('Enable Frame Trace Limiting',
			"If checked, limits console traces per frame to prevent lag spikes during heavy trace output",
			'enableFrameTraceLimiting',
			BOOL);
		addOption(option);

		var option:Option = new Option('Max Traces Per Frame',
			"Maximum traces to output per frame when frame limiting is enabled",
			'maxTracesPerFrame',
			INT
		);
		option.displayFormat = '%v traces/frame';
		option.changeValue = 1;
		option.minValue = 1;
		option.maxValue = 20;
		option.scrollSpeed = 10;
		addOption(option);

		var option:Option = new Option('YScript Debug Mode',
			"If checked, YScript will trace detailed execution information including statements, expressions, and function calls for debugging purposes.",
			'yscriptDebugMode',
			BOOL);
		addOption(option);

		#if sys
		var option:Option = new Option('Use Trace Threading',
			"Process console traces on separate thread for better performance (experimental)",
			'useTraceThreading',
			BOOL);
		addOption(option);
		#end

		var option:Option = new Option('Show Rendered Text',
			"If checked, debug information about rendered objects will be displayed during gameplay.",
			'showRenderedText',
			BOOL);
		addOption(option);

		var option:Option = new Option('Ignore Tween Errors',
			"Disables the error message that appears when a tween is called on a non-existent object.",
			'ignoreTweenErrors',
			BOOL);

		addOption(option);

		var option:Option = new Option('Show Crash Dialogue',
			"Disables the crash dialogue that appears when the game crashes.",
			'showCrash',
			BOOL);

		addOption(option);

		var option:Option = new Option('Ignore Throws',
			"DANGEROUS DEBUG OPTION: Completely ignores all crashes and errors.\nOnly prevents crash escalation - NO logging, reporting, or recovery.\nUSE ONLY FOR SPECIFIC DEBUGGING PURPOSES!",
			'ignoreThrows',
			BOOL);
		addOption(option);

		var option:Option = new Option('Runtime Source Code',
			"If checked, allows viewing the source code of the engine at runtime for debugging purposes.\nWARNING: This may be resource-intensive and is intended for advanced users only.",
			'sourceAccessDebug',
			BOOL);
		option.onChange = function() {
			if (yutautil.typeregistry.BuildDataLoader.isLoading()) {
				showSourceAccessLoadLockPrompt();
				option.setValue(lastSourceAccessDebug);
				reloadCheckboxes();
				return;
			}

			lastSourceAccessDebug = ClientPrefs.data.sourceAccessDebug;
			yutautil.typeregistry.BuildDataLoader.onSourceAccessSettingsChanged();
		};
		addOption(option);

		var option:Option = new Option('Precise Crash Expression Search',
			"Improves crash expression detection by using position-aware source scanning and typeregistry metadata.\nThis is more accurate but can be slower when a crash happens.",
			'crashExpressionDeepSearch',
			BOOL);
		addOption(option);

		var option:Option = new Option('Source Access Resource Mode',
			"Choose which embedded type resources may be loaded when Runtime Source Code is enabled.\nAny: Try both compressed then uncompressed.\nCompressed Only: Only allow typeregistry_compressed_data.\nUncompressed Only: Only allow typeregistry_full_data.",
			'sourceAccessResourceMode',
			STRING,
			[
				'Any',
				'Compressed Only',
				'Uncompressed Only'
			]);
		option.onChange = function() {
			if (yutautil.typeregistry.BuildDataLoader.isLoading()) {
				showSourceAccessLoadLockPrompt();
				option.setValue(lastSourceAccessResourceMode);
				var prevIndex = option.options.indexOf(lastSourceAccessResourceMode);
				if (prevIndex >= 0) option.curOption = prevIndex;
				updateTextFrom(option);
				return;
			}

			lastSourceAccessResourceMode = ClientPrefs.data.sourceAccessResourceMode;
			yutautil.typeregistry.BuildDataLoader.onSourceAccessSettingsChanged();
		};
		addOption(option);
		option.displayFormat = '< %v >';

		var option:Option = new Option('AP Server Compression',
		'Tell the Engine to ask for compressed data. (WIP)',
		'apCompressed', BOOL);
		addOption(option);

		if (Sys.args().indexOf('-livereload') != -1)
		{

			var option:Option = new Option('---Compiler Options---', '', '', LABEL);
			addOption(option);

			var option:Option = new Option('Assess Initial Memory',
				"Checks the initial memory usage of the game.",
				'showInitialMemoryUsage',
				BOOL);
			addOption(option);

			var option:Option = new Option('Show CMD Progress',
				"Shows the progress of the memory usage in the command line.",
				'showProgressInCMD',
				BOOL);
			addOption(option);

			var option:Option.EnumOption<yutautil.CollectionUtils.Size> = new Option.EnumOption<yutautil.CollectionUtils.Size>('Size Accuracy',
				"Sets the accuracy of the size measurement.",
				'SizeAccuracy',
				yutautil.CollectionUtils.Size
			);
			addOption(option);

		}

		super();
	}

	var changedMusic:Bool = false;
	var indeed:Int = 0;

	function showSourceAccessLoadLockPrompt():Void
	{
		var state = yutautil.typeregistry.BuildDataLoader.getLoadState();
		var stateText = state != null ? Std.string(state) : 'Unknown';
		openSubState(new InfoPanelSubstate(
			'Source Access Settings Locked',
			'Build data is currently loading (' + stateText + ').\n\nPlease wait until loading is complete before changing Runtime Source Code settings.'
		));
	}

	function onChangePauseMusic()
	{
		//TODO: find a better way to do this lol
		switch (ClientPrefs.data.pauseMusic)
		{
			case 'None':
				indeed = 0;
			case 'Breakfast':
				indeed = 1;
			case 'Breakfast (Pixel)':
				indeed = 2;
			case 'Breakfast (Pico)':
				indeed = 3;
			case 'girlfriendsRingtone':
				indeed = 4;
			case 'stayFunky':
				indeed = 5;
			case 'Tea Time':
				indeed = 6;
			case 'Celebration':
				indeed = 7;
			case 'Drippy Genesis':
				indeed = 8;
			case 'Reglitch':
				indeed = 9;
			case 'False Memory':
				indeed = 10;
			case 'Funky Genesis':
				indeed = 11;
			case 'Late Night Cafe':
				indeed = 12;
			case 'Late Night Jersey':
				indeed = 13;
			case 'Silly Little Sample Song':
				indeed = 14;
		}
		if(ClientPrefs.data.pauseMusic == 'None')
			FlxG.sound.music.volume = 0;
		else
			FlxG.sound.playMusic(Paths.music(Paths.formatToSongPath('pauseMusic/${ClientPrefs.data.pauseMusic}')));

		changedMusic = true;
		Conductor.bpm = curBPMList[indeed];
		ClientPrefs.data.pauseBPM = curBPMList[indeed];
	}

	function onChangeMenuMusic() {MusicManager.playMenuMusic(1); changedMusic = true;}
	function onChangeEditorMusic() {MusicManager.playEditorMusic(1); changedMusic = true;}

	function onChangeSoundDown()
	{
		if (!ClientPrefs.data.silentVol) FlxG.sound.play(Paths.sound('soundtray/'+ClientPrefs.data.volDown), 1);
	}

	function onChangeSoundUp()
	{
		if (!ClientPrefs.data.silentVol) FlxG.sound.play(Paths.sound('soundtray/'+ClientPrefs.data.volUp), 1);
	}

	function onChangeSoundMax()
	{
		if (!ClientPrefs.data.silentVol) FlxG.sound.play(Paths.sound('soundtray/'+ClientPrefs.data.volMax), 1);
	}

	function onChangeDJ(curSel:Int) {
		FreeplayThings.curDirectory = curSel;
		FreeplayThings.LAST_MOD = {mod_dir: FreeplayThings.getCurMod(), char_name: ClientPrefs.data.djCharacter}; // ? save selected character
	}

	function onRangeUpdateRate(){
		ghostRate.scrollSpeed = interpolate(0.1, 1000.0, (holdTime - 0.5) / 8.0, 5.0);
	}

	function onChangeCounterMethod() {
		if (timerMethod.getValue() == true) {
			var check:Float = CoolUtil.getNanoTime();
			if (check == 0) {
				CoolUtil.showPopUp("This device doesn't support this feature.", "Error");
				FlxG.sound.play(Paths.sound('cancelMenu'));
				timerMethod.setValue(false);
			}
		}
	}

	override function update(e:Float)
	{
		super.update(e);
		if (FlxG.sound.music != null)
			Conductor.songPosition = FlxG.sound.music.time;

		// Update process priority option description if selected
		#if windows
		if (curOption != null && curOption.variable == 'processPriority') {
			updateProcessPriorityDescription();
		}
		#end
	}

	#if windows
	private function updateProcessPriorityDescription():Void
	{
		var currentPriority = backend.window.Priority.getPriority();
		var currentPriorityString = backend.window.Priority.getPriorityString();
		var settingPriority = ClientPrefs.data.processPriority;

		var baseDescription = "Sets the process priority level for better performance control.\nHigher priorities give more CPU time but can affect system responsiveness.\nChanges take effect immediately.";

		// Check if actual priority differs from setting
		if (settingPriority.toLowerCase() != currentPriorityString.toLowerCase()) {
			var newDescription = baseDescription + "\n\n⚠️  Current actual priority: " + currentPriorityString + "\n(Different from setting - may have been changed externally)";
			if (curOption.description != newDescription) {
				curOption.description = newDescription;
				descText.text = newDescription;
				descText.screenCenter(Y);
				descText.y += 270;
				descBox.setPosition(descText.x - 10, descText.y - 10);
				descBox.setGraphicSize(Std.int(descText.width + 20), Std.int(descText.height + 25));
				descBox.updateHitbox();
			}
		} else {
			// Priority matches setting, use base description
			if (curOption.description != baseDescription) {
				curOption.description = baseDescription;
				descText.text = baseDescription;
				descText.screenCenter(Y);
				descText.y += 270;
				descBox.setPosition(descText.x - 10, descText.y - 10);
				descBox.setGraphicSize(Std.int(descText.width + 20), Std.int(descText.height + 25));
				descBox.updateHitbox();
			}
		}
	}
	#end

	override function destroy() {
		if (changedMusic) MusicManager.playMenuMusic(1);
		super.destroy();
	}
}
