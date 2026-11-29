#if LUA_ALLOWED
package funkin.modding.psych.scripting;

import flixel.FlxG;
import flixel.input.FlxInput.FlxInputState;
import flixel.input.gamepad.FlxGamepadInputID;
import flixel.math.FlxMath;
import flixel.util.FlxColor;
import flixel.util.FlxSave;
import haxe.io.Path;
import funkin.PlayerSettings;
import funkin.modding.PolymodHandler;
import funkin.modding.psych.scripting.FunkinLua;
import funkin.modding.psych.scripting.LuaUtils;
import funkin.ui.MusicBeatState;
import llua.Lua;
import llua.Lua.Lua_helper;
import llua.State;
import openfl.utils.AssetType;
import openfl.utils.Assets;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

//
// Things to trivialize some dumb stuff like splitting strings on older Lua
//
class ExtraFunctions
{
  public static function implement(funk:FunkinLua)
  {
    var lua:State = funk.lua;

    // Keyboard & Gamepads
    Lua_helper.add_callback(lua, "keyboardJustPressed", function(name:String) return Reflect.getProperty(FlxG.keys.justPressed, name));
    Lua_helper.add_callback(lua, "keyboardPressed", function(name:String) return Reflect.getProperty(FlxG.keys.pressed, name));
    Lua_helper.add_callback(lua, "keyboardReleased", function(name:String) return Reflect.getProperty(FlxG.keys.justReleased, name));

    Lua_helper.add_callback(lua, "anyGamepadJustPressed", function(name:String) return FlxG.gamepads.anyJustPressed(name));
    Lua_helper.add_callback(lua, "anyGamepadPressed", function(name:String) FlxG.gamepads.anyPressed(name));
    Lua_helper.add_callback(lua, "anyGamepadReleased", function(name:String) return FlxG.gamepads.anyJustReleased(name));

    Lua_helper.add_callback(lua, "gamepadAnalogX", function(id:Int, ?leftStick:Bool = true)
    {
      var controller = FlxG.gamepads.getByID(id);
      if (controller == null) return 0.0;

      return controller.getXAxis(leftStick ? LEFT_ANALOG_STICK : RIGHT_ANALOG_STICK);
    });
    Lua_helper.add_callback(lua, "gamepadAnalogY", function(id:Int, ?leftStick:Bool = true)
    {
      var controller = FlxG.gamepads.getByID(id);
      if (controller == null) return 0.0;

      return controller.getYAxis(leftStick ? LEFT_ANALOG_STICK : RIGHT_ANALOG_STICK);
    });
    Lua_helper.add_callback(lua, "gamepadJustPressed", function(id:Int, name:String)
    {
      var controller = FlxG.gamepads.getByID(id);
      if (controller == null) return false;

      return Reflect.getProperty(controller.justPressed, name) == true;
    });
    Lua_helper.add_callback(lua, "gamepadPressed", function(id:Int, name:String)
    {
      var controller = FlxG.gamepads.getByID(id);
      if (controller == null) return false;

      return Reflect.getProperty(controller.pressed, name) == true;
    });
    Lua_helper.add_callback(lua, "gamepadReleased", function(id:Int, name:String)
    {
      var controller = FlxG.gamepads.getByID(id);
      if (controller == null) return false;

      return Reflect.getProperty(controller.justReleased, name) == true;
    });

    Lua_helper.add_callback(lua, "keyJustPressed", function(name:String = '')
    {
      name = name.toLowerCase().trim();
      var controls = PlayerSettings.player1?.controls;
      if (controls == null) return false;
      switch (name)
      {
        case 'left':
          return controls.NOTE_LEFT_P;
        case 'down':
          return controls.NOTE_DOWN_P;
        case 'up':
          return controls.NOTE_UP_P;
        case 'right':
          return controls.NOTE_RIGHT_P;
        default:
          return controls.hasAction(name) && controls.check(name, FlxInputState.JUST_PRESSED);
      }
      return false;
    });
    Lua_helper.add_callback(lua, "keyPressed", function(name:String = '')
    {
      name = name.toLowerCase().trim();
      var controls = PlayerSettings.player1?.controls;
      if (controls == null) return false;
      switch (name)
      {
        case 'left':
          return controls.NOTE_LEFT;
        case 'down':
          return controls.NOTE_DOWN;
        case 'up':
          return controls.NOTE_UP;
        case 'right':
          return controls.NOTE_RIGHT;
        default:
          return controls.hasAction(name) && controls.check(name, FlxInputState.PRESSED);
      }
      return false;
    });
    Lua_helper.add_callback(lua, "keyReleased", function(name:String = '')
    {
      name = name.toLowerCase().trim();
      var controls = PlayerSettings.player1?.controls;
      if (controls == null) return false;
      switch (name)
      {
        case 'left':
          return controls.NOTE_LEFT_R;
        case 'down':
          return controls.NOTE_DOWN_R;
        case 'up':
          return controls.NOTE_UP_R;
        case 'right':
          return controls.NOTE_RIGHT_R;
        default:
          return controls.hasAction(name) && controls.check(name, FlxInputState.JUST_RELEASED);
      }
      return false;
    });

    // Save data management
    Lua_helper.add_callback(lua, "initSaveData", function(name:String, ?folder:String = 'psychenginemods')
    {
      var variables = MusicBeatState.getVariables();
      if (!variables.exists('save_$name'))
      {
        var save:FlxSave = new FlxSave();
        // folder goes unused for flixel 5 users. @BeastlyGhost
        save.bind(name, Path.join([lime.system.System.applicationStorageDirectory, folder]));
        variables.set('save_$name', save);
        return;
      }
      FunkinLua.luaTrace('initSaveData: Save file already initialized: ' + name);
    });
    Lua_helper.add_callback(lua, "flushSaveData", function(name:String)
    {
      var variables = MusicBeatState.getVariables();
      if (variables.exists('save_$name'))
      {
        variables.get('save_$name').flush();
        return;
      }
      FunkinLua.luaTrace('flushSaveData: Save file not initialized: ' + name, false, false, FlxColor.RED);
    });
    Lua_helper.add_callback(lua, "getDataFromSave", function(name:String, field:String, ?defaultValue:Dynamic = null)
    {
      var variables = MusicBeatState.getVariables();
      if (variables.exists('save_$name'))
      {
        var saveData = variables.get('save_$name').data;
        if (Reflect.hasField(saveData, field)) return Reflect.field(saveData, field);
        else
          return defaultValue;
      }
      FunkinLua.luaTrace('getDataFromSave: Save file not initialized: ' + name, false, false, FlxColor.RED);
      return defaultValue;
    });
    Lua_helper.add_callback(lua, "setDataFromSave", function(name:String, field:String, value:Dynamic)
    {
      var variables = MusicBeatState.getVariables();
      if (variables.exists('save_$name'))
      {
        Reflect.setField(variables.get('save_$name').data, field, value);
        return;
      }
      FunkinLua.luaTrace('setDataFromSave: Save file not initialized: ' + name, false, false, FlxColor.RED);
    });
    Lua_helper.add_callback(lua, "eraseSaveData", function(name:String)
    {
      var variables = MusicBeatState.getVariables();
      if (variables.exists('save_$name'))
      {
        variables.get('save_$name').erase();
        return;
      }
      FunkinLua.luaTrace('eraseSaveData: Save file not initialized: ' + name, false, false, FlxColor.RED);
    });

    // File management
    Lua_helper.add_callback(lua, "checkFileExists", function(filename:String, ?absolute:Bool = false)
    {
      #if sys
      if (absolute) return FileSystem.exists(filename);

      var filePath = funkin.Paths.file(filename, AssetType.TEXT);
      return FileSystem.exists(filePath) || Assets.exists(filePath, AssetType.TEXT);
      #else
      if (absolute) return Assets.exists(filename, AssetType.TEXT);

      return Assets.exists(funkin.Paths.file(filename, AssetType.TEXT), AssetType.TEXT);
      #end
    });
    Lua_helper.add_callback(lua, "saveFile", function(path:String, content:String, ?absolute:Bool = false)
    {
      try
      {
        #if sys
        var savePath = path;
        #if MODS_ALLOWED
        if (!absolute) savePath = Path.join([PolymodHandler.MOD_FOLDER, path]);
        #end
        File.saveContent(savePath, content);

        return true;
        #else
        FunkinLua.luaTrace("saveFile is unavailable on this platform.", false, false, FlxColor.RED);
        return false;
        #end
      }
      catch (e:Dynamic)
      {
        FunkinLua.luaTrace("saveFile: Error trying to save " + path + ": " + e, false, false, FlxColor.RED);
      }
      return false;
    });
    Lua_helper.add_callback(lua, "deleteFile", function(path:String, ?ignoreModFolders:Bool = false, ?absolute:Bool = false)
    {
      try
      {
        #if sys
        var lePath:String = path;
        if (!absolute)
        {
          if (ignoreModFolders) lePath = Path.join([PolymodHandler.CORE_FOLDER ?? 'assets', path]);
          else lePath = funkin.Paths.file(path, AssetType.TEXT);
        }
        if (FileSystem.exists(lePath))
        {
          FileSystem.deleteFile(lePath);
          return true;
        }
        #else
        FunkinLua.luaTrace("deleteFile is unavailable on this platform.", false, false, FlxColor.RED);
        #end
      }
      catch (e:Dynamic)
      {
        FunkinLua.luaTrace("deleteFile: Error trying to delete " + path + ": " + e, false, false, FlxColor.RED);
      }
      return false;
    });
    Lua_helper.add_callback(lua, "getTextFromFile", function(path:String, ?ignoreModFolders:Bool = false)
    {
      var filePath = ignoreModFolders ? Path.join([PolymodHandler.CORE_FOLDER ?? 'assets', path]) : funkin.Paths.file(path, AssetType.TEXT);
      #if sys
      if (FileSystem.exists(filePath)) return File.getContent(filePath);
      #end
      return Assets.getText(filePath);
    });
    Lua_helper.add_callback(lua, "directoryFileList", function(folder:String)
    {
      var list:Array<String> = [];
      #if sys
      if (FileSystem.exists(folder))
      {
        for (folder in FileSystem.readDirectory(folder))
        {
          if (!list.contains(folder))
          {
            list.push(folder);
          }
        }
      }
      #end
      return list;
    });

    // String tools
    Lua_helper.add_callback(lua, "stringStartsWith", function(str:String, start:String)
    {
      return str.startsWith(start);
    });
    Lua_helper.add_callback(lua, "stringEndsWith", function(str:String, end:String)
    {
      return str.endsWith(end);
    });
    Lua_helper.add_callback(lua, "stringSplit", function(str:String, split:String)
    {
      return str.split(split);
    });
    Lua_helper.add_callback(lua, "stringTrim", function(str:String)
    {
      return str.trim();
    });

    // Randomization
    Lua_helper.add_callback(lua, "getRandomInt", function(min:Int, max:Int = FlxMath.MAX_VALUE_INT, exclude:String = '')
    {
      var excludeArray:Array<String> = exclude.split(',');
      var toExclude:Array<Int> = [];
      for (i in 0...excludeArray.length)
      {
        if (exclude == '') break;
        toExclude.push(Std.parseInt(excludeArray[i].trim()));
      }
      return FlxG.random.int(min, max, toExclude);
    });
    Lua_helper.add_callback(lua, "getRandomFloat", function(min:Float, max:Float = 1, exclude:String = '')
    {
      var excludeArray:Array<String> = exclude.split(',');
      var toExclude:Array<Float> = [];
      for (i in 0...excludeArray.length)
      {
        if (exclude == '') break;
        toExclude.push(Std.parseFloat(excludeArray[i].trim()));
      }
      return FlxG.random.float(min, max, toExclude);
    });
    Lua_helper.add_callback(lua, "getRandomBool", function(chance:Float = 50)
    {
      return FlxG.random.bool(chance);
    });
  }
}
#end
