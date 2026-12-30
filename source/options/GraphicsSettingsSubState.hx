package options;

import lime.ui.WindowVSyncMode;
import objects.Character;

class GraphicsSettingsSubState extends BaseOptionsMenu
{
	var antialiasingOption:Int;
	var boyfriend:Character = null;
	var fpsOption:Option;
	var perfOpt:Option;
	var syncOption:Option;
	public function new()
	{
		title = Language.getPhrase('graphics_menu', 'Graphics Settings');
		rpcTitle = 'Graphics Settings Menu'; //for Discord Rich Presence

		boyfriend = new Character(840, 170, 'bf', true);
		boyfriend.setGraphicSize(Std.int(boyfriend.width * 0.75));
		boyfriend.updateHitbox();
		boyfriend.dance();
		boyfriend.animation.finishCallback = function (name:String) boyfriend.dance();
		boyfriend.visible = false;

		//I'd suggest using "Low Quality" as an example for making your own option since it is the simplest here
		var option:Option = new Option('Low Quality', //Name
			'If checked, disables some background details,\ndecreases loading times and improves performance.', //Description
			'lowQuality', //Save data variable name
			BOOL); //Variable type
		addOption(option);

		var option:Option = new Option('Trash Mode', //Name
			'If checked, compresses graphics during gameplay for better performance\non older PCs. Only affects PlayState.', //Description
			'trashMode', //Save data variable name
			BOOL); //Variable type
		option.onChange = onChangeTrashMode; //Clear graphics when toggled
		addOption(option);

		var option:Option = new Option('144p Mode', //Name
			'If checked, Sets the video to', //Description
			'ultratrashMode', //Save data variable name
			BOOL); //Variable type
		option.onChange = onChangeTrashMode; //Clear graphics when toggled
		addOption(option);

		option = new Option('Wide Screen Mode',
			'If checked, The game will stetch to fill your whole screen. (WARNING: Can result in bad visuals & break some mods that resizes the game/cameras)',
			'wideScreen', BOOL);
		option.onChange = () -> {
			MobileScaleMode.enabled = ClientPrefs.data.wideScreen;
			FlxG.scaleMode = new MobileScaleMode();
		}
		addOption(option);

		var option:Option = new Option('Anti-Aliasing',
			'If unchecked, disables anti-aliasing, increases performance\nat the cost of sharper visuals.',
			'antialiasing',
			BOOL);
		option.onChange = onChangeAntiAliasing; //Changing onChange is only needed if you want to make a special interaction after it changes the value
		addOption(option);
		antialiasingOption = optionsArray.length-1;

		var option:Option = new Option('Game Smoothing',
			'Set the smoothing of the game\'s graphics\n(This setting is overridden by pixel stages)',
			'gameQuality',
			STRING,
			['LOW', 'MEDIUM', 'HIGH', 'BEST']);
		option.onChange = function() FlxG.game.stage.quality = ClientPrefs.getQuality(); //Changing onChange is only needed if you want to make a special interaction after it changes the value
		addOption(option);

		var option:Option = new Option('Shaders', //Name
			"If unchecked, disables shaders.\nIt's used for some visual effects, and also CPU intensive for weaker PCs.", //Description
			'shaders',
			BOOL);
		addOption(option);

		#if !html5
    #if desktop
    // different res cant really be done on browser lol
    final option:Option = new Option('Resolution: ',
		"What resolution do you want the game to run in?",
		'resolution',
		STRING,
      // 9p,     18p,    36p, 	   72p,       120p,      144p,      270p       360p,      540p,      720p,       1080p (HD),  1440p (FHD),  2160p (UHD, 4K) yeah i went a bit too far with these
      [
        '16x9',
        '32x18',
        '64x36',
        '128x72',
        '214x120',
        '256x144',
        '480x270',
        '640x360',
        '960x540',
        '1280x720',
        '1920x1080',
        '2560x1440',
        '3840x2160'
      ]);
    addOption(option);
    option.onChange = onChangeResolution;
    #end

		#if sys
		var option:Option = new Option('VSync',
			'If checked, it enables VSync, fixing any screen tearing\nat the cost of capping the FPS to screen refresh rate.',
			'vsync',
			BOOL);
		option.onChange = onChangeVSync;
		addOption(option);
		syncOption = option;
		#end

		//Apparently other framerates isn't correctly supported on Browser? Probably it has some V-Sync shit enabled by default, idk
		var option:Option = new Option('Framerate',
			"Pretty self explanatory, isn't it?",
			'framerate',
			INT);
		addOption(option);

		final refreshRate:Int = FlxG.stage.application.window.displayMode.refreshRate;
		option.minValue = 1;
		option.maxValue = 1000;
		option.defaultValue = Std.int(FlxMath.bound(refreshRate, option.minValue, option.maxValue));
		option.displayFormat = '%v FPS';
		option.onChange = onChangeFramerate;
		fpsOption = option;

		var option:Option = new Option('Max FPS', //Name
			"If checked, the FPS limit will be set to 1000.\nThis setting makes the input timing more accurate, but in cost of minor graphical issues.", //Description
			'unlockFramerate',
			BOOL);
		option.onChange = onChangeFramerate;
		addOption(option);

		var option:Option = new Option('FPS Rework',
			"If checked, this works around the game becoming \"slow\" and \"smooth\" when the current FPS is lower than the FPS cap.",
			'fpsRework',
			BOOL);
		addOption(option);
		#end

		var option:Option = new Option('Performance Counter', 'Toggle through the options for your performance counter', 'performanceCounter', STRING,
			['hide', 'fps', 'fps-mem', 'fps-mem-peak', 'base', 'base-adv']);
		addOption(option);
		option.onChange = function()
		{
			onChangePerformanceCounter();
			switch (ClientPrefs.data.performanceCounter)
			{
				case 'hide':
					{
						option.text = 'Hide FPS';
					}
				case 'fps':
					{
						option.text = 'FPS Only';
					}
				case 'fps-mem':
					{
						option.text = 'FPS With Memory';
						@:privateAccess
						{
							for (i in 0...option.text.length)
							{
								if (option.child.members[i] != null)
								{
									if (i >= 7)
									{
										option.child.members[i].y += 40;
										option.child.members[i].x -= 280;
									}
									else
										option.child.members[i].y -= 15;
								}
							}
						}
					}
				case 'fps-mem-peak':
					{
						option.text = 'FPS With Memory Peak';
						@:privateAccess
						{
							for (i in 0...option.text.length)
							{
								if (option.child.members[i] != null)
								{
									if (i >= 7)
									{
										option.child.members[i].y += 40;
										option.child.members[i].x -= 360;
									}
									else
										option.child.members[i].y -= 15;
								}
							}
						}
					}
				case 'base':
				{
					option.text = 'Base';
				}
				case 'base-adv':
				{
					option.text = 'Base Adv.';
				}
			}
		};

		perfOpt = option;

		var option:Option = new Option('Background Opacity: ',
			"The opacity of the FPS background (ONLY EFFECTS BASE GAME FPS DISPLAY!)",
			'performanceBackground',
			PERCENT);
		addOption(option);
		option.defaultValue = 0.3;
		option.onChange = function() {
			if (Main.debugDisplay != null && (ClientPrefs.data.performanceCounter == 'base' || ClientPrefs.data.performanceCounter == 'base-adv'))
				Main.debugDisplay.backgroundOpacity = ClientPrefs.data.performanceBackground;
		};

		super();
		insert(1, boyfriend);
	}

	function onChangeAntiAliasing()
	{
		for (sprite in members)
		{
			var sprite:FlxSprite = cast sprite;
			if(sprite != null && (sprite is FlxSprite) && !(sprite is FlxText)) {
				sprite.antialiasing = ClientPrefs.data.antialiasing;
			}
		}
	}

	function onChangeFramerate()
	{
		if (ClientPrefs.data.unlockFramerate) {
			FlxG.updateFramerate = 1000;
			FlxG.drawFramerate = 1000;
			return;
		}

		fpsOption.scrollSpeed = interpolate(30, 1000, (holdTime - 0.5) / 5, 3);
		if(ClientPrefs.data.framerate > FlxG.drawFramerate)
		{
			if (ClientPrefs.data.fpsRework)
				FlxG.stage.window.frameRate = ClientPrefs.data.framerate;
			else
			{
				FlxG.updateFramerate = ClientPrefs.data.framerate;
				FlxG.drawFramerate = ClientPrefs.data.framerate;
			}
		}
		else
		{
			if (ClientPrefs.data.fpsRework)
				FlxG.stage.window.frameRate = ClientPrefs.data.framerate;
			else
			{
				FlxG.drawFramerate = ClientPrefs.data.framerate;
				FlxG.updateFramerate = ClientPrefs.data.framerate;
			}
		}

		if (ClientPrefs.data.framerate == 30)
			Achievements.unlock('fps');
		if (ClientPrefs.data.framerate == 1)
			Achievements.unlock('potatogaming');
	}

	function onChangePerformanceCounter()
	{
		if (Main.fpsVar != null)
		{
			Main.fpsVar.visible = true;
			switch (ClientPrefs.data.performanceCounter)
			{
				case 'hide':
					Main.fpsVar.visible = false;
				case 'base':
					Main.fpsVar.visible = false;
				case 'base-adv':
					Main.fpsVar.visible = false;
			}
			Main.fpsVar.forceUpdateText = true;
		}

		if (Main.debugDisplay != null)
		{
			switch (ClientPrefs.data.performanceCounter)
			{
				case 'hide':
					Main.debugDisplay.visible = false;
				case 'fps':
					Main.debugDisplay.visible = false;
				case 'fps-mem':
					Main.debugDisplay.visible = false;
				case 'fps-mem-peak':
					Main.debugDisplay.visible = false;
				case 'base':
					Main.debugDisplay.visible = true;
					Main.debugDisplay.isAdvanced = false;
				case 'base-adv':
					Main.debugDisplay.visible = true;
					Main.debugDisplay.isAdvanced = true;
			}
		}
	}

	function onChangeTrashMode()
	{
		// Clear all cached graphics when trash mode is toggled
		// This ensures that the compression setting takes effect immediately
		// if (AprilFools.allowAF) ClientPrefs.data.ultratrashMode = true; //Can't turn it off during april fools :)
		ClientPrefs.data.ogultratrashMode = false; // Until we fix this, NO.
		for (effect in MusicBeatState.effectArray) {
			if (!ClientPrefs.data.ultratrashMode && effect != null) {
				effect.removeFilter(FlxG.sound.music);
				effect.clearEffects(true);
				remove(effect);
				effect.destroy();
			}
		}
		Paths.nukeMemory();
		trace('Graphics cleared due to Trash Mode toggle. New setting: ${ClientPrefs.data.trashMode}');
		MusicBeatState.resetState();
	}

	function onChangeResolution()
  {
    #if desktop
    final resolutionValue = cast(ClientPrefs.data.resolution, String); // Assuming 'clientprefs.resolution' holds the selected resolution

    if (resolutionValue != null)
    {
      final parts = resolutionValue.split('x');

      if (parts.length == 2)
      {
        var width = Std.parseInt(parts[0]);
        var height = Std.parseInt(parts[1]);

        if (width != null && height != null)
        {
          CoolUtil.resetResScale(width, height);
          FlxG.resizeGame(width, height);
          lime.app.Application.current.window.width = width;
          lime.app.Application.current.window.height = height;
        }
      }
    }
    #end
  }

	#if sys
	function onChangeVSync()
	{
		// #if linux
		var file:String = StorageUtil.rootDir + "vsync.txt";
		if(FileSystem.exists(file))
			FileSystem.deleteFile(file);
		File.saveContent(file, Std.string(ClientPrefs.data.vsync));
		// #else
		FlxG.stage.application.window.setVSyncMode(syncOption.getValue() == true ? WindowVSyncMode.ON : WindowVSyncMode.OFF);
		// #end
	}
	#end

	override function changeSelection(change:Int = 0)
	{
		super.changeSelection(change);
		boyfriend.visible = (antialiasingOption == curSelected || antialiasingOption+1 == curSelected);
	}

	override function update(e:Float) {
		super.update(e);
		if (perfOpt != null && (ClientPrefs.data.performanceCounter == 'hide' || ClientPrefs.data.performanceCounter == 'fps' || ClientPrefs.data.performanceCounter == 'fps-mem' || ClientPrefs.data.performanceCounter == 'fps-mem-peak'))
			perfOpt.onChange();
	}
}
