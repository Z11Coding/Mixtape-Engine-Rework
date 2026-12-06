package funkin;

#if FEATURE_TOUCH_CONTROLS
import funkin.touch.ui.FunkinHitbox;
#end
#if FEATURE_MOBILE_IAP
import funkin.util.mobile.InAppPurchasesUtil;
#end
import funkin.save.Save;
import funkin.util.WindowUtil;
import funkin.util.HapticUtil.HapticsMode;
import funkin.ui.debug.FunkinDebugDisplay.DebugDisplayMode;
#if FEATURE_DISCORD_RPC
import funkin.api.discord.DiscordClient;
#end

/**
 * A core class which provides a store of user-configurable, globally relevant values.
 */
@:nullSafety
class Preferences
{
  /**
   * FPS
   * Always the refresh rate of the display on mobile, or 60 on web.
   * @default `60`
   */
  public static var framerate(get, set):Int;

  static function get_framerate():Int
  {
    #if web
    return 60;
    #elseif mobile
    var refreshRate:Int = FlxG.stage.window.displayMode.refreshRate;

    if (refreshRate < 60) refreshRate = 60;

    return refreshRate;
    #else
    return Save?.instance?.options?.framerate ?? 60;
    #end
  }

  static function set_framerate(value:Int):Int
  {
    #if web
    return 60;
    #elseif mobile
    var refreshRate:Int = FlxG.stage.window.displayMode.refreshRate;

    if (refreshRate < 60) refreshRate = 60;

    return refreshRate;
    #else
    var save:Save = Save.instance;
    save.options.framerate = value;
    Save.system.flush();

    if (!unlockedFramerate)
    {
      FlxG.updateFramerate = value;
      FlxG.drawFramerate = value;
    }

    return value;
    #end
  }

  /**
   * Whether some particularly foul language is displayed.
   * @default `true`
   */
  public static var naughtyness(get, set):Bool;

  static function get_naughtyness():Bool
  {
    #if NO_FEATURE_NAUGHTYNESS
    return false;
    #else
    return Save?.instance?.options?.naughtyness ?? true;
    #end
  }

  static function set_naughtyness(value:Bool):Bool
  {
    #if NO_FEATURE_NAUGHTYNESS
    return false;
    #else
    var save:Save = Save.instance;
    save.options.naughtyness = value;
    Save.system.flush();
    return value;
    #end
  }

  /**
   * If enabled, the strumline is at the bottom of the screen rather than the top.
   * @default `false`
   */
  public static var downscroll(get, set):Bool;

  static function get_downscroll():Bool
  {
    final defaultValue:Bool = #if FEATURE_TOUCH_CONTROLS true #else false #end;
    return Save?.instance?.options?.downscroll ?? defaultValue;
  }

  static function set_downscroll(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.downscroll = value;
    Save.system.flush();
    return value;
  }

  /**
   * If disabled, flashing lights in the main menu and other areas will be less intense.
   * @default `true`
   */
  public static var flashingLights(get, set):Bool;

  static function get_flashingLights():Bool
  {
    return Save?.instance?.options?.flashingLights ?? true;
  }

  static function set_flashingLights(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.flashingLights = value;
    Save.system.flush();
    return value;
  }

  /**
   * If disabled, the camera bump synchronized to the beat.
   * @default `false`
   */
  public static var zoomCamera(get, set):Bool;

  static function get_zoomCamera():Bool
  {
    return Save?.instance?.options?.zoomCamera ?? true;
  }

  static function set_zoomCamera(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.zoomCamera = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, an FPS and memory counter will be displayed even if this is not a debug build.
   * Always disabled on release mobile builds.
   * @default `Off`
   */
  public static var debugDisplay(get, set):DebugDisplayMode;

  static function get_debugDisplay():DebugDisplayMode
  {
    #if NO_FEATURE_DEBUG_DISPLAY
    return DebugDisplayMode.Off;
    #else
    return Save?.instance?.options?.debugDisplay ?? 'Off';
    #end
  }

  static function set_debugDisplay(value:DebugDisplayMode):DebugDisplayMode
  {
    #if NO_FEATURE_DEBUG_DISPLAY
    return DebugDisplayMode.Off;
    #else
    if (value != Save.instance.options.debugDisplay) setDebugDisplayMode(value);

    var save = Save.instance;
    save.options.debugDisplay = value;
    Save.system.flush();
    return value;
    #end
  }

  /**
   * Opacity of the debug display's background.
   * @default `50`
   */
  public static var debugDisplayBGOpacity(get, set):Int;

  static function get_debugDisplayBGOpacity():Int
  {
    return Save?.instance?.options?.debugDisplayBGOpacity ?? 50;
  }

  static function set_debugDisplayBGOpacity(value:Int):Int
  {
    setDebugDisplayBGOpacity(value / 100);

    var save:Save = Save.instance;
    save.options.debugDisplayBGOpacity = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, haptic feedback will be enabled.
   * @default `All`
   */
  public static var hapticsMode(get, set):HapticsMode;

  static function get_hapticsMode():HapticsMode
  {
    var value = Save?.instance?.options?.hapticsMode ?? 'All';

    return switch (value)
    {
      case 'None':
        HapticsMode.NONE;
      case 'Notes Only':
        HapticsMode.NOTES_ONLY;
      default:
        HapticsMode.ALL;
    };
  }

  static function set_hapticsMode(value:HapticsMode):HapticsMode
  {
    var string;

    switch (value)
    {
      case HapticsMode.NONE:
        string = 'None';
      case HapticsMode.NOTES_ONLY:
        string = 'Notes Only';
      default:
        string = 'All';
    };

    var save:Save = Save.instance;
    save.options.hapticsMode = string;
    Save.system.flush();
    return value;
  }

  /**
   * Multiplier of intensity for all the haptic feedback effects.
   * @default `2.5`
   */
  public static var hapticsIntensityMultiplier(get, set):Float;

  static function get_hapticsIntensityMultiplier():Float
  {
    return Save?.instance?.options?.hapticsIntensityMultiplier ?? 1;
  }

  static function set_hapticsIntensityMultiplier(value:Float):Float
  {
    var save:Save = Save.instance;
    save.options.hapticsIntensityMultiplier = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, the game will automatically pause when tabbing out.
   * Always enabled on mobile.
   * @default `true`
   */
  public static var autoPause(get, set):Bool;

  static function get_autoPause():Bool
  {
    #if mobile
    return false;
    #else
    return Save?.instance?.options?.autoPause ?? true;
    #end
  }

  static function set_autoPause(value:Bool):Bool
  {
    #if mobile
    return false;
    #else
    if (value != Save.instance.options.autoPause) FlxG.autoPause = value;

    var save:Save = Save.instance;
    save.options.autoPause = value;
    Save.system.flush();
    return value;
    #end
  }

  /**
   * If enabled, the game will automatically launch in fullscreen on startup.
   * @default `true`
   */
  public static var autoFullscreen(get, set):Bool;

  static function get_autoFullscreen():Bool
  {
    return Save?.instance?.options?.autoFullscreen ?? true;
  }

  static function set_autoFullscreen(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.autoFullscreen = value;
    Save.system.flush();
    return value;
  }

  /**
   * A global audio offset in milliseconds.
   * This is used to sync the audio.
   * @default `0`
   */
  public static var globalOffset(get, set):Int;

  static function get_globalOffset():Int
  {
    return Save?.instance?.options?.globalOffset ?? 0;
  }

  static function set_globalOffset(value:Int):Int
  {
    var save:Save = Save.instance;
    save.options.globalOffset = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, the game will utilize VSync (or adaptive VSync) on startup.
   * @default `OFF`
   */
  public static var vsyncMode(get, set):lime.ui.WindowVSyncMode;

  static function get_vsyncMode():lime.ui.WindowVSyncMode
  {
    #if (mobile || web)
    return lime.ui.WindowVSyncMode.OFF;
    #else
    var value = Save?.instance?.options?.vsyncMode ?? 'Off';

    return switch (value)
    {
      case 'Off':
        lime.ui.WindowVSyncMode.OFF;
      case 'On':
        lime.ui.WindowVSyncMode.ON;
      case 'Adaptive':
        lime.ui.WindowVSyncMode.ADAPTIVE;
      default:
        lime.ui.WindowVSyncMode.OFF;
    };
    #end
  }

  static function set_vsyncMode(value:lime.ui.WindowVSyncMode):lime.ui.WindowVSyncMode
  {
    #if (mobile || web)
    return lime.ui.WindowVSyncMode.OFF;
    #else
    var string;

    switch (value)
    {
      case lime.ui.WindowVSyncMode.OFF:
        string = 'Off';
      case lime.ui.WindowVSyncMode.ON:
        string = 'On';
      case lime.ui.WindowVSyncMode.ADAPTIVE:
        string = 'Adaptive';
      default:
        string = 'Off';
    };

    WindowUtil.setVSyncMode(value);

    var save:Save = Save.instance;
    save.options.vsyncMode = string;
    Save.system.flush();
    return value;
    #end
  }

  public static var unlockedFramerate(get, set):Bool;

  static function get_unlockedFramerate():Bool
  {
    #if (mobile || web)
    return false;
    #else
    return Save?.instance?.options?.unlockedFramerate ?? false;
    #end
  }

  static function set_unlockedFramerate(value:Bool):Bool
  {
    #if (mobile || web)
    return false;
    #else
    if (value != Save.instance.options.unlockedFramerate)
    {
      toggleFramerateCap(value);
    }

    var save:Save = Save.instance;
    save.options.unlockedFramerate = value;
    Save.system.flush();
    return value;
    #end
  }

  public static var enabledDiscordRPC(get, set):Bool;

  static function get_enabledDiscordRPC():Bool
  {
    return Save?.instance?.options?.enabledDiscordRPC ?? true;
  }

  static function set_enabledDiscordRPC(value:Bool):Bool
  {
    #if FEATURE_DISCORD_RPC
    toggleDiscordRPC(value);
    #end

    var save:Save = Save.instance;
    save.options.enabledDiscordRPC = value;
    Save.system.flush();
    return value;
  }

  #if FEATURE_DISCORD_RPC
  public static function toggleDiscordRPC(enable:Bool)
  {
    if (DiscordClient.instance == null) return;

    if (enable)
    {
      DiscordClient.instance.init();

      if (DiscordClient.presenceParamsCache != null)
      {
        DiscordClient.instance.setPresence(DiscordClient.presenceParamsCache);
      }
    }
    else
    {
      DiscordClient.instance.shutdown();
    }
  }
  #end

  /**
   * If >0, the game will display a semi-opaque background under the notes.
   * `0` for no background, `100` for solid black if you're freaky like that
   * @default `0`
   */
  public static var strumlineBackgroundOpacity(get, set):Int;

  static function get_strumlineBackgroundOpacity():Int
  {
    return (Save?.instance?.options?.strumlineBackgroundOpacity ?? 0);
  }

  static function set_strumlineBackgroundOpacity(value:Int):Int
  {
    var save:Save = Save.instance;
    save.options.strumlineBackgroundOpacity = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, the game will hide the mouse when taking a screenshot.
   * @default `true`
   */
  public static var shouldHideMouse(get, set):Bool;

  static function get_shouldHideMouse():Bool
  {
    return Save?.instance?.options?.screenshot?.shouldHideMouse ?? true;
  }

  static function set_shouldHideMouse(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.screenshot.shouldHideMouse = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, the game will show a preview after taking a screenshot.
   * @default `true`
   */
  public static var fancyPreview(get, set):Bool;

  static function get_fancyPreview():Bool
  {
    return Save?.instance?.options?.screenshot?.fancyPreview ?? true;
  }

  static function set_fancyPreview(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.screenshot.fancyPreview = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, the game will show the preview only after a screenshot is saved.
   * @default `true`
   */
  public static var previewOnSave(get, set):Bool;

  static function get_previewOnSave():Bool
  {
    return Save?.instance?.options?.screenshot?.previewOnSave ?? true;
  }

  static function set_previewOnSave(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.screenshot.previewOnSave = value;
    Save.system.flush();
    return value;
  }

  /**
   * Loads the user's preferences from the save data and apply them.
   */
  public static function init():Void
  {
    // Apply the autoPause setting (enables automatic pausing on focus lost).
    FlxG.autoPause = Preferences.autoPause;

    // Apply the debugDisplay setting (enables the FPS and RAM display).
    setDebugDisplayMode(Preferences.debugDisplay);
    setDebugDisplayBGOpacity(Preferences.debugDisplayBGOpacity / 100);

    toggleFramerateCap(Preferences.unlockedFramerate);

    #if mobile
    // Apply the allowScreenTimeout setting.
    lime.system.System.allowScreenTimeout = Preferences.screenTimeout;
    #end
  }

  static function toggleFramerateCap(unlocked:Bool):Void
  {
    #if !(mobile || web)
    FlxG.drawFramerate = unlocked ? 0 : framerate;
    FlxG.updateFramerate = unlocked ? 0 : framerate;
    #end
  }

  public static function setDebugDisplayMode(mode:DebugDisplayMode):Void
  {
    if (FlxG.game.contains(Main.debugDisplay)) FlxG.game.removeChild(Main.debugDisplay);

    if (mode == DebugDisplayMode.Off) return;

    Main.debugDisplay.isAdvanced = (mode == DebugDisplayMode.Advanced);

    FlxG.game.addChild(Main.debugDisplay);
  }

  static function setDebugDisplayBGOpacity(value:Float):Void
  {
    if (Main.debugDisplay == null) return;

    Main.debugDisplay.backgroundOpacity = value;
  }

  /**
   * If enabled, subtitles will appear during some songs and cutscenes.
   * @default `true`
   */
  public static var subtitles(get, set):Bool;

  static function get_subtitles():Bool
  {
    return Save?.instance?.options?.subtitles ?? true;
  }

  static function set_subtitles(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.options.subtitles = value;
    Save.system.flush();
    return value;
  }

  /**
   * Controls Scheme for the hitbox.
   * @default `4 Lanes`
   */
  public static var controlsScheme(get, set):String;

  static function get_controlsScheme():String
  {
    return Save?.instance?.options?.controlsScheme ?? "Arrows";
  }

  static function set_controlsScheme(value:String):String
  {
    var save:Save = Save.instance;
    save.options.controlsScheme = value;
    Save.system.flush();
    return value;
  }

  #if mobile
  /**
   * If enabled, device will be able to sleep on its own.
   * @default `false`
   */
  public static var screenTimeout(get, set):Bool;

  static function get_screenTimeout():Bool
  {
    return Save?.instance?.mobileOptions?.screenTimeout ?? false;
  }

  static function set_screenTimeout(value:Bool):Bool
  {
    if (value != Save.instance.mobileOptions.screenTimeout) lime.system.System.allowScreenTimeout = value;

    var save:Save = Save.instance;
    save.mobileOptions.screenTimeout = value;
    Save.system.flush();
    return value;
  }
  #end

  #if FEATURE_MOBILE_IAP
  /**
   * If bought, the game will not show any ads.
   * @default `false`
   */
  @:unreflective
  public static var noAds(get, set):Bool;

  @:unreflective
  static function get_noAds():Bool
  {
    if (InAppPurchasesUtil.hasInitialized) noAds = InAppPurchasesUtil.isPurchased(InAppPurchasesUtil.UPGRADE_PRODUCT_ID);
    var returnedValue = Save?.instance?.mobileOptions?.noAds ?? false;
    return returnedValue;
  }

  @:unreflective
  static function set_noAds(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.mobileOptions.noAds = value;
    Save.system.flush();
    return value;
  }
  #end

  //-- GAMEPLAY MODIFIERS --//

  /**
   * The manual scroll speed/multiplier of every song
   * @default `1.0`
   */
  public static var scrollspeed(get, set):Float;

  static function get_scrollspeed():Float
  {
    final defaultValue:Float = 1.0;
    return Save?.instance?.gameplayMods?.scrollspeed ?? defaultValue;
  }

  static function set_scrollspeed(value:Float):Float
  {
    var save:Save = Save.instance;
    save.gameplayMods.scrollspeed = value;
    Save.system.flush();
    return value;
  }

  /**
   * The method of applying the manual scroll to apply to the scroll speed
   * Constant: sets the scroll speed, and disables all speed changes if there are any
   * Multiplicative: multiplies the scroll factor by the set scroll speed. (This includes scroll speed change events!)
   * @default `multiplicative`
   */
  public static var scrolltype(get, set):String;

  static function get_scrolltype():String
  {
    final defaultValue:String = 'multiplicative';
    return Save?.instance?.gameplayMods?.scrolltype ?? defaultValue;
  }

  static function set_scrolltype(value:String):String
  {
    var save:Save = Save.instance;
    save.gameplayMods.scrolltype = value;
    Save.system.flush();
    return value;
  }

  /**
   * Sets the speed of the song
   * @default `1.0`
   */
  public static var songspeed(get, set):Float;

  static function get_songspeed():Float
  {
    final defaultValue:Float = 1.0;
    return Save?.instance?.gameplayMods?.songspeed ?? defaultValue;
  }

  static function set_songspeed(value:Float):Float
  {
    var save:Save = Save.instance;
    save.gameplayMods.songspeed = value;
    Save.system.flush();
    return value;
  }

  /**
   * "Randomly" changes the song speed
   * (Overrides set song speed!)
   * @default `false`
   */
  public static var randomspeedchange(get, set):Bool;

  static function get_randomspeedchange():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.randomspeedchange ?? defaultValue;
  }

  static function set_randomspeedchange(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.randomspeedchange = value;
    Save.system.flush();
    return value;
  }

  /**
   * Multiplies the amount of Health Gain you get per note hit
   *
   * @default `1.0`
   */
  public static var healthgain(get, set):Float;

  static function get_healthgain():Float
  {
    final defaultValue:Float = 1.0;
    return Save?.instance?.gameplayMods?.healthgain ?? defaultValue;
  }

  static function set_healthgain(value:Float):Float
  {
    var save:Save = Save.instance;
    save.gameplayMods.healthgain = value;
    Save.system.flush();
    return value;
  }

  /**
   * Multiplies the amount of Health Loss you get per note missed
   * @default `1.0`
   */
  public static var healthloss(get, set):Float;

  static function get_healthloss():Float
  {
    final defaultValue:Float = 1.0;
    return Save?.instance?.gameplayMods?.healthloss ?? defaultValue;
  }

  static function set_healthloss(value:Float):Float
  {
    var save:Save = Save.instance;
    save.gameplayMods.healthloss = value;
    Save.system.flush();
    return value;
  }

  /**
   * Modifies the way the chart is loaded
   * @default `normal`
   */
  public static var chartModifier(get, set):String;

  static function get_chartModifier():String
  {
    final defaultValue:String = 'normal';
    return Save?.instance?.gameplayMods?.chartModifier ?? defaultValue;
  }

  static function set_chartModifier(value:String):String
  {
    var save:Save = Save.instance;
    save.gameplayMods.chartModifier = value;
    Save.system.flush();
    return value;
  }

  /**
   * The amount of keys to change the chart to
   * @default `3`
   */
  public static var convertMania(get, set):Int;

  static function get_convertMania():Int
  {
    final defaultValue:Int = 3;
    return Save?.instance?.gameplayMods?.convertMania ?? defaultValue;
  }

  static function set_convertMania(value:Int):Int
  {
    var save:Save = Save.instance;
    save.gameplayMods.convertMania = value;
    Save.system.flush();
    return value;
  }

  /**
   * Miss a note? Game Over!
   * @default `false`
   */
  public static var instakill(get, set):Bool;

  static function get_instakill():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.instakill ?? defaultValue;
  }

  static function set_instakill(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.instakill = value;
    Save.system.flush();
    return value;
  }

  /**
   * Anything lower then the set accuracy, and it's back to the start with you.
   * @default `off`
   */
  public static var accuracyMode(get, set):String;

  static function get_accuracyMode():String
  {
    final defaultValue:String = "off";
    return Save?.instance?.gameplayMods?.accuracyMode ?? defaultValue;
  }

  static function set_accuracyMode(value:String):String
  {
    var save:Save = Save.instance;
    save.gameplayMods.accuracyMode = value;
    Save.system.flush();
    return value;
  }

  /**
   * Need to get past that one part? Practice up, then!
   * @default `false`
   */
  public static var practice(get, set):Bool;

  static function get_practice():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.practice ?? defaultValue;
  }

  static function set_practice(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.practice = value;
    Save.system.flush();
    return value;
  }

  /**
   * Wanna break from the game? Click here to enable boyplay-full gameplay!
   * @default `false`
   */
  public static var botplay(get, set):Bool;

  static function get_botplay():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.botplay ?? defaultValue;
  }

  static function set_botplay(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.botplay = value;
    Save.system.flush();
    return value;
  }

  /**
   * Recording a video, but don't feel like embarrasing youself? No problem! We won't tell ;)
   * @default `false`
   */
  public static var showcase(get, set):Bool;

  static function get_showcase():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.showcase ?? defaultValue;
  }

  static function set_showcase(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.showcase = value;
    Save.system.flush();
    return value;
  }

  /**
   * Wanna switch things up? Play as girlfriend instead!
   * @default `false`
   */
  public static var gfMode(get, set):Bool;

  static function get_gfMode():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.gfMode ?? defaultValue;
  }

  static function set_gfMode(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.gfMode = value;
    Save.system.flush();
    return value;
  }

  /**
   * Wanna switch things up? Play as girlfriend instead!
   * @default `false`
   */
  public static var opponentplay(get, set):Bool;

  static function get_opponentplay():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.opponentplay ?? defaultValue;
  }

  static function set_opponentplay(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.opponentplay = value;
    Save.system.flush();
    return value;
  }

  /**
   * Want a real challenge? Fight the opponent RoFNF style!
   * @default `false`
   */
  public static var mixMode(get, set):Bool;

  static function get_mixMode():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.mixMode ?? defaultValue;
  }

  static function set_mixMode(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.mixMode = value;
    Save.system.flush();
    return value;
  }

  /**
   * Want a real challenge? Fight the opponent RoFNF style!
   * @default `5`
   */
  public static var oppDifficulty(get, set):Int;

  static function get_oppDifficulty():Int
  {
    final defaultValue:Int = 5;
    return Save?.instance?.gameplayMods?.oppDifficulty ?? defaultValue;
  }

  static function set_oppDifficulty(value:Int):Int
  {
    var save:Save = Save.instance;
    save.gameplayMods.oppDifficulty = value;
    Save.system.flush();
    return value;
  }

  /**
   * If enabled, the song will loop endlessly
   * @default `false`
   */
  public static var loopMode(get, set):Bool;

  static function get_loopMode():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.loopMode ?? defaultValue;
  }

  static function set_loopMode(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.loopMode = value;
    Save.system.flush();
    return value;
  }

  /**
   * Want to test your endurence? Well do I have the mode for you!
   * @default `false`
   */
  public static var loopModeC(get, set):Bool;

  static function get_loopModeC():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.loopModeC ?? defaultValue;
  }

  static function set_loopModeC(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.loopModeC = value;
    Save.system.flush();
    return value;
  }

  /**
   * Modifies the factor of the Challenge Loop Mode speed up
   * @default `1.05`
   */
  public static var loopPlayMult(get, set):Float;

  static function get_loopPlayMult():Float
  {
    final defaultValue:Float = 1.05;
    return Save?.instance?.gameplayMods?.loopPlayMult ?? defaultValue;
  }

  static function set_loopPlayMult(value:Float):Float
  {
    var save:Save = Save.instance;
    save.gameplayMods.loopPlayMult = value;
    Save.system.flush();
    return value;
  }

  /**
   * One side not enough for you? Why not both!
   * @default `false`
   */
  public static var bothMode(get, set):Bool;

  static function get_bothMode():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.bothMode ?? defaultValue;
  }

  static function set_bothMode(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.bothMode = value;
    Save.system.flush();
    return value;
  }

  /**
   * Wanna focus up on playing? No problem!
   * @default `false`
   */
  public static var maniaMode(get, set):Bool;

  static function get_maniaMode():Bool
  {
    final defaultValue:Bool = false;
    return Save?.instance?.gameplayMods?.maniaMode ?? defaultValue;
  }

  static function set_maniaMode(value:Bool):Bool
  {
    var save:Save = Save.instance;
    save.gameplayMods.maniaMode = value;
    Save.system.flush();
    return value;
  }
}
