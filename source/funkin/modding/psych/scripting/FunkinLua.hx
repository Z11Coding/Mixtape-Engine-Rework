#if LUA_ALLOWED
package funkin.modding.psych.scripting;

/*#if ARCHIPELAGO_ALLOWED
  import archipelago.APEntryState;
  #end */
import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.transition.FlxTransitionableState;
import flixel.input.gamepad.FlxGamepadInputID;
import flixel.input.keyboard.FlxKey;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxTween.FlxTweenType;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import haxe.Json;
import haxe.io.Path;
import llua.Convert;
import llua.Lua;
import llua.LuaL;
import llua.Lua.Lua_helper;
import llua.State;
import openfl.Lib;
import openfl.display.BitmapData;
import openfl.utils.Assets;
import funkin.Preferences;
import funkin.Conductor;
import funkin.assets.Paths;
import funkin.data.song.SongRegistry;
import funkin.modding.ModManager;
import funkin.modding.compat.Paths as CompatPaths;
import funkin.play.PlayState;
import funkin.play.song.Song;
import funkin.play.notes.StrumlineNote;
import funkin.ui.MusicBeatState;
import funkin.modding.psych.scripting.DebugLuaText;
import funkin.modding.psych.scripting.LuaUtils;
import funkin.modding.psych.scripting.LuaUtils.LuaTweenOptions;
import funkin.modding.psych.scripting.ModchartAnimateSprite;
import funkin.modding.psych.scripting.ModchartPerspectiveSprite;
import funkin.modding.psych.scripting.ModchartSprite;
import funkin.util.Constants;
import funkin.play.character.BaseCharacter.CharacterType;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

#if (!flash && sys)
import flixel.addons.display.FlxRuntimeShader;
#end
#if HSCRIPT_ALLOWED
import funkin.modding.psych.scripting.HScript;
#end

class FunkinLua
{
  public var lua:State = null;
  public var camTarget:FlxCamera;
  public var scriptName:String = '';
  public var modFolder:String = null;
  public var closed:Bool = false;

  var loggedUpdatePostDispatch:Bool = false;

  #if HSCRIPT_ALLOWED
  public var hscript:HScript = null;
  #end
  public var callbacks:Map<String, Dynamic> = new Map<String, Dynamic>();

  public static var customFunctions:Map<String, Dynamic> = new Map<String, Dynamic>();
  public static final runningScripts:Array<FunkinLua> = [];

  public function new(scriptName:String)
  {
    lua = LuaL.newstate();
    LuaL.openlibs(lua);

    // trace('Lua version: ' + Lua.version());
    // trace("LuaJIT version: " + Lua.versionJIT());

    // LuaL.dostring(lua, CLENSE);

    this.scriptName = scriptName.trim();
    var game:PlayState = PlayState.instance;

    #if MODS_ALLOWED
    final normalizedRoot = Path.normalize(ModManager.MOD_FOLDER).replace('\\', '/');
    final normalizedScript = Path.normalize(this.scriptName).replace('\\', '/');
    final rootPrefix = normalizedRoot.endsWith('/') ? normalizedRoot : '$normalizedRoot/';
    if (normalizedScript.startsWith(rootPrefix))
    {
      final relativePath = normalizedScript.substring(rootPrefix.length);
      final folder = relativePath.split('/')[0];
      if (ModManager.getModEngine(folder) == ModManager.ENGINE_PSYCH) this.modFolder = folder;
    }
    #end

    // Lua shit
    set('Function_StopLua', LuaUtils.Function_StopLua);
    set('Function_StopHScript', LuaUtils.Function_StopHScript);
    set('Function_StopAll', LuaUtils.Function_StopAll);
    set('Function_Stop', LuaUtils.Function_Stop);
    set('Function_Continue', LuaUtils.Function_Continue);
    set('luaDebugMode', false);
    set('luaDeprecatedWarnings', true);
    set('version', Constants.VERSION);
    set('mixtapeVersion', Constants.VERSION);
    set('modFolder', this.modFolder);

    // Screen stuff
    set('screenWidth', FlxG.width);
    set('screenHeight', FlxG.height);

    // Other settings
    set('downscroll', Preferences.downscroll);
    set('middlescroll', false);
    set('framerate', Preferences.framerate);
    set('ghostTapping', true);
    set('hideHud', false);
    set('timeBarType', 'Time Left');
    set('scoreZoom', true);
    set('cameraZoomOnBeat', Preferences.zoomCamera);
    set('flashingLights', Preferences.flashingLights);
    set('noteOffset', Preferences.globalOffset);
    set('healthBarAlpha', 1);
    set('noResetButton', false);
    set('lowQuality', false);
    set('shadersEnabled', true);
    set('modcharts', true);
    set('scriptName', scriptName);
    set('currentModDirectory', this.modFolder ?? '');

    // build target (windows, mac, linux, etc.)
    set('buildTarget', LuaUtils.getBuildTarget());

    set('mania', 0);
    set('trueMania', 4);

    //
    Lua_helper.add_callback(lua, "getRunningScripts", function()
    {
      var runningScripts:Array<String> = [];
      for (script in FunkinLua.runningScripts) runningScripts.push(script.scriptName);

      return runningScripts;
    });

    addLocalCallback("setOnScripts", function(varName:String, arg:Dynamic, ?ignoreSelf:Bool = false, ?exclusions:Array<String> = null)
    {
      if (exclusions == null) exclusions = [];
      if (ignoreSelf && !exclusions.contains(scriptName)) exclusions.push(scriptName);
      setOnScripts(varName, arg, exclusions);
    });
    addLocalCallback("setOnHScript", function(varName:String, arg:Dynamic, ?ignoreSelf:Bool = false, ?exclusions:Array<String> = null)
    {
      if (exclusions == null) exclusions = [];
      if (ignoreSelf && !exclusions.contains(scriptName)) exclusions.push(scriptName);
      if (game.psychScriptRuntime != null) game.psychScriptRuntime.setHScript(varName, arg, exclusions);
    });
    addLocalCallback("setOnLuas", function(varName:String, arg:Dynamic, ?ignoreSelf:Bool = false, ?exclusions:Array<String> = null)
    {
      if (exclusions == null) exclusions = [];
      if (ignoreSelf && !exclusions.contains(scriptName)) exclusions.push(scriptName);
      setOnScripts(varName, arg, exclusions);
    });

    addLocalCallback(
      "callOnScripts",
      function(funcName:String, ?args:Array<Dynamic> = null, ?ignoreStops = false, ?ignoreSelf:Bool = true, ?excludeScripts:Array<String> = null, ?excludeValues:Array<Dynamic> = null)
      {
        if (excludeScripts == null) excludeScripts = [];
        if (ignoreSelf && !excludeScripts.contains(scriptName)) excludeScripts.push(scriptName);
        return callOnScripts(funcName, args, ignoreStops, excludeScripts, excludeValues);
      }
    );
    addLocalCallback(
      "callOnLuas",
      function(funcName:String, ?args:Array<Dynamic> = null, ?ignoreStops = false, ?ignoreSelf:Bool = true, ?excludeScripts:Array<String> = null, ?excludeValues:Array<Dynamic> = null)
      {
        if (excludeScripts == null) excludeScripts = [];
        if (ignoreSelf && !excludeScripts.contains(scriptName)) excludeScripts.push(scriptName);
        return callOnLuas(funcName, args, ignoreStops, excludeScripts, excludeValues);
      }
    );
    addLocalCallback(
      "callOnHScript",
      function(funcName:String, ?args:Array<Dynamic> = null, ?ignoreStops = false, ?ignoreSelf:Bool = true, ?excludeScripts:Array<String> = null, ?excludeValues:Array<Dynamic> = null)
      {
        if (excludeScripts == null) excludeScripts = [];
        if (ignoreSelf && !excludeScripts.contains(scriptName)) excludeScripts.push(scriptName);
        if (game.psychScriptRuntime != null) game.psychScriptRuntime.callHScript(funcName, args);
        return LuaUtils.Function_Continue;
      }
    );

    Lua_helper.add_callback(lua, "callScript", function(luaFile:String, funcName:String, ?args:Array<Dynamic> = null)
    {
      if (args == null)
      {
        args = [];
      }

      var luaPath:String = findScript(luaFile);
      if (luaPath != null) for (luaInstance in FunkinLua.runningScripts) if (luaInstance.scriptName == luaPath) return luaInstance.call(funcName, args);

      return null;
    });
    Lua_helper.add_callback(lua, "isRunning", function(scriptFile:String)
    {
      var luaPath:String = findScript(scriptFile);
      if (luaPath != null)
      {
        for (luaInstance in FunkinLua.runningScripts) if (luaInstance.scriptName == luaPath) return true;
      }

      #if HSCRIPT_ALLOWED
      var hscriptPath:String = findScript(scriptFile, '.hx');
      if (hscriptPath != null)
      {
        if (game.psychScriptRuntime != null && game.psychScriptRuntime.hasScript(hscriptPath)) return true;
      }
      #end
      return false;
    });

    Lua_helper.add_callback(lua, "setVar", function(varName:String, value:Dynamic)
    {
      MusicBeatState.getVariables().set(varName, ReflectionFunctions.parseSingleInstance(value));
      return value;
    });
    Lua_helper.add_callback(lua, "getVar", function(varName:String)
    {
      return MusicBeatState.getVariables().get(varName);
    });

    Lua_helper.add_callback(lua, "addLuaScript", function(luaFile:String, ?ignoreAlreadyRunning:Bool = false)
    {
      var luaPath:String = findScript(luaFile);
      if (luaPath != null)
      {
        if (!ignoreAlreadyRunning) for (luaInstance in FunkinLua.runningScripts) if (luaInstance.scriptName == luaPath)
        {
          luaTrace('addLuaScript: The script "' + luaPath + '" is already running!');
          return;
        }

        if (game.psychScriptRuntime != null) game.psychScriptRuntime.addScript(luaPath);
        else
          new FunkinLua(luaPath);
        return;
      }
      luaTrace("addLuaScript: Script doesn't exist!", false, false, FlxColor.RED);
    });

    Lua_helper.add_callback(lua, "addHScript", function(scriptFile:String, ?ignoreAlreadyRunning:Bool = false)
    {
      #if HSCRIPT_ALLOWED
      var scriptPath:String = findScript(scriptFile, '.hx');
      if (scriptPath != null)
      {
        if (!ignoreAlreadyRunning && game.psychScriptRuntime != null && game.psychScriptRuntime.hasScript(scriptPath))
        {
          luaTrace('addHScript: The script "' + scriptPath + '" is already running!');
          return;
        }

        if (game.psychScriptRuntime != null) game.psychScriptRuntime.addScript(scriptPath);
        return;
      }
      luaTrace("addHScript: Script doesn't exist!", false, false, FlxColor.RED);
      #else
      luaTrace("addHScript: HScript is not supported on this platform!", false, false, FlxColor.RED);
      #end
    });

    Lua_helper.add_callback(lua, "removeLuaScript", function(luaFile:String)
    {
      var luaPath:String = findScript(luaFile);
      if (luaPath != null)
      {
        var foundAny:Bool = false;
        for (luaInstance in FunkinLua.runningScripts.copy())
        {
          if (luaInstance.scriptName == luaPath)
          {
            trace('Closing lua script $luaPath');
            if (game.psychScriptRuntime != null) game.psychScriptRuntime.removeScript(luaPath);
            else
              luaInstance.stop();
            foundAny = true;
          }
        }
        if (foundAny) return true;
      }

      luaTrace('removeLuaScript: Script $luaFile isn\'t running!', false, false, FlxColor.RED);
      return false;
    });

    Lua_helper.add_callback(lua, "removeHScript", function(scriptFile:String)
    {
      #if HSCRIPT_ALLOWED
      var scriptPath:String = findScript(scriptFile, '.hx');
      if (scriptPath != null)
      {
        var foundAny:Bool = false;
        if (game.psychScriptRuntime != null) foundAny = game.psychScriptRuntime.removeScript(scriptPath);
        if (foundAny) return true;
      }

      luaTrace('removeHScript: Script $scriptFile isn\'t running!', false, false, FlxColor.RED);
      return false;
      #else
      luaTrace("removeHScript: HScript is not supported on this platform!", false, false, FlxColor.RED);
      #end
    });

    Lua_helper.add_callback(lua, "loadSong", function(?name:String = null, ?difficultyName:String = null, ?variation:String = '')
    {
      /*#if ARCHIPELAGO_ALLOWED
        if (APInfo.inArchipelagoMode)
        {
          luaTrace('loadSong: A Script is loading a new song. Checking!', false, false, FlxColor.RED);
          APFreeplayManager.forceUnlockCheck(Song.loadedSongName, archipelago.APPlayState.currentMod);
        }
        #end */

      FlxTransitionableState.skipNextTransIn = true;
      FlxTransitionableState.skipNextTransOut = true;

      FlxG.sound.music?.stop();
      PlayState.instance.vocals?.stop();

      if (name == null || name.length < 1)
      {
        trace('  WARNING '.bold().bg_yellow() + " LoadSong: Can't call this without telling me what song to load first!");
        return;
      }
      if (difficultyName == null || difficultyName.length < 1)
      {
        trace('  WARNING '.bold().bg_yellow() + " LoadSong: No difficulty specified! Resorting to normal difficulty...");
        difficultyName = 'normal';
      }

      var targetSong:Song = SongRegistry.instance.fetchEntry(name, {
        variation: variation
      }) ?? throw 'Could not find a song with ID $name';
      var targetVariation:String = variation;
      if (!targetSong.hasDifficulty(difficultyName, variation))
      {
        targetVariation = targetSong.getFirstValidVariation(difficultyName) ?? Constants.DEFAULT_VARIATION;
      }
      funkin.ui.transition.Transition.openPlayState({
        targetSong: targetSong,
        targetDifficulty: difficultyName,
        targetVariation: targetVariation,
        practiceMode: PlayState.instance.isPracticeMode,
        cameraFollowPoint: PlayState.instance.cameraFollowPoint.getPosition(),
      }, {
        transition: LoadingScreen(None, None),
        shouldStopMusic: true,
      });
    });

    Lua_helper.add_callback(lua, "loadGraphic", function(variable:String, image:String, ?gridX:Int = 0, ?gridY:Int = 0)
    {
      var split:Array<String> = variable.split('.');
      var spr:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      var animated = gridX != 0 || gridY != 0;

      if (split.length > 1)
      {
        spr = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (spr != null && image != null && image.length > 0)
      {
        spr.loadGraphic(Paths.image(image).toFlxGraphicAsset(), animated, gridX, gridY);
      }
    });

    Lua_helper.add_callback(lua, "loadFrames", function(variable:String, image:String, spriteType:String = 'auto')
    {
      var split:Array<String> = variable.split('.');
      var spr:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        spr = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (spr != null && image != null && image.length > 0)
      {
        LuaUtils.loadFrames(spr, image, spriteType);
      }
    });

    /*Lua_helper.add_callback(lua, "loadMultipleFrames", function(variable:String, images:Array<String>)
      {
        var split:Array<String> = variable.split('.');
        var spr:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
        if (split.length > 1)
        {
          spr = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
        }

        if (spr != null && images != null && images.length > 0)
        {
          spr.frames = Paths.getMultiAtlas(images);
        }
    });*/

    // shitass stuff for epic coders like me B)  *image of obama giving himself a medal*
    Lua_helper.add_callback(lua, "getObjectOrder", function(obj:String, ?group:String = null)
    {
      var leObj:FlxBasic = LuaUtils.getObjectDirectly(obj);
      if (leObj != null)
      {
        if (group != null)
        {
          var groupOrArray:Dynamic = Reflect.getProperty(LuaUtils.getTargetInstance(), group);
          if (groupOrArray != null)
          {
            switch (Type.typeof(groupOrArray))
            {
              case TClass(Array): // Is Array
                return groupOrArray.indexOf(leObj);
              default: // Is Group
                return Reflect.getProperty(groupOrArray, 'members').indexOf(leObj); // Has to use a Reflect here because of FlxTypedSpriteGroup
            }
          }
          else
          {
            luaTrace('getObjectOrder: Group $group doesn\'t exist!', false, false, FlxColor.RED);
            return -1;
          }
        }
        var groupOrArray:Dynamic = CustomSubstate.instance != null ? CustomSubstate.instance : LuaUtils.getTargetInstance();
        return groupOrArray.members.indexOf(leObj);
      }
      luaTrace('getObjectOrder: Object $obj doesn\'t exist!', false, false, FlxColor.RED);
      return -1;
    });

    Lua_helper.add_callback(lua, "setObjectOrder", function(obj:String, position:Int, ?group:String = null)
    {
      var leObj:FlxBasic = LuaUtils.getObjectDirectly(obj);
      if (leObj != null)
      {
        if (group != null)
        {
          var groupOrArray:Dynamic = Reflect.getProperty(LuaUtils.getTargetInstance(), group);
          if (groupOrArray != null)
          {
            switch (Type.typeof(groupOrArray))
            {
              case TClass(Array): // Is Array
                groupOrArray.remove(leObj);
                groupOrArray.insert(position, leObj);
              default: // Is Group
                groupOrArray.remove(leObj, true);
                groupOrArray.insert(position, leObj);
            }
          }
          else
            luaTrace('setObjectOrder: Group $group doesn\'t exist!', false, false, FlxColor.RED);
        }
        else
        {
          var groupOrArray:Dynamic = CustomSubstate.instance != null ? CustomSubstate.instance : LuaUtils.getTargetInstance();
          groupOrArray.remove(leObj, true);
          groupOrArray.insert(position, leObj);
        }
        return;
      }
      luaTrace('setObjectOrder: Object $obj doesn\'t exist!', false, false, FlxColor.RED);
    });

    // gay ass tweens
    Lua_helper.add_callback(lua, "startTween", function(tag:String, vars:String, values:Any = null, duration:Float, ?options:Any = null)
    {
      var penisExam:Dynamic = LuaUtils.tweenPrepare(tag, vars);
      if (penisExam != null)
      {
        if (values != null)
        {
          var myOptions:LuaTweenOptions = LuaUtils.getLuaTween(options);
          if (tag != null)
          {
            var variables = MusicBeatState.getVariables();
            var originalTag:String = 'tween_' + LuaUtils.formatVariable(tag);
            variables.set(tag, FlxTween.tween(penisExam, values, duration, myOptions != null ? {
              type: myOptions.type,
              ease: myOptions.ease,
              startDelay: myOptions.startDelay,
              loopDelay: myOptions.loopDelay,

              onUpdate: function(twn:FlxTween)
              {
                if (myOptions.onUpdate != null) FunkinLua.callOnLuas(myOptions.onUpdate, [originalTag, vars]);
              },
              onStart: function(twn:FlxTween)
              {
                if (myOptions.onStart != null) FunkinLua.callOnLuas(myOptions.onStart, [originalTag, vars]);
              },
              onComplete: function(twn:FlxTween)
              {
                if (twn.type == FlxTweenType.ONESHOT || twn.type == FlxTweenType.BACKWARD) variables.remove(tag);
                if (myOptions.onComplete != null) FunkinLua.callOnLuas(myOptions.onComplete, [originalTag, vars]);
              }
            } : null));
            return tag;
          }
          else
            FlxTween.tween(penisExam, values, duration, myOptions != null ? {
              type: myOptions.type,
              ease: myOptions.ease,
              startDelay: myOptions.startDelay,
              loopDelay: myOptions.loopDelay,

              onUpdate: function(twn:FlxTween)
              {
                if (myOptions.onUpdate != null) FunkinLua.callOnLuas(myOptions.onUpdate, [null, vars]);
              },
              onStart: function(twn:FlxTween)
              {
                if (myOptions.onStart != null) FunkinLua.callOnLuas(myOptions.onStart, [null, vars]);
              },
              onComplete: function(twn:FlxTween)
              {
                if (myOptions.onComplete != null) FunkinLua.callOnLuas(myOptions.onComplete, [null, vars]);
              }
            } : null);
        }
        else
          luaTrace('startTween: No values on 2nd argument!', false, false, FlxColor.RED);
      }
      else
        luaTrace('startTween: Couldnt find object: ' + vars, false, false, FlxColor.RED);
      return null;
    });

    Lua_helper.add_callback(lua, "doTweenX", function(tag:String, vars:String, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return oldTweenFunction(tag, vars, {
        x: value
      }, duration, ease, 'doTweenX');
    });
    Lua_helper.add_callback(lua, "doTweenY", function(tag:String, vars:String, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return oldTweenFunction(tag, vars, {
        y: value
      }, duration, ease, 'doTweenY');
    });
    Lua_helper.add_callback(lua, "doTweenAngle", function(tag:String, vars:String, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return oldTweenFunction(tag, vars, {
        angle: value
      }, duration, ease, 'doTweenAngle');
    });
    Lua_helper.add_callback(lua, "doTweenAlpha", function(tag:String, vars:String, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return oldTweenFunction(tag, vars, {
        alpha: value
      }, duration, ease, 'doTweenAlpha');
    });
    Lua_helper.add_callback(lua, "doTweenZoom", function(tag:String, camera:String, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      switch (camera.toLowerCase())
      {
        case 'camgame' | 'game':
          camera = 'camGame';
        case 'camhud' | 'hud':
          camera = 'camHUD';
        case 'camother' | 'other':
          camera = 'camOther';
        default:
          var cam:FlxCamera = MusicBeatState.getVariables().get(camera);
          if (cam == null || !Std.isOfType(cam, FlxCamera)) camera = 'camGame';
      }
      return oldTweenFunction(tag, camera, {
        zoom: value
      }, duration, ease, 'doTweenZoom');
    });
    Lua_helper.add_callback(lua, "doTweenColor", function(tag:String, vars:String, targetColor:String, duration:Float, ?ease:String = 'linear')
    {
      var penisExam:Dynamic = LuaUtils.tweenPrepare(tag, vars);
      if (penisExam != null)
      {
        var curColor:FlxColor = penisExam.color;
        curColor.alphaFloat = penisExam.alpha;

        if (tag != null)
        {
          var originalTag:String = tag;
          tag = LuaUtils.formatVariable('tween_$tag');
          var variables = MusicBeatState.getVariables();
          variables.set(tag, FlxTween.color(penisExam, duration, curColor, FlxColor.fromString(targetColor), {
            ease: LuaUtils.getTweenEaseByString(ease),
            onComplete: function(twn:FlxTween)
            {
              variables.remove(tag);
              FunkinLua.callOnLuas('onTweenCompleted', [originalTag, vars]);
            }
          }));
          return tag;
        }
        else
          FlxTween.color(penisExam, duration, curColor, FlxColor.fromString(targetColor), {
            ease: LuaUtils.getTweenEaseByString(ease)
          });
      }
      else
        luaTrace('doTweenColor: Couldnt find object: ' + vars, false, false, FlxColor.RED);
      return null;
    });

    // Tween shit, but for strums
    Lua_helper.add_callback(lua, "noteTweenX", function(tag:String, note:Int, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return noteTweenFunction(tag, note, {
        x: value
      }, duration, ease);
    });
    Lua_helper.add_callback(lua, "noteTweenY", function(tag:String, note:Int, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return noteTweenFunction(tag, note, {
        y: value
      }, duration, ease);
    });
    Lua_helper.add_callback(lua, "noteTweenAngle", function(tag:String, note:Int, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return noteTweenFunction(tag, note, {
        angle: value
      }, duration, ease);
    });
    Lua_helper.add_callback(lua, "noteTweenAlpha", function(tag:String, note:Int, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return noteTweenFunction(tag, note, {
        alpha: value
      }, duration, ease);
    });
    Lua_helper.add_callback(lua, "noteTweenDirection", function(tag:String, note:Int, value:Dynamic, duration:Float, ?ease:String = 'linear')
    {
      return noteTweenFunction(tag, note, {
        direction: value
      }, duration, ease);
    });
    Lua_helper.add_callback(lua, "mouseClicked", function(?button:String = 'left')
    {
      var click:Bool = FlxG.mouse.justPressed;
      switch (button.trim().toLowerCase())
      {
        case 'middle':
          click = FlxG.mouse.justPressedMiddle;
        case 'right':
          click = FlxG.mouse.justPressedRight;
      }
      return click;
    });
    Lua_helper.add_callback(lua, "mousePressed", function(?button:String = 'left')
    {
      var press:Bool = FlxG.mouse.pressed;
      switch (button.trim().toLowerCase())
      {
        case 'middle':
          press = FlxG.mouse.pressedMiddle;
        case 'right':
          press = FlxG.mouse.pressedRight;
      }
      return press;
    });
    Lua_helper.add_callback(lua, "mouseReleased", function(?button:String = 'left')
    {
      var released:Bool = FlxG.mouse.justReleased;
      switch (button.trim().toLowerCase())
      {
        case 'middle':
          released = FlxG.mouse.justReleasedMiddle;
        case 'right':
          released = FlxG.mouse.justReleasedRight;
      }
      return released;
    });

    Lua_helper.add_callback(lua, "cancelTween", function(tag:String) LuaUtils.cancelTween(tag));

    Lua_helper.add_callback(lua, "runTimer", function(tag:String, time:Float = 1, loops:Int = 1)
    {
      LuaUtils.cancelTimer(tag);
      var variables = MusicBeatState.getVariables();

      var originalTag:String = tag;
      tag = LuaUtils.formatVariable('timer_$tag');
      variables.set(tag, new FlxTimer().start(time, function(tmr:FlxTimer)
      {
        if (tmr.finished) variables.remove(tag);
        FunkinLua.callOnLuas('onTimerCompleted', [originalTag, tmr.loops, tmr.loopsLeft]);
        // trace('Timer Completed: ' + tag);
      }, loops));
      return tag;
    });
    Lua_helper.add_callback(lua, "cancelTimer", function(tag:String) LuaUtils.cancelTimer(tag));

    // Identical functions
    Lua_helper.add_callback(lua, "FlxColor", function(color:String) return FlxColor.fromString(color));
    Lua_helper.add_callback(lua, "getColorFromName", function(color:String) return FlxColor.fromString(color));
    Lua_helper.add_callback(lua, "getColorFromString", function(color:String) return FlxColor.fromString(color));
    Lua_helper.add_callback(lua, "getColorFromHex", function(color:String) return FlxColor.fromString('#$color'));
    Lua_helper.add_callback(lua, "getColorFromRGB", function(color:Array<Int>) return FlxColor.fromRGB(color[0], color[1], color[2]));

    // precaching
    Lua_helper.add_callback(lua, "precacheImage", function(name:String, ?allowGPU:Bool = true)
    {
      Paths.image(name, allowGPU);
    });
    Lua_helper.add_callback(lua, "precacheSound", function(name:String)
    {
      Paths.sound(name);
    });
    Lua_helper.add_callback(lua, "precacheMusic", function(name:String)
    {
      Paths.music(name);
    });

    Lua_helper.add_callback(lua, "getSongPosition", function()
    {
      return Conductor.instance.songPosition;
    });

    Lua_helper.add_callback(lua, "getCameraScrollX", () -> FlxG.camera.scroll.x + FlxG.width / 2);
    Lua_helper.add_callback(lua, "getCameraScrollY", () -> FlxG.camera.scroll.y + FlxG.height / 2);
    Lua_helper.add_callback(lua, "setCameraScroll", function(x:Float, y:Float) FlxG.camera.scroll.set(x - FlxG.width / 2, y - FlxG.height / 2));
    Lua_helper.add_callback(lua, "addCameraScroll", function(?x:Float = 0, ?y:Float = 0) FlxG.camera.scroll.add(x, y));
    Lua_helper.add_callback(lua, "cameraShake", function(camera:String, intensity:Float, duration:Float)
    {
      LuaUtils.cameraFromString(camera).shake(intensity, duration);
    });

    Lua_helper.add_callback(lua, "cameraFlash", function(camera:String, color:String, duration:Float, forced:Bool)
    {
      LuaUtils.cameraFromString(camera).flash(FlxColor.fromString(color), duration, null, forced);
    });
    Lua_helper.add_callback(lua, "cameraFade", function(camera:String, color:String, duration:Float, forced:Bool, ?fadeOut:Bool = false)
    {
      LuaUtils.cameraFromString(camera).fade(FlxColor.fromString(color), duration, fadeOut, null, forced);
    });

    Lua_helper.add_callback(lua, "getMouseX", function(?camera:String = 'game')
    {
      var cam:FlxCamera = LuaUtils.cameraFromString(camera);
      return FlxG.mouse.getScreenPosition(cam).x;
    });
    Lua_helper.add_callback(lua, "getMouseY", function(?camera:String = 'game')
    {
      var cam:FlxCamera = LuaUtils.cameraFromString(camera);
      return FlxG.mouse.getScreenPosition(cam).y;
    });

    Lua_helper.add_callback(lua, "getMidpointX", function(variable:String)
    {
      var split:Array<String> = variable.split('.');
      var obj:FlxObject = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        obj = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }
      if (obj != null) return obj.getMidpoint().x;

      return 0;
    });
    Lua_helper.add_callback(lua, "getMidpointY", function(variable:String)
    {
      var split:Array<String> = variable.split('.');
      var obj:FlxObject = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        obj = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }
      if (obj != null) return obj.getMidpoint().y;

      return 0;
    });
    Lua_helper.add_callback(lua, "getGraphicMidpointX", function(variable:String)
    {
      var split:Array<String> = variable.split('.');
      var obj:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        obj = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }
      if (obj != null) return obj.getGraphicMidpoint().x;

      return 0;
    });
    Lua_helper.add_callback(lua, "getGraphicMidpointY", function(variable:String)
    {
      var split:Array<String> = variable.split('.');
      var obj:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        obj = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }
      if (obj != null) return obj.getGraphicMidpoint().y;

      return 0;
    });
    Lua_helper.add_callback(lua, "getScreenPositionX", function(variable:String, ?camera:String = 'game')
    {
      var split:Array<String> = variable.split('.');
      var obj:FlxObject = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        obj = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }
      if (obj != null) return obj.getScreenPosition(LuaUtils.cameraFromString(camera)).x;

      return 0;
    });
    Lua_helper.add_callback(lua, "getScreenPositionY", function(variable:String, ?camera:String = 'game')
    {
      var split:Array<String> = variable.split('.');
      var obj:FlxObject = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        obj = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }
      if (obj != null) return obj.getScreenPosition(LuaUtils.cameraFromString(camera)).y;

      return 0;
    });

    Lua_helper.add_callback(lua, "makeLuaSprite", function(tag:String, ?image:String = null, ?x:Float = 0, ?y:Float = 0)
    {
      tag = tag.replace('.', '');
      LuaUtils.destroyObject(tag);
      var leSprite:ModchartSprite = new ModchartSprite(x, y);
      if (image != null && image.length > 0)
      {
        leSprite.loadGraphic(Paths.image(image).toFlxGraphicAsset());
      }
      MusicBeatState.getVariables().set(tag, leSprite);
      leSprite.active = true;
    });

    Lua_helper.add_callback(lua, "makeLuaPerspectiveSprite", function(tag:String, ?image:String = null)
    {
      tag = tag.replace('.', '');
      LuaUtils.destroyObject(tag);
      var leSprite:ModchartPerspectiveSprite = new ModchartPerspectiveSprite();
      if (image != null && image.length > 0)
      {
        leSprite.sprite.loadGraphic(Paths.image(image).toFlxGraphicAsset());
      }
      MusicBeatState.getVariables().set(tag, leSprite);
      leSprite.active = true;
    });

    Lua_helper.add_callback(lua, "makeAnimatedLuaSprite", function(tag:String, ?image:String = null, ?x:Float = 0, ?y:Float = 0, ?spriteType:String = 'auto')
    {
      tag = tag.replace('.', '');
      LuaUtils.destroyObject(tag);
      var leSprite:ModchartSprite = new ModchartSprite(x, y);

      if (image != null && image.length > 0)
      {
        LuaUtils.loadFrames(leSprite, image, spriteType);
      }
      MusicBeatState.getVariables().set(tag, leSprite);
    });

    Lua_helper.add_callback(lua, "makeGraphic", function(obj:String, width:Int = 256, height:Int = 256, color:String = 'FFFFFF')
    {
      var spr:FlxSprite = LuaUtils.getObjectDirectly(obj);
      if (spr != null) spr.makeGraphic(width, height, FlxColor.fromString(color));
    });

    Lua_helper.add_callback(lua, "addAnimationByPrefix", function(obj:String, name:String, prefix:String, framerate:Float = 24, loop:Bool = true)
    {
      var obj:FlxSprite = cast LuaUtils.getObjectDirectly(obj);
      if (obj != null && obj.animation != null)
      {
        obj.animation.addByPrefix(name, prefix, framerate, loop);
        if (obj.animation.curAnim == null)
        {
          var dyn:Dynamic = cast obj;
          if (dyn.playAnim != null) dyn.playAnim(name, true);
          else
            dyn.animation.play(name, true);
        }
        return true;
      }
      return false;
    });

    Lua_helper.add_callback(lua, "addAnimation", function(obj:String, name:String, frames:Any, framerate:Float = 24, loop:Bool = true)
    {
      return LuaUtils.addAnimByIndices(obj, name, null, frames, framerate, loop);
    });

    Lua_helper.add_callback(
      lua,
      "addAnimationByIndices",
      function(obj:String, name:String, prefix:String, indices:Any, framerate:Float = 24, loop:Bool = false)
      {
        return LuaUtils.addAnimByIndices(obj, name, prefix, indices, framerate, loop);
      }
    );

    Lua_helper.add_callback(lua, "playAnim", function(obj:String, name:String, ?forced:Bool = false, ?reverse:Bool = false, ?startFrame:Int = 0)
    {
      var obj:Dynamic = LuaUtils.getObjectDirectly(obj);
      if (obj.playAnim != null)
      {
        obj.playAnim(name, forced, reverse, startFrame);
        return true;
      }
      else
      {
        if (obj.anim != null) obj.anim.play(name, forced, reverse, startFrame); // FlxAnimate
        else
          obj.animation.play(name, forced, reverse, startFrame);
        return true;
      }
      return false;
    });
    Lua_helper.add_callback(lua, "addOffset", function(obj:String, anim:String, x:Float, y:Float)
    {
      var obj:Dynamic = LuaUtils.getObjectDirectly(obj);
      if (obj != null && obj.addOffset != null)
      {
        obj.addOffset(anim, x, y);
        return true;
      }
      return false;
    });

    Lua_helper.add_callback(lua, "setScrollFactor", function(obj:String, scrollX:Float, scrollY:Float)
    {
      if (game.getLuaObject(obj) != null)
      {
        game.getLuaObject(obj).scrollFactor.set(scrollX, scrollY);
        return;
      }

      var object:FlxObject = Reflect.getProperty(LuaUtils.getTargetInstance(), obj);
      if (object != null)
      {
        object.scrollFactor.set(scrollX, scrollY);
      }
    });

    Lua_helper.add_callback(lua, "setPerspectivePositions", function(tag:String, bottomX:Float, bottomY:Float, topX:Float, topY:Float)
    {
      tag = tag.replace('.', '');
      LuaUtils.destroyObject(tag);
      var leSprite:ModchartPerspectiveSprite = MusicBeatState.getVariables().get(tag);
      if (leSprite != null) leSprite.setPositions(bottomX, bottomY, topX, topY);
      MusicBeatState.getVariables().set(tag, leSprite);
      leSprite.active = true;
    });

    Lua_helper.add_callback(lua, "setPerspectiveScrollFactors", function(tag:String, bottomX:Float, bottomY:Float, topX:Float, topY:Float)
    {
      tag = tag.replace('.', '');
      LuaUtils.destroyObject(tag);
      var leSprite:ModchartPerspectiveSprite = MusicBeatState.getVariables().get(tag);
      if (leSprite != null) leSprite.setScrollFactors(bottomX, bottomY, topX, topY);
      MusicBeatState.getVariables().set(tag, leSprite);
      leSprite.active = true;
    });

    Lua_helper.add_callback(lua, "addLuaSprite", function(tag:String, ?inFront:Bool = false)
    {
      var mySprite:FlxSprite = MusicBeatState.getVariables().get(tag);
      if (mySprite == null) return;

      if (inFront || game.currentStage == null) game.add(mySprite);
      else
      {
        final stageIndex = game.members.indexOf(game.currentStage);
        game.insert(stageIndex < 0 ? 0 : stageIndex, mySprite);
      }
    });
    Lua_helper.add_callback(lua, "setGraphicSize", function(obj:String, x:Float, y:Float = 0, updateHitbox:Bool = true)
    {
      if (game.getLuaObject(obj) != null)
      {
        var shit:FlxSprite = game.getLuaObject(obj);
        shit.setGraphicSize(x, y);
        if (updateHitbox) shit.updateHitbox();
        return;
      }

      var split:Array<String> = obj.split('.');
      var poop:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        poop = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (poop != null)
      {
        poop.setGraphicSize(x, y);
        if (updateHitbox) poop.updateHitbox();
        return;
      }
      luaTrace('setGraphicSize: Couldnt find object: ' + obj, false, false, FlxColor.RED);
    });
    Lua_helper.add_callback(lua, "scaleObject", function(obj:String, x:Float, y:Float, updateHitbox:Bool = true)
    {
      if (game.getLuaObject(obj) != null)
      {
        var shit:FlxSprite = game.getLuaObject(obj);
        shit.scale.set(x, y);
        if (updateHitbox) shit.updateHitbox();
        return;
      }

      var split:Array<String> = obj.split('.');
      var poop:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        poop = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (poop != null)
      {
        poop.scale.set(x, y);
        if (updateHitbox) poop.updateHitbox();
        return;
      }
      luaTrace('scaleObject: Couldnt find object: ' + obj, false, false, FlxColor.RED);
    });
    Lua_helper.add_callback(lua, "updateHitbox", function(obj:String)
    {
      if (game.getLuaObject(obj) != null)
      {
        var shit:FlxSprite = game.getLuaObject(obj);
        shit.updateHitbox();
        return;
      }

      var split:Array<String> = obj.split('.');
      var poop:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        poop = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (poop != null)
      {
        poop.updateHitbox();
        return;
      }
      luaTrace('updateHitbox: Couldnt find object: ' + obj, false, false, FlxColor.RED);
    });

    Lua_helper.add_callback(lua, "removeLuaSprite", function(tag:String, destroy:Bool = true, ?group:String = null)
    {
      var obj:FlxSprite = LuaUtils.getObjectDirectly(tag);
      if (obj == null || obj.destroy == null) return;

      var groupObj:Dynamic = null;
      if (group == null) groupObj = LuaUtils.getTargetInstance();
      else
        groupObj = LuaUtils.getObjectDirectly(group);

      groupObj.remove(obj, true);
      if (destroy)
      {
        MusicBeatState.getVariables().remove(tag);
        obj.destroy();
      }
    });

    Lua_helper.add_callback(lua, "luaSpriteExists", function(tag:String)
    {
      var obj:FlxSprite = MusicBeatState.getVariables().get(tag);
      return (obj != null && (Std.isOfType(obj, ModchartSprite) || Std.isOfType(obj, ModchartAnimateSprite)));
    });
    Lua_helper.add_callback(lua, "luaTextExists", function(tag:String)
    {
      var obj:FlxText = MusicBeatState.getVariables().get(tag);
      return (obj != null && Std.isOfType(obj, FlxText));
    });
    Lua_helper.add_callback(lua, "luaSoundExists", function(tag:String)
    {
      var obj:FlxSound = MusicBeatState.getVariables().get('sound_$tag');
      return (obj != null && Std.isOfType(obj, FlxSound));
    });

    Lua_helper.add_callback(lua, "setObjectCamera", function(obj:String, camera:String = 'game')
    {
      var real:FlxBasic = game.getLuaObject(obj);
      if (real != null)
      {
        real.cameras = [LuaUtils.cameraFromString(camera)];
        return true;
      }

      var split:Array<String> = obj.split('.');
      var object:FlxBasic = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        object = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (object != null)
      {
        object.cameras = [LuaUtils.cameraFromString(camera)];
        return true;
      }
      luaTrace("setObjectCamera: Object " + obj + " doesn't exist!", false, false, FlxColor.RED);
      return false;
    });
    Lua_helper.add_callback(lua, "setBlendMode", function(obj:String, blend:String = '')
    {
      var real:FlxSprite = game.getLuaObject(obj);
      if (real != null)
      {
        real.blend = LuaUtils.blendModeFromString(blend);
        return true;
      }

      var split:Array<String> = obj.split('.');
      var spr:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        spr = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (spr != null)
      {
        spr.blend = LuaUtils.blendModeFromString(blend);
        return true;
      }
      luaTrace("setBlendMode: Object " + obj + " doesn't exist!", false, false, FlxColor.RED);
      return false;
    });
    Lua_helper.add_callback(lua, "screenCenter", function(obj:String, pos:String = 'xy')
    {
      var spr:FlxObject = game.getLuaObject(obj);

      if (spr == null)
      {
        var split:Array<String> = obj.split('.');
        spr = LuaUtils.getObjectDirectly(split[0]);
        if (split.length > 1)
        {
          spr = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
        }
      }

      if (spr != null)
      {
        switch (pos.trim().toLowerCase())
        {
          case 'x':
            spr.screenCenter(X);
            return;
          case 'y':
            spr.screenCenter(Y);
            return;
          default:
            spr.screenCenter(XY);
            return;
        }
      }
      luaTrace("screenCenter: Object " + obj + " doesn't exist!", false, false, FlxColor.RED);
    });
    Lua_helper.add_callback(lua, "objectsOverlap", function(obj1:String, obj2:String)
    {
      var namesArray:Array<String> = [obj1, obj2];
      var objectsArray:Array<FlxBasic> = [];
      for (i in 0...namesArray.length)
      {
        var real:FlxBasic = game.getLuaObject(namesArray[i]);
        if (real != null) objectsArray.push(real);
        else
          objectsArray.push(Reflect.getProperty(LuaUtils.getTargetInstance(), namesArray[i]));
      }
      return (!objectsArray.contains(null) && FlxG.overlap(objectsArray[0], objectsArray[1]));
    });
    Lua_helper.add_callback(lua, "getPixelColor", function(obj:String, x:Int, y:Int)
    {
      var split:Array<String> = obj.split('.');
      var spr:FlxSprite = LuaUtils.getObjectDirectly(split[0]);
      if (split.length > 1)
      {
        spr = LuaUtils.getVarInArray(LuaUtils.getPropertyLoop(split), split[split.length - 1]);
      }

      if (spr != null) return spr.pixels.getPixel32(x, y);
      return FlxColor.BLACK;
    });

    Lua_helper.add_callback(lua, "playMusic", function(sound:String, ?volume:Float = 1, ?loop:Bool = false)
    {
      FlxG.sound.playMusic(Paths.music(sound).audio().toFlxSoundAsset(), volume, loop);
    });
    Lua_helper.add_callback(lua, "playSound", function(sound:String, ?volume:Float = 1, ?tag:String = null, ?loop:Bool = false)
    {
      if (tag != null && tag.length > 0)
      {
        var originalTag:String = tag;
        tag = LuaUtils.formatVariable('sound_$tag');
        var variables = MusicBeatState.getVariables();
        var oldSnd = variables.get(tag);
        if (oldSnd != null)
        {
          oldSnd.stop();
          oldSnd.destroy();
        }

        variables.set(tag, FlxG.sound.play(Paths.sound(sound).toFlxSoundAsset(), volume, loop, null, true, function()
        {
          if (!loop) variables.remove(tag);
          FunkinLua.callOnLuas('onSoundFinished', [originalTag]);
        }));
        return tag;
      }
      FlxG.sound.play(Paths.sound(sound).toFlxSoundAsset(), volume);
      return null;
    });
    Lua_helper.add_callback(lua, "stopSound", function(tag:String)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null) FlxG.sound.music.stop();
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var variables = MusicBeatState.getVariables();
        var snd:FlxSound = variables.get(tag);
        if (snd != null)
        {
          snd.stop();
          variables.remove(tag);
        }
      }
    });
    Lua_helper.add_callback(lua, "pauseSound", function(tag:String)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null) FlxG.sound.music.pause();
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) snd.pause();
      }
    });
    Lua_helper.add_callback(lua, "resumeSound", function(tag:String)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null) FlxG.sound.music.play();
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) snd.play();
      }
    });
    Lua_helper.add_callback(lua, "soundFadeIn", function(tag:String, duration:Float, fromValue:Float = 0, toValue:Float = 1)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null) FlxG.sound.music.fadeIn(duration, fromValue, toValue);
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) snd.fadeIn(duration, fromValue, toValue);
      }
    });
    Lua_helper.add_callback(lua, "soundFadeOut", function(tag:String, duration:Float, toValue:Float = 0)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null) FlxG.sound.music.fadeOut(duration, toValue);
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) snd.fadeOut(duration, toValue);
      }
    });
    Lua_helper.add_callback(lua, "soundFadeCancel", function(tag:String)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null && FlxG.sound.music.fadeTween != null) FlxG.sound.music.fadeTween.cancel();
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null && snd.fadeTween != null) snd.fadeTween.cancel();
      }
    });
    Lua_helper.add_callback(lua, "getSoundVolume", function(tag:String)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null) return FlxG.sound.music.volume;
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) return snd.volume;
      }
      return 0;
    });
    Lua_helper.add_callback(lua, "setSoundVolume", function(tag:String, value:Float)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null)
        {
          FlxG.sound.music.volume = value;
          return;
        }
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) snd.volume = value;
      }
    });
    Lua_helper.add_callback(lua, "getSoundTime", function(tag:String)
    {
      if (tag == null || tag.length < 1)
      {
        return FlxG.sound.music != null ? FlxG.sound.music.time : 0;
      }
      tag = LuaUtils.formatVariable('sound_$tag');
      var snd:FlxSound = MusicBeatState.getVariables().get(tag);
      return snd != null ? snd.time : 0;
    });
    Lua_helper.add_callback(lua, "setSoundTime", function(tag:String, value:Float)
    {
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null)
        {
          FlxG.sound.music.time = value;
          return;
        }
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null) snd.time = value;
      }
    });
    Lua_helper.add_callback(lua, "getSoundPitch", function(tag:String)
    {
      #if FLX_PITCH
      if (tag == null || tag.length < 1) return FlxG.sound.music != null ? FlxG.sound.music.pitch : 1;
      tag = LuaUtils.formatVariable('sound_$tag');
      var snd:FlxSound = MusicBeatState.getVariables().get(tag);
      return snd != null ? snd.pitch : 1;
      #else
      luaTrace("getSoundPitch: Sound Pitch is not supported on this platform!", false, false, FlxColor.RED);
      return 1;
      #end
    });
    Lua_helper.add_callback(lua, "setSoundPitch", function(tag:String, value:Float, ?doPause:Bool = false)
    {
      #if FLX_PITCH
      if (tag == null || tag.length < 1)
      {
        if (FlxG.sound.music != null)
        {
          var wasResumed:Bool = FlxG.sound.music.playing;
          if (doPause) FlxG.sound.music.pause();
          FlxG.sound.music.pitch = value;
          if (doPause && wasResumed) FlxG.sound.music.play();
          return;
        }
      }
      else
      {
        tag = LuaUtils.formatVariable('sound_$tag');
        var snd:FlxSound = MusicBeatState.getVariables().get(tag);
        if (snd != null)
        {
          var wasResumed:Bool = snd.playing;
          if (doPause) snd.pause();
          snd.pitch = value;
          if (doPause && wasResumed) snd.play();
        }
      }
      #else
      luaTrace("setSoundPitch: Sound Pitch is not supported on this platform!", false, false, FlxColor.RED);
      #end
    });

    // mod settings
    addLocalCallback("getModSetting", function(saveTag:String, ?modName:String = null)
    {
      #if MODS_ALLOWED
      if (modName == null)
      {
        if (this.modFolder == null)
        {
          FunkinLua.luaTrace('getModSetting: Argument #2 is null and script is not inside a packed Mod folder!', false, false, FlxColor.RED);
          return null;
        }
        modName = this.modFolder;
      }
      return LuaUtils.getModSetting(saveTag, modName);
      #else
      luaTrace("getModSetting: Mods are disabled in this build!", false, false, FlxColor.RED);
      #end
    });
    //

    Lua_helper.add_callback(lua, "debugPrint", function(text:Dynamic = '', color:String = 'WHITE')
    {
      var debugText:String = Std.string(text);
      Sys.println('[Lua debug] $debugText');
      luaTrace(debugText, true, false, FlxColor.fromString(color));
    });

    addLocalCallback("close", function()
    {
      closed = true;
      trace('Closing script $scriptName');
      return closed;
    });

    // Turns out, there IS a reason this block of code exists
    #if DISCORD_ALLOWED DiscordClient.addLuaCallbacks(lua); #end
    // #if ACHIEVEMENTS_ALLOWED Achievements.addLuaCallbacks(lua); #end
    // #if TRANSLATIONS_ALLOWED Language.addLuaCallbacks(lua); #end
    #if flxanimate FlxAnimateFunctions.implement(this); #end
    #if HSCRIPT_ALLOWED
    HScript.implement(this);
    #end
    ReflectionFunctions.implement(this);
    TextFunctions.implement(this);
    ExtraFunctions.implement(this);
    CustomSubstate.implement(this);
    ShaderFunctions.implement(this);
    DeprecatedFunctions.implement(this);
    CursorFunctions.implement(this);
    VideoFunctions.implement(this);
    PlayFieldFunctions.implement(this);
    WindowFunctions.implement(this);

    if (game != null)
    {
      addPlayStateCallbacks(game);
    }

    for (name => func in customFunctions)
    {
      if (func != null) Lua_helper.add_callback(lua, name, func);
    }

    try
    {
      final source = getScriptSource(scriptName);
      if (source == null)
      {
        luaTrace('Unable to read Lua script "$scriptName".', true, false, FlxColor.RED);
        stop();
        return;
      }

      final result:Dynamic = LuaL.dostring(lua, source);

      var resultStr:String = Lua.tostring(lua, result);
      if (resultStr != null && result != 0)
      {
        trace(resultStr);
        #if windows
        lime.app.Application.current.window.alert(resultStr, 'Error on lua script!');
        #else
        luaTrace('$scriptName\n$resultStr', true, false, FlxColor.RED);
        #end
        stop();
        return;
      }
    }
    catch (e:Dynamic)
    {
      trace(e);
      stop();
      return;
    }
    // Add Archipelago-specific functions if in Archipelago mode
    /*#if ARCHIPELAGO_ALLOWED
      addArchipelagoCallbacks();
      #end */

    trace('lua file loaded succesfully:' + scriptName);

    if (!runningScripts.contains(this)) runningScripts.push(this);
    trace('[Lua dispatch] calling onCreate for $scriptName');
    call('onCreate', []);
  }

  function addPlayStateCallbacks(game:PlayState):Void
  {
    final chart = game.currentChart;
    set('curBpm', Conductor.instance.bpm);
    set('bpm', Conductor.instance.bpm);
    set('crochet', Conductor.instance.beatLengthMs);
    set('stepCrochet', Conductor.instance.stepLengthMs);
    set('songLength', FlxG.sound.music?.length ?? 0);
    set('songName', game.currentSong.id);
    set('songPath', game.currentSong.id);
    set('loadedSongName', game.currentSong.id);
    set('loadedSongPath', game.currentSong.id);
    set('scrollSpeed', chart?.scrollSpeed ?? 1);
    set('curStage', game.currentStageId);
    set('difficulty', game.currentDifficulty);
    set('difficultyName', game.currentDifficulty);
    set('startedCountdown', false);
    set('isStoryMode', false);
    set('practice', game.isPracticeMode);
    set('botPlay', game.isBotPlayMode);
    set('health', game.health);
    set('score', game.songScore);
    set('songScore', game.songScore);
    set('curStep', Conductor.instance.currentStep);
    set('curBeat', Conductor.instance.currentBeat);
    set('songPosition', Conductor.instance.songPosition);
    set('seenCutscene', game.isInCutscene);
    set('hasVocals', (game.vocals != null));

    set('curSection', Conductor.instance.currentMeasure);
    set('curBeat', Conductor.instance.currentBeat);
    set('curStep', Conductor.instance.currentStep);
    set('curDecBeat', Conductor.instance.beatLengthMs);
    set('curDecStep', Conductor.instance.stepLengthMs);

    set('deaths', PlayState.instance.deathCounter);
    set('inGameOver', game.isPlayerDying);

    #if FLX_PITCH
    set('playbackRate', game.playbackRate);
    #else
    set('playbackRate', 1);
    #end

    set('botPlay', game.isBotPlayMode);
    set('practice', game.isPracticeMode);

    set('boyfriendName', game.currentStage?.getBoyfriend() != null ? game.currentStage?.getBoyfriend()?.characterId : chart?.characters?.player);
    set('dadName', game.currentStage?.getDad() != null ? game.currentStage?.getDad()?.characterId : chart?.characters?.opponent);
    set('gfName', game.currentStage?.getGirlfriend() != null ? game.currentStage?.getGirlfriend()?.characterId : chart?.characters?.girlfriend);

    Lua_helper.add_callback(lua, 'getHealth', function() return game.health);
    Lua_helper.add_callback(lua, 'setHealth', function(value:Float = 1) game.health = value);
    Lua_helper.add_callback(lua, 'addHealth', function(value:Float = 0) game.health += value);
    Lua_helper.add_callback(lua, "damage", function(value:Float = 0, ?lethal:Bool = true, ?causeOfDeath:String = null)
    {
      // Calculate potential new health value
      var newHealth = game.health - value;

      // Check if damage would be lethal
      if (lethal && newHealth <= 0)
      {
        // Set cause of death if provided
        if (causeOfDeath != null && causeOfDeath.trim() != "")
        {
          funkin.data.COD.setCOD(null, causeOfDeath);
        }
        else
        {
          funkin.data.COD.setCOD(null, 'Took lethal damage. (${scriptName})');
        }

        // Apply damage and trigger death
        game.health = newHealth;
        // game.doDeathCheck(true);
      }
      else if (!lethal)
      {
        // Non-lethal damage: don't let health go below a small positive value
        game.health = Math.max(newHealth, 0.001);
      }
      else
      {
        // Normal damage that could be lethal but health won't drop to 0 or below
        game.health = newHealth;
      }
    });

    Lua_helper.add_callback(lua, "addCharacterToList", function(name:String, type:String)
    {
      var charType:CharacterType = OTHER;
      switch (type.toLowerCase())
      {
        case 'dad':
          charType = DAD;
        case 'gf' | 'girlfriend':
          charType = GF;
        default:
          charType = BF;
      }
      game.currentStage.preloadCharacter(name, charType);
    });

    // others
    Lua_helper.add_callback(lua, "triggerEvent", function(name:String, ?value1:String = '', ?value2:String = '')
    {
      game.triggerEvent(name, value1, value2, Conductor.instance.songPosition);
      // trace('Triggered event: ' + name + ', ' + value1 + ', ' + value2);
      return true;
    });

    Lua_helper.add_callback(lua, "startCountdown", function()
    {
      game.startCountdown();
      return true;
    });
    Lua_helper.add_callback(lua, "endSong", function()
    {
      game.endSong();
      return true;
    });
    Lua_helper.add_callback(lua, "restartSong", function(?skipTransition:Bool = false)
    {
      game.needsReset = true;
      return true;
    });

    Lua_helper.add_callback(lua, "setCameraFollowPoint", function(x:Float, y:Float) game.cameraFollowPoint.setPosition(x, y));
    Lua_helper.add_callback(lua, "addCameraFollowPoint", function(?x:Float = 0, ?y:Float = 0)
    {
      game.cameraFollowPoint.x += x;
      game.cameraFollowPoint.y += y;
    });
    Lua_helper.add_callback(lua, "getCameraFollowX", () -> game.cameraFollowPoint.x);
    Lua_helper.add_callback(lua, "getCameraFollowY", () -> game.cameraFollowPoint.y);

    Lua_helper.add_callback(lua, "characterDance", function(character:String)
    {
      switch (character.toLowerCase())
      {
        case 'dad':
          game.currentStage?.getDad()?.dance(true);
        case 'gf' | 'girlfriend':
          if (game.currentStage?.getGirlfriend() != null) game.currentStage?.getGirlfriend()?.dance(true);
        default:
          game.currentStage?.getBoyfriend()?.dance(true);
      }
    });

    Lua_helper.add_callback(lua, 'addScore', function(value:Float = 0) game.songScore += value);
    Lua_helper.add_callback(lua, 'setScore', function(value:Float = 0) game.songScore = value);
    Lua_helper.add_callback(lua, 'getSongPosition', function() return Conductor.instance.songPosition);

    Lua_helper.add_callback(lua, "startDialogue", function(dialogueFile:String, ?music:String = null)
    {
      PlayState.instance.startConversation(dialogueFile);
      // if (music != null) FlxG.sound.play(Paths.music(music), 1, true);
      return true;
    });

    Lua_helper.add_callback(
      lua,
      "startVideo",
      function(videoFile:String, ?canSkip:Bool = true, ?forMidSong:Bool = false, ?shouldLoop:Bool = false, ?playOnLoad:Bool = true)
      {
        #if VIDEOS_ALLOWED
        var videoPath = Paths.video(videoFile);
        if (!videoPath.exists())
        {
          FunkinLua.luaTrace('startVideo: Video file not found: $videoFile', false, false, FlxColor.RED);
          return false;
        }

        var video = new VideoSprite(Assets.getPath(videoPath), forMidSong, canSkip, shouldLoop);
        game.isInCutscene = !forMidSong;
        if (!forMidSong)
        {
          video.finishCallback = function()
          {
            game.isInCutscene = false;
            if (game.isSongEnd) game.endSong(true);
            else if (game.isInCountdown) game.startCountdown();
          };
        }
        game.add(video);
        if (playOnLoad) video.play();
        return true;
        #else
        PlayState.instance.isInCutscene = true;
        new FlxTimer().start(0.1, function(tmr:FlxTimer)
        {
          PlayState.instance.isInCutscene = false;
          if (game.isSongEnd) game.endSong();
          else
            game.startCountdown();
        });
        return true;
        #end
      }
    );
  }

  // main
  public var lastCalledFunction:String = '';

  public static var lastCalledScript:FunkinLua = null;

  public static function setOnScripts(variable:String, value:Dynamic, ?exclusions:Array<String>):Void
  {
    final excluded = exclusions ?? [];
    for (script in runningScripts.copy())
    {
      if (!excluded.contains(script.scriptName)) script.set(variable, value);
    }

    final state = PlayState.instance;
    if (state != null && state.psychScriptRuntime != null) state.psychScriptRuntime.setHScript(variable, value, excluded);
  }

  public static function callOnLuas(functionName:String,
    ?args:Array<Dynamic>,
    ?ignoreStops:Bool = false,
    ?excludeScripts:Array<String>,
    ?excludeValues:Array<Dynamic>):Dynamic
  {
    final callbackArgs = args ?? [];
    final excluded = excludeScripts ?? [];
    var result:Dynamic = LuaUtils.Function_Continue;

    for (script in runningScripts.copy())
    {
      if (excluded.contains(script.scriptName)) continue;
      final scriptResult = script.call(functionName, callbackArgs);
      if (excludeValues != null && excludeValues.contains(scriptResult)) continue;
      if (scriptResult != null) result = scriptResult;
      if (!ignoreStops && isStopResult(scriptResult)) return scriptResult;
    }

    return result;
  }

  public static function callOnScripts(functionName:String,
    ?args:Array<Dynamic>,
    ?ignoreStops:Bool = false,
    ?excludeScripts:Array<String>,
    ?excludeValues:Array<Dynamic>):Dynamic
  {
    final result = callOnLuas(functionName, args, ignoreStops, excludeScripts, excludeValues);
    final state = PlayState.instance;
    if (state != null && state.psychScriptRuntime != null) state.psychScriptRuntime.callHScript(functionName, args);
    return result;
  }

  static function isStopResult(value:Dynamic):Bool
  {
    return value == LuaUtils.Function_Stop || value == LuaUtils.Function_StopLua || value == LuaUtils.Function_StopAll;
  }

  public function call(func:String, args:Array<Dynamic>):Dynamic
  {
    if (closed) return LuaUtils.Function_Continue;

    lastCalledFunction = func;
    lastCalledScript = this;
    try
    {
      if (lua == null) return LuaUtils.Function_Continue;

      Lua.getglobal(lua, func);
      var type:Int = Lua.type(lua, -1);
      if (func == 'onCreate' || (func == 'onUpdatePost' && !loggedUpdatePostDispatch))
      {
        if (func == 'onUpdatePost') loggedUpdatePostDispatch = true;
        trace('[Lua dispatch] $scriptName -> $func (${LuaUtils.typeToString(type)})');
      }

      if (type != Lua.LUA_TFUNCTION)
      {
        if (type > Lua.LUA_TNIL) luaTrace("ERROR (" + func + "): attempt to call a " + LuaUtils.typeToString(type) + " value", false, false, FlxColor.RED);

        Lua.pop(lua, 1);
        return LuaUtils.Function_Continue;
      }

      for (arg in args) Convert.toLua(lua, arg);
      var status:Int = Lua.pcall(lua, args.length, 1, 0);

      // Checks if it's not successful, then show a error.
      if (status != Lua.LUA_OK)
      {
        var error:String = getErrorMessage(status);
        Sys.println('[Lua error] $scriptName::$func: $error');
        luaTrace("ERROR (" + func + "): " + error, false, false, FlxColor.RED);
        return LuaUtils.Function_Continue;
      }

      // If successful, pass and then return the result.
      var result:Dynamic = cast Convert.fromLua(lua, -1);
      if (result == null) result = LuaUtils.Function_Continue;

      Lua.pop(lua, 1);
      if (closed) stop();
      return result;
    }
    catch (e:Dynamic)
    {
      trace(e);
    }
    return LuaUtils.Function_Continue;
  }

  public function set(variable:String, data:Dynamic)
  {
    if (lua == null)
    {
      return;
    }

    Convert.toLua(lua, data);
    Lua.setglobal(lua, variable);
  }

  public function stop()
  {
    closed = true;
    runningScripts.remove(this);

    if (lua == null)
    {
      return;
    }
    try
    {
      Lua.close(lua);
    }
    catch (e)
    {
      trace("ERROR:" + e + "\nI'm just gonna assume it's closed anyways...");
    }
    lua = null;
    #if HSCRIPT_ALLOWED
    if (hscript != null)
    {
      hscript.destroy();
      hscript = null;
    }
    #end
  }

  function oldTweenFunction(tag:String, vars:String, tweenValue:Any, duration:Float, ease:String, funcName:String)
  {
    var target:Dynamic = LuaUtils.tweenPrepare(tag, vars);
    var variables = MusicBeatState.getVariables();
    if (target != null)
    {
      if (tag != null)
      {
        var originalTag:String = tag;
        tag = LuaUtils.formatVariable('tween_$tag');
        variables.set(tag, FlxTween.tween(target, tweenValue, duration, {
          ease: LuaUtils.getTweenEaseByString(ease),
          onComplete: function(twn:FlxTween)
          {
            variables.remove(tag);
            FunkinLua.callOnLuas('onTweenCompleted', [originalTag, vars]);
          }
        }));
      }
      else
        FlxTween.tween(target, tweenValue, duration, {
          ease: LuaUtils.getTweenEaseByString(ease)
        });
      return tag;
    }
    else
      luaTrace('$funcName: Couldnt find object: $vars', false, false, FlxColor.RED);
    return null;
  }

  function noteTweenFunction(tag:String, note:Int, data:Dynamic, duration:Float, ease:String)
  {
    if (PlayState.instance == null || note < 0 || note > 7) return null;

    final playState = PlayState.instance;
    final strumline = note < 4 ? playState.opponentStrumline : playState.playerStrumline;
    if (strumline == null || strumline.strumlineNotes == null || strumline.strumlineNotes.members.length == 0) return null;
    final noteIndex = note % 4;
    if (noteIndex >= strumline.strumlineNotes.members.length) return null;
    final strumNote:StrumlineNote = strumline.strumlineNotes.members[noteIndex];
    if (strumNote == null) return null;

    if (tag != null)
    {
      var originalTag:String = tag;
      tag = LuaUtils.formatVariable('tween_$tag');
      LuaUtils.cancelTween(tag);

      var variables = MusicBeatState.getVariables();
      variables.set(tag, FlxTween.tween(strumNote, data, duration, {
        ease: LuaUtils.getTweenEaseByString(ease),
        onComplete: function(twn:FlxTween)
        {
          variables.remove(tag);
          FunkinLua.callOnLuas('onTweenCompleted', [originalTag]);
        }
      }));
      return tag;
    }
    else
      FlxTween.tween(strumNote, data, duration, {
        ease: LuaUtils.getTweenEaseByString(ease)
      });
    return null;
  }

  public static function luaTrace(text:String, ignoreCheck:Bool = false, deprecated:Bool = false, color:FlxColor = FlxColor.WHITE)
  {
    if (ignoreCheck || getBool('luaDebugMode'))
    {
      if (deprecated && !getBool('luaDeprecatedWarnings'))
      {
        return;
      }
      if (PlayState.instance != null)
      {
        PlayState.instance.addTextToDebug(text, color);
      }
      else
      {
        trace(text);
      }
    }
  }

  public static function getBool(variable:String)
  {
    if (lastCalledScript == null) return false;

    var lua:State = lastCalledScript.lua;
    if (lua == null) return false;

    var result:Dynamic = null;
    Lua.getglobal(lua, variable);
    result = Convert.fromLua(lua, -1);
    Lua.pop(lua, 1);
    return result == true || result == 'true' || result == 1;
  }

  function findScript(scriptFile:String, ext:String = '.lua')
  {
    if (!scriptFile.endsWith(ext)) scriptFile += ext;
    if (ModManager.modExists(scriptFile)) return scriptFile;

    final modDirectories:Array<String> = [];
    if (modFolder != null) modDirectories.push(modFolder);
    for (modId in ModManager.getEnabledPsychModDirectories())
    {
      if (!modDirectories.contains(modId)) modDirectories.push(modId);
    }

    for (modId in modDirectories)
    {
      final modPath = Path.join([ModManager.MOD_FOLDER, modId, scriptFile]);
      if (ModManager.modExists(modPath)) return modPath;
    }

    final path = CompatPaths.getPath(scriptFile, 'default', false);
    if (Assets.exists(path, TEXT)) return path;
    #if sys
    if (FileSystem.exists(scriptFile) && !FileSystem.isDirectory(scriptFile)) return scriptFile;
    #end
    return null;
  }

  function getScriptSource(path:String):Null<String>
  {
    if (ModManager.modExists(path)) return ModManager.modGetContent(path);

    final assetPath = CompatPaths.getPath(path, 'default', false);
    if (Assets.exists(assetPath, TEXT)) return Assets.getText(assetPath);

    #if sys
    if (FileSystem.exists(path) && !FileSystem.isDirectory(path)) return File.getContent(path);
    #end

    return path;
  }

  public function getErrorMessage(status:Int):String
  {
    var v:String = Lua.tostring(lua, -1);
    Lua.pop(lua, 1);

    if (v != null) v = v.trim();
    if (v == null || v == "")
    {
      switch (status)
      {
        case Lua.LUA_ERRRUN:
          return "Runtime Error";
        case Lua.LUA_ERRMEM:
          return "Memory Allocation Error";
        case Lua.LUA_ERRERR:
          return "Critical Error";
      }
      return "Unknown Error";
    }

    return v;
    return null;
  }

  public function addLocalCallback(name:String, myFunction:Dynamic)
  {
    callbacks.set(name, myFunction);
    Lua_helper.add_callback(lua, name, null); // just so that it gets called
  }

  #if (!flash && sys)
  public var runtimeShaders:Map<String, Array<String>> = new Map<String, Array<String>>();
  #end

  public function initLuaShader(name:String)
  {
    #if (!flash && sys)
    if (runtimeShaders.exists(name))
    {
      var shaderData:Array<String> = runtimeShaders.get(name);
      if (shaderData != null && (shaderData[0] != null || shaderData[1] != null))
      {
        luaTrace('Shader $name was already initialized!');
        return true;
      }
    }

    final assetRoot = ModManager.CORE_FOLDER ?? 'assets';
    final foldersToCheck:Array<String> = [Path.join([assetRoot, 'ui', 'shaders'])];
    final modDirectories = ModManager.getEnabledPsychModDirectories();
    if (modFolder != null)
    {
      modDirectories.remove(modFolder);
      modDirectories.insert(0, modFolder);
    }
    for (mod in modDirectories)
    {
      foldersToCheck.push(Path.join([ModManager.MOD_FOLDER, mod, 'shaders']));
    }

    for (folder in foldersToCheck)
    {
      if (FileSystem.exists(folder))
      {
        var frag:String = Path.join([folder, '$name.frag']);
        var vert:String = Path.join([folder, '$name.vert']);
        var found:Bool = false;
        if (FileSystem.exists(frag))
        {
          frag = File.getContent(frag);
          found = true;
        }
        else
          frag = null;

        if (FileSystem.exists(vert))
        {
          vert = File.getContent(vert);
          found = true;
        }
        else
          vert = null;

        if (found)
        {
          runtimeShaders.set(name, [frag, vert]);
          // trace('Found shader $name!');
          return true;
        }
      }
    }
    luaTrace('Missing shader $name .frag AND .vert files!', false, false, FlxColor.RED);
    #else
    luaTrace('This platform doesn\'t support Runtime Shaders!', false, false, FlxColor.RED);
    #end
    return false;
  }
  /*#if ARCHIPELAGO_ALLOWED
    private function addArchipelagoCallbacks():Void
    {
      // Import APScriptingSupport if available
      var APScriptingSupport = Type.resolveClass("archipelago.APScriptingSupport");
      if (APScriptingSupport == null) return;

      // Register callback for item received
      Lua_helper.add_callback(lua, "registerItemReceivedCallback", function(funcName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode)
        {
          luaTrace('registerItemReceivedCallback: Archipelago mode is not enabled!', false, false, FlxColor.RED);
          return false;
        }

        archipelago.APScriptingSupport.registerItemReceivedCallback(function(itemName:String)
        {
          call(funcName, [itemName]);
        });
        return true;
      });

      // Register callback for custom item received
      Lua_helper.add_callback(lua, "registerCustomItemReceivedCallback", function(funcName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode)
        {
          luaTrace('registerCustomItemReceivedCallback: Archipelago mode is not enabled!', false, false, FlxColor.RED);
          return false;
        }

        archipelago.APScriptingSupport.registerCustomItemReceivedCallback(function(itemName:String)
        {
          call(funcName, [itemName]);
        });
        return true;
      });

      // Register callback for item sent
      Lua_helper.add_callback(lua, "registerItemSentCallback", function(funcName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode)
        {
          luaTrace('registerItemSentCallback: Archipelago mode is not enabled!', false, false, FlxColor.RED);
          return false;
        }

        archipelago.APScriptingSupport.registerItemSentCallback(function(itemName:String)
        {
          call(funcName, [itemName]);
        });
        return true;
      });

      // Register callback for location sent
      Lua_helper.add_callback(lua, "registerLocationSentCallback", function(funcName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode)
        {
          luaTrace('registerLocationSentCallback: Archipelago mode is not enabled!', false, false, FlxColor.RED);
          return false;
        }

        archipelago.APScriptingSupport.registerLocationSentCallback(function(locationName:String, locationId:Int)
        {
          call(funcName, [locationName, locationId]);
        });
        return true;
      });

      // Send location function
      Lua_helper.add_callback(lua, "sendArchipelagoLocation", function(locationName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode)
        {
          luaTrace('sendArchipelagoLocation: Archipelago mode is not enabled!', false, false, FlxColor.RED);
          return false;
        }

        return archipelago.APScriptingSupport.sendLocation(locationName);
      });

      // Check if item exists
      Lua_helper.add_callback(lua, "hasArchipelagoItem", function(itemName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode) return false;
        return archipelago.APScriptingSupport.hasItem(itemName);
      });

      // Get item count
      Lua_helper.add_callback(lua, "getArchipelagoItemCount", function(itemName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode) return 0;
        return archipelago.APScriptingSupport.getItemCount(itemName);
      });

      // Check connection status
      Lua_helper.add_callback(lua, "isConnectedToArchipelago", function()
      {
        return archipelago.APScriptingSupport.isConnected();
      });

      // Get player name
      Lua_helper.add_callback(lua, "getArchipelagoPlayerName", function()
      {
        if (!archipelago.APInfo.inArchipelagoMode) return "";
        return archipelago.APScriptingSupport.getPlayerName();
      });

      // Get slot data field from APInfo
      Lua_helper.add_callback(lua, "getArchipelagoSlotData", function(fieldName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode) return null;
        return archipelago.APScriptingSupport.getSlotDataField(fieldName);
      });

      // Get available songs from slot data
      Lua_helper.add_callback(lua, "getArchipelagoAvailableSongs", function()
      {
        if (!archipelago.APInfo.inArchipelagoMode) return [];
        return archipelago.APScriptingSupport.getAvailableSongs();
      });

      // Get song data for a specific song
      Lua_helper.add_callback(lua, "getArchipelagoSongData", function(songName:String)
      {
        if (!archipelago.APInfo.inArchipelagoMode) return null;
        return archipelago.APScriptingSupport.getSongData(songName);
      });

      // Archipelago status variables
      set('archipelagoEnabled', archipelago.APInfo.inArchipelagoMode);
      set('connectedToArchipelago', archipelago.APScriptingSupport.isConnected());
    }
    #end */
}
#end
