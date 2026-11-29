package funkin.modding.psych.scripting;

import funkin.util.platform.NativeAPI;
import funkin.util.platform.NativeAPI.MessageBoxIcon;
import funkin.util.platform.WindowUtil;
import llua.Lua.Lua_helper;

class WindowFunctions
{
  public static function implement(funk:FunkinLua)
  {
    var lua = funk.lua;

    #if windows
    var window = lime.app.Application.current.window;
    var initialX:Int = window.x;
    var initialY:Int = window.y;
    var initialWidth:Int = window.width;
    var initialHeight:Int = window.height;
    var initialOpacity:Float = window.opacity;
    var initialTitle:String = window.title;
    var baseTitle:String = initialTitle;
    var titlePrefix:String = '';
    var titleSuffix:String = '';

    function updateTitle():Void
    {
      WindowUtil.setWindowTitle(titlePrefix + baseTitle + titleSuffix);
    }

    function reportUnsupported(name:String):Void
    {
      FlxG.log.warn('$name is not supported by the current Windows platform helpers.');
    }

    Lua_helper.add_callback(lua, "setWindowOppacity", function(num:Float)
    {
      window.opacity = num;
    });

    Lua_helper.add_callback(lua, "setWallpaper", function(path:String)
    {
      reportUnsupported('setWallpaper');
    });

    Lua_helper.add_callback(lua, "hideTaskbar", function()
    {
      reportUnsupported('hideTaskbar');
    });

    Lua_helper.add_callback(lua, "restoreTaskbar", function()
    {
      reportUnsupported('restoreTaskbar');
    });

    Lua_helper.add_callback(lua, "hideWindows", function()
    {
      reportUnsupported('hideWindows');
    });

    Lua_helper.add_callback(lua, "restoreWindows", function()
    {
      reportUnsupported('restoreWindows');
    });

    Lua_helper.add_callback(lua, "resetTransparency", function()
    {
      reportUnsupported('resetTransparency');
    });

    Lua_helper.add_callback(lua, "windowX", function()
    {
      return window.x;
    });

    Lua_helper.add_callback(lua, "windowY", function()
    {
      return window.y;
    });

    Lua_helper.add_callback(lua, "windowWidth", function()
    {
      return window.width;
    });

    Lua_helper.add_callback(lua, "windowHeight", function()
    {
      return window.height;
    });

    Lua_helper.add_callback(lua, "windowTitle", function()
    {
      return window.title;
    });

    Lua_helper.add_callback(lua, "windowReset", function()
    {
      window.x = initialX;
      window.y = initialY;
      window.resize(initialWidth, initialHeight);
      window.opacity = initialOpacity;
      baseTitle = initialTitle;
      titlePrefix = '';
      titleSuffix = '';
      updateTitle();
    });

    Lua_helper.add_callback(lua, "windowSetPos", function(x:Int, y:Int)
    {
      window.x = x;
      window.y = y;
    });

    Lua_helper.add_callback(lua, "windowSetSize", function(width:Int, height:Int)
    {
      window.resize(width, height);
    });

    Lua_helper.add_callback(lua, "windowPopup", function(message:String, title:String)
    {
      NativeAPI.showMessageBox(title, message, MessageBoxIcon.MSG_INFORMATION);
    });

    Lua_helper.add_callback(lua, "setWindowTitle", function(title:String)
    {
      baseTitle = title;
      updateTitle();
    });

    Lua_helper.add_callback(lua, "setWindowPrefix", function(title:String)
    {
      titlePrefix = title;
      updateTitle();
    });

    Lua_helper.add_callback(lua, "setWindowSuffix", function(title:String)
    {
      titleSuffix = title;
      updateTitle();
    });

    Lua_helper.add_callback(lua, "setWindowDarkMode", function(enabled:Bool)
    {
      NativeAPI.setDarkMode(window.title, enabled);
    });

    Lua_helper.add_callback(lua, "getTotalRam", function()
    {
      return NativeAPI.getPhysicallyInstalledSystemMemory(true);
    });

    Lua_helper.add_callback(lua, "setTransparency", function(color:Int, ?winName:String)
    {
      reportUnsupported('setTransparency');
    });

    Lua_helper.add_callback(lua, "setProcessPriority", function(priority:Int)
    {
      reportUnsupported('setProcessPriority');
      return false;
    });

    Lua_helper.add_callback(lua, "getProcessPriority", function()
    {
      reportUnsupported('getProcessPriority');
      return -1;
    });

    Lua_helper.add_callback(lua, "getProcessPriorityString", function()
    {
      reportUnsupported('getProcessPriorityString');
      return "Unknown";
    });

    Lua_helper.add_callback(lua, "setProcessPriorityString", function(priorityString:String)
    {
      reportUnsupported('setProcessPriorityString');
      return false;
    });

    Lua_helper.add_callback(lua, "resetProcessPriorityToNormal", function()
    {
      reportUnsupported('resetProcessPriorityToNormal');
      return false;
    });

    Lua_helper.add_callback(lua, "startProcessPriorityMonitoring", function(?targetPriority:Int = 2, ?forceLock:Bool = false, ?monitorIntervalMs:Float = 1000)
    {
      reportUnsupported('startProcessPriorityMonitoring');
    });

    Lua_helper.add_callback(lua, "stopProcessPriorityMonitoring", function()
    {
      reportUnsupported('stopProcessPriorityMonitoring');
    });

    Lua_helper.add_callback(lua, "isProcessPriorityMonitoring", function()
    {
      reportUnsupported('isProcessPriorityMonitoring');
      return false;
    });

    Lua_helper.add_callback(lua, "isProcessPriorityForceLockEnabled", function()
    {
      reportUnsupported('isProcessPriorityForceLockEnabled');
      return false;
    });

    Lua_helper.add_callback(lua, "getProcessPriorityTarget", function()
    {
      reportUnsupported('getProcessPriorityTarget');
      return -1;
    });

    Lua_helper.add_callback(lua, "setProcessPriorityTarget", function(priority:Int)
    {
      reportUnsupported('setProcessPriorityTarget');
    });

    Lua_helper.add_callback(lua, "setProcessPriorityForceLock", function(enabled:Bool, ?targetPriority:Int)
    {
      reportUnsupported('setProcessPriorityForceLock');
    });

    Lua_helper.add_callback(lua, "enableEfficiencyMode", function()
    {
      reportUnsupported('enableEfficiencyMode');
      return false;
    });

    Lua_helper.add_callback(lua, "disableEfficiencyMode", function()
    {
      reportUnsupported('disableEfficiencyMode');
      return false;
    });

    Lua_helper.add_callback(lua, "toggleEfficiencyMode", function()
    {
      reportUnsupported('toggleEfficiencyMode');
      return false;
    });

    Lua_helper.add_callback(lua, "isEfficiencyModeActive", function()
    {
      reportUnsupported('isEfficiencyModeActive');
      return false;
    });

    Lua_helper.add_callback(lua, "isEfficiencyModeSupported", function()
    {
      reportUnsupported('isEfficiencyModeSupported');
      return false;
    });

    Lua_helper.add_callback(lua, "getEfficiencyModeStatus", function()
    {
      reportUnsupported('getEfficiencyModeStatus');
      return 'Not supported by the current Windows platform helpers.';
    });

    Lua_helper.add_callback(lua, "getEfficiencyModeDescription", function()
    {
      reportUnsupported('getEfficiencyModeDescription');
      return 'Not supported by the current Windows platform helpers.';
    });
    #end
  }
}
