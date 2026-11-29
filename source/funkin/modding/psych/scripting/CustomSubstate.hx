#if LUA_ALLOWED
package funkin.modding.psych.scripting;

import flixel.FlxObject;
import flixel.FlxG;
import funkin.modding.psych.scripting.FunkinLua;
import funkin.play.PlayState;
import funkin.ui.MusicBeatState;
import funkin.ui.MusicBeatSubState;
import llua.Lua.Lua_helper;

class CustomSubstate extends MusicBeatSubState
{
  public static var name:String = 'unnamed';
  public static var instance:CustomSubstate;

  #if LUA_ALLOWED
  public static function implement(funk:FunkinLua)
  {
    var lua = funk.lua;
    Lua_helper.add_callback(lua, "openCustomSubstate", openCustomSubstate);
    Lua_helper.add_callback(lua, "closeCustomSubstate", closeCustomSubstate);
    Lua_helper.add_callback(lua, "insertToCustomSubstate", insertToCustomSubstate);
  }
  #end

  public static function openCustomSubstate(name:String, ?pauseGame:Bool = false)
  {
    if (pauseGame)
    {
      FlxG.camera.followLerp = 0;
      PlayState.instance.persistentUpdate = false;
      PlayState.instance.persistentDraw = true;
      if (FlxG.sound.music != null)
      {
        FlxG.sound.music.pause();
        PlayState.instance.vocals.pause();
      }
    }
    PlayState.instance.openSubState(new CustomSubstate(name));
  }

  public static function closeCustomSubstate()
  {
    if (instance != null)
    {
      PlayState.instance.closeSubState();
      return true;
    }
    return false;
  }

  public static function insertToCustomSubstate(tag:String, ?pos:Int = -1)
  {
    if (instance != null)
    {
      var tagObject:FlxObject = cast(MusicBeatState.getVariables().get(tag), FlxObject);

      if (tagObject != null)
      {
        if (pos < 0) instance.add(tagObject);
        else
          instance.insert(pos, tagObject);
        return true;
      }
    }
    return false;
  }

  override function create()
  {
    instance = this;
    setHScript('customSubstate', instance);

    callScripts('onCustomSubstateCreate', [name]);
    super.create();
    callScripts('onCustomSubstateCreatePost', [name]);
  }

  public function new(name:String)
  {
    CustomSubstate.name = name;
    setHScript('customSubstateName', name);
    super();
    cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];
  }

  override function update(elapsed:Float)
  {
    callScripts('onCustomSubstateUpdate', [name, elapsed]);
    super.update(elapsed);
    callScripts('onCustomSubstateUpdatePost', [name, elapsed]);
  }

  override function destroy()
  {
    callScripts('onCustomSubstateDestroy', [name]);
    instance = null;
    name = 'unnamed';

    setHScript('customSubstate', null);
    setHScript('customSubstateName', name);
    super.destroy();
  }

  static function callScripts(functionName:String, args:Array<Dynamic>):Void
  {
    PlayState.instance?.psychScriptRuntime?.call(functionName, args);
  }

  static function setHScript(variable:String, value:Dynamic):Void
  {
    PlayState.instance?.psychScriptRuntime?.setHScript(variable, value);
  }
}
#end
