package funkin.util.platform;

import funkin.util.platform.NativeAPI;
import funkin.util.platform.WindowUtil;
#if (linux && CROSSPLATFORM)
import funkin.util.platform.os.Linux;
#end
#if (mac && CROSSPLATFORM)
import funkin.util.platform.os.Mac;
#end
#if (android && CROSSPLATFORM)
import funkin.util.platform.os.Android;
#end

class CppAPI
{
  static var originalTitle:String = '';
  static var baseTitle:String = '';
  static var titlePrefix:String = '';
  static var titleSuffix:String = '';

  static function reportUnsupported(feature:String):Void
  {
    trace('$feature is not supported by the current platform helpers.');
  }

  static function refreshTitle():Void
  {
    if (originalTitle == '') originalTitle = lime.app.Application.current.window.title;
    WindowUtil.setWindowTitle(titlePrefix + (baseTitle == '' ? originalTitle : baseTitle) + titleSuffix);
  }

  // RAM detection - cross-platform support
  public static function obtainRAM():Int
  {
    #if windows
    return Std.int(NativeAPI.getPhysicallyInstalledSystemMemory(true));
    #elseif (linux && CROSSPLATFORM)
    return Std.int(Linux.getTotalRam());
    #elseif (mac && CROSSPLATFORM)
    return Std.int(Mac.getTotalRam());
    #elseif (android && CROSSPLATFORM)
    return Std.int(Android.getTotalRam());
    #else
    // Fallback for other platforms or when CROSSPLATFORM is disabled
    return -1;
    #end
  }

  // Dark/Light mode - Windows only for now, fallback on others

  public static function darkMode()
  {
    #if windows
    NativeAPI.setDarkMode(lime.app.Application.current.window.title, true);
    #elseif CROSSPLATFORM
    // No-op on other platforms - could potentially implement via desktop environment APIs
    #end
  }

  public static function lightMode()
  {
    #if windows
    NativeAPI.setDarkMode(lime.app.Application.current.window.title, false);
    #elseif CROSSPLATFORM
    // No-op on other platforms
    #end
  }

  // Window opacity - cross-platform using Lime

  public static function setWindowOppacity(a:Float)
  {
    #if (windows || ((linux || mac) && CROSSPLATFORM))
    try
    {
      lime.app.Application.current.window.opacity = a;
    }
    catch (e:Dynamic)
    {
      trace("Window opacity not supported on this platform: " + e);
    }
    #else
    // No-op for other platforms including Android (doesn't make sense for mobile) or when CROSSPLATFORM is disabled
    #end
  }

  public static inline function setWindowOpacity(a:Float)
  {
    setWindowOppacity(a);
  }

  public static inline function getWindowOpacity():Float
  {
    #if (windows || ((linux || mac) && CROSSPLATFORM))
    try
    {
      return lime.app.Application.current.window.opacity;
    }
    catch (e:Dynamic)
    {
      trace("Window opacity not supported on this platform: " + e);
      return 1.0;
    }
    #else
    return 1.0; // Default full opacity
    #end
  }

  // Window layering - Windows specific

  public static function _setWindowLayered()
  {
    #if windows
    reportUnsupported('Window layering');
    #elseif CROSSPLATFORM
    // No direct equivalent on other platforms
    #end
  }

  // Wallpaper management - cross-platform where possible

  public static function setWallpaper(path:String)
  {
    #if windows
    reportUnsupported('Wallpaper changes');
    #elseif (linux && CROSSPLATFORM)
    // Try common Linux desktop environments
    setLinuxWallpaper(path);
    #elseif (mac && CROSSPLATFORM)
    // Use macOS system command
    setMacWallpaper(path);
    #elseif CROSSPLATFORM
    // No-op for other platforms including Android (system restriction)
    trace("Wallpaper setting not supported on this platform");
    #end
  }

  #if (linux && CROSSPLATFORM)
  private static function setLinuxWallpaper(path:String)
  {
    // Try different desktop environments
    var commands = [
      'gsettings set org.gnome.desktop.background picture-uri "file://$path"', // GNOME
      'feh --bg-scale "$path"', // feh (common)
      'xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image -s "$path"', // XFCE
      'plasma-apply-wallpaperimage "$path"', // KDE Plasma
    ];

    for (cmd in commands)
    {
      try
      {
        Sys.command(cmd);
        break; // If successful, don't try others
      }
      catch (e:Dynamic)
      {
        continue; // Try next command
      }
    }
  }
  #end

  #if (mac && CROSSPLATFORM)
  private static function setMacWallpaper(path:String)
  {
    try
    {
      Sys.command('osascript -e "tell application \\"Finder\\" to set desktop picture to POSIX file \\"$path\\""');
    }
    catch (e:Dynamic)
    {
      trace("Failed to set wallpaper on macOS: " + e);
    }
  }
  #end

  public static function setOld()
  {
    #if windows
    reportUnsupported('Wallpaper reset');
    #elseif CROSSPLATFORM
    // No equivalent for other platforms yet
    #end
  }

  // Taskbar management - platform specific

  public static function hideTaskbar()
  {
    #if windows
    reportUnsupported('Taskbar hiding');
    #elseif (linux && CROSSPLATFORM)
    hideLinuxTaskbar();
    #elseif (mac && CROSSPLATFORM)
    hideMacDock();
    #elseif CROSSPLATFORM
    // No-op for other platforms
    #end
  }

  public static function restoreTaskbar()
  {
    #if windows
    reportUnsupported('Taskbar restoration');
    #elseif (linux && CROSSPLATFORM)
    showLinuxTaskbar();
    #elseif (mac && CROSSPLATFORM)
    showMacDock();
    #elseif CROSSPLATFORM
    // No-op for other platforms
    #end
  }

  #if (linux && CROSSPLATFORM)
  private static function hideLinuxTaskbar()
  {
    // Try different desktop environments
    var commands = [
      "gsettings set org.gnome.shell.extensions.dash-to-dock autohide true", // GNOME
      "xfconf-query -c xfce4-panel -p /panels/panel-1/autohide-behavior -s 2", // XFCE
    ];

    for (cmd in commands)
    {
      try
      {
        Sys.command(cmd);
        break;
      }
      catch (e:Dynamic)
      {
        continue;
      }
    }
  }

  private static function showLinuxTaskbar()
  {
    var commands = [
      "gsettings set org.gnome.shell.extensions.dash-to-dock autohide false",
      "xfconf-query -c xfce4-panel -p /panels/panel-1/autohide-behavior -s 0",
    ];

    for (cmd in commands)
    {
      try
      {
        Sys.command(cmd);
        break;
      }
      catch (e:Dynamic)
      {
        continue;
      }
    }
  }
  #end

  #if (mac && CROSSPLATFORM)
  private static function hideMacDock()
  {
    try
    {
      Sys.command("defaults write com.apple.dock autohide -bool true && killall Dock");
    }
    catch (e:Dynamic)
    {
      trace("Failed to hide macOS dock: " + e);
    }
  }

  private static function showMacDock()
  {
    try
    {
      Sys.command("defaults write com.apple.dock autohide -bool false && killall Dock");
    }
    catch (e:Dynamic)
    {
      trace("Failed to show macOS dock: " + e);
    }
  }
  #end

  // Window hiding - limited cross-platform support

  public static function hideWindows()
  {
    #if windows
    reportUnsupported('Window hiding');
    #elseif CROSSPLATFORM
    // No direct equivalent on other platforms - this is very Windows-specific
    trace("Window hiding not supported on this platform");
    #end
  }

  public static function restoreWindows()
  {
    #if windows
    reportUnsupported('Window restoration');
    #elseif CROSSPLATFORM
    // No direct equivalent on other platforms
    #end
  }

  // Transparency - Windows specific

  public static function setTransparency(winName:String, color:Int)
  {
    #if windows
    reportUnsupported('Window transparency');
    #elseif CROSSPLATFORM
    // No equivalent on other platforms
    #end
  }

  // Window icon removal - Windows specific

  public static function removeWindowIcon()
  {
    #if windows
    reportUnsupported('Window icon removal');
    #elseif CROSSPLATFORM
    // No equivalent on other platforms
    #end
  }

  public static function reset()
  {
    #if windows
    reportUnsupported('Window transparency reset');
    #elseif CROSSPLATFORM
    // No equivalent on other platforms
    #end
  }

  // High DPI support - cross-platform via Lime

  public static function allowHighDPI()
  {
    #if windows
    NativeAPI.registerAsDPICompatible();
    #elseif ((linux || mac) && CROSSPLATFORM)
    // Lime handles this automatically on most platforms
    try
    {
      // lime.app.Application.current.window.scale = lime.system.System.devicePixelRatio;
    }
    catch (e:Dynamic)
    {
      trace("High DPI support not available: " + e);
    }
    #elseif CROSSPLATFORM
    // Android and other platforms handle this automatically
    #end
  }

  // Notification system - cross-platform

  public static function sendWindowsNotification(title:String = "", desc:String = "")
  {
    #if windows
    reportUnsupported('System notifications');
    return false;
    #elseif (linux && CROSSPLATFORM)
    return sendLinuxNotification(title, desc);
    #elseif (mac && CROSSPLATFORM)
    return sendMacNotification(title, desc);
    #elseif (android && CROSSPLATFORM)
    return sendAndroidNotification(title, desc);
    #elseif CROSSPLATFORM
    trace('Notification: $title - $desc'); // Fallback to console
    return true;
    #else
    return true; // Do nothing when CROSSPLATFORM is disabled
    #end
  }

  #if (linux && CROSSPLATFORM)
  private static function sendLinuxNotification(title:String, desc:String):Bool
  {
    try
    {
      // Use notify-send (libnotify) - most common on Linux
      var result = Sys.command('notify-send "$title" "$desc" --app-name="Mixtape Engine" --urgency=normal');
      return result == 0;
    }
    catch (e:Dynamic)
    {
      trace("Failed to send Linux notification: " + e);
      return false;
    }
  }
  #end

  #if (mac && CROSSPLATFORM)
  private static function sendMacNotification(title:String, desc:String):Bool
  {
    try
    {
      // Use AppleScript for macOS notifications
      var script = 'display notification "$desc" with title "$title" subtitle "Mixtape Engine"';
      var result = Sys.command('osascript -e \'$script\'');
      return result == 0;
    }
    catch (e:Dynamic)
    {
      trace("Failed to send macOS notification: " + e);
      return false;
    }
  }
  #end

  #if (android && CROSSPLATFORM)
  private static function sendAndroidNotification(title:String, desc:String):Bool
  {
    // Android notifications would require JNI integration
    // For now, just log to console as Android apps handle notifications differently
    trace('Android Notification: $title - $desc');
    return true;
  }
  #end

  // Window title management - cross-platform via WindowUtil

  public static function setWinTitle(title:String = "")
  {
    baseTitle = title;
    refreshTitle();
  }

  public static function setWinPrefix(title:String = "")
  {
    titlePrefix = title;
    refreshTitle();
  }

  public static function setWinSuffix(title:String = "")
  {
    titleSuffix = title;
    refreshTitle();
  }

  public static function resetTitle()
  {
    baseTitle = '';
    titlePrefix = '';
    titleSuffix = '';
    refreshTitle();
  }

  public static function resetAffixes()
  {
    titlePrefix = '';
    titleSuffix = '';
    refreshTitle();
  }

  public static function updateTitle()
  {
    refreshTitle();
  }

  // Additional utility functions for cross-platform support
  // Get available RAM (cross-platform)

  public static function getAvailableRAM():Int
  {
    #if windows
    reportUnsupported('Available RAM lookup');
    return -1;
    #elseif (linux && CROSSPLATFORM)
    return Std.int(Linux.getAvailableRam());
    #elseif (mac && CROSSPLATFORM)
    return Std.int(Mac.getAvailableRam());
    #elseif (android && CROSSPLATFORM)
    return Std.int(Android.getAvailableRam());
    #else
    return -1;
    #end
  }

  // Platform detection

  public static function getPlatform():String
  {
    #if windows
    return "Windows";
    #elseif linux
    return "Linux";
    #elseif mac
    return "macOS";
    #elseif android
    return "Android";
    #elseif ios
    return "iOS";
    #elseif html5
    return "HTML5";
    #else
    return "Unknown";
    #end
  }

  // Get platform-specific information

  public static function getPlatformInfo():String
  {
    #if windows
    return "Windows " + Sys.systemName();
    #elseif (linux && CROSSPLATFORM)
    return "Linux (" + Linux.getDesktopEnvironment() + ")";
    #elseif (mac && CROSSPLATFORM)
    return "macOS " + Mac.getMacOSVersion() + " (" + Mac.getArchitecture() + ")";
    #elseif (android && CROSSPLATFORM)
    return "Android " + Android.getAndroidVersion() + " (API " + Android.getAPILevel() + ") - " + Android.getDeviceModel();
    #else
    return getPlatform();
    #end
  }

  // Check if a system command is available

  public static function hasSystemCommand(command:String):Bool
  {
    #if windows
    try
    {
      var result = Sys.command('where $command >nul 2>&1');
      return result == 0;
    }
    catch (e:Dynamic)
    {
      return false;
    }
    #elseif ((linux || mac) && CROSSPLATFORM)
    try
    {
      var result = Sys.command('which $command > /dev/null 2>&1');
      return result == 0;
    }
    catch (e:Dynamic)
    {
      return false;
    }
    #else
    return false;
    #end
  }

  // Open file/URL with system default application

  public static function openWithSystem(path:String):Bool
  {
    #if CROSSPLATFORM
    try
    {
      #if windows
      Sys.command('start "" "$path"');
      return true;
      #elseif mac
      Sys.command('open "$path"');
      return true;
      #elseif linux
      Sys.command('xdg-open "$path"');
      return true;
      #else
      trace('Cannot open with system: $path');
      return false;
      #end
    }
    catch (e:Dynamic)
    {
      trace('Failed to open with system: $e');
      return false;
    }
    #else
    return false;
    #end
  }

  // Reveal file in file manager

  public static function revealInFileManager(path:String):Bool
  {
    #if CROSSPLATFORM
    try
    {
      #if windows
      Sys.command('explorer /select,"$path"');
      return true;
      #elseif mac
      Sys.command('open -R "$path"');
      return true;
      #elseif linux
      // Try different file managers
      var managers = [
        "nautilus",
        "dolphin",
        "thunar",
        "pcmanfm",
        "nemo"
      ];
      for (manager in managers)
      {
        if (hasSystemCommand(manager))
        {
          if (manager == "nautilus" || manager == "nemo")
          {
            Sys.command('$manager --select "$path"');
          }
          else
          {
            // For other managers, open the parent directory
            var dir = haxe.io.Path.directory(path);
            Sys.command('$manager "$dir"');
          }
          return true;
        }
      }
      // Fallback to xdg-open with directory
      var dir = haxe.io.Path.directory(path);
      Sys.command('xdg-open "$dir"');
      return true;
      #else
      return openWithSystem(haxe.io.Path.directory(path));
      #end
    }
    catch (e:Dynamic)
    {
      trace('Failed to reveal in file manager: $e');
      return false;
    }
    #else
    return false;
    #end
  }

  // Get system uptime (where possible)

  public static function getSystemUptime():Float
  {
    #if (linux && CROSSPLATFORM)
    try
    {
      var content = sys.io.File.getContent("/proc/uptime");
      var uptime = Std.parseFloat(content.split(" ")[0]);
      return uptime;
    }
    catch (e:Dynamic)
    {
      return -1;
    }
    #elseif (mac && CROSSPLATFORM)
    try
    {
      var process = new sys.io.Process("uptime", []);
      var output = process.stdout.readAll().toString();
      process.close();
      // Parse uptime output (this is a simplified approach)
      if (output.indexOf("up") != -1)
      {
        // This would need more sophisticated parsing
        return 0; // Placeholder
      }
    }
    catch (e:Dynamic)
    {
      return -1;
    }
    #end
    return -1;
  }

  // Simple performance test

  public static function getPerformanceScore():Float
  {
    var startTime = haxe.Timer.stamp();

    // Simple CPU-bound operation
    var sum:Float = 0;
    for (i in 0...1000000)
    {
      sum += Math.sin(i) * Math.cos(i);
    }

    var endTime = haxe.Timer.stamp();
    var duration = endTime - startTime;

    // Return inverse duration as score (higher is better)
    return duration > 0 ? 1.0 / duration : 0;
  }

  // Process Priority Management

  public static function setPriority(priority:Int):Bool
  {
    #if windows
    reportUnsupported('Process priority');
    return false;
    #else
    return false;
    #end
  }

  public static function getPriority():Int
  {
    #if windows
    reportUnsupported('Process priority lookup');
    return -1;
    #else
    return -1;
    #end
  }

  public static function getPriorityString():String
  {
    #if windows
    reportUnsupported('Process priority lookup');
    return "Unknown";
    #else
    return "Unknown";
    #end
  }

  public static function setPriorityString(priorityString:String):Bool
  {
    #if windows
    reportUnsupported('Process priority');
    return false;
    #else
    return false;
    #end
  }

  public static function resetPriorityToNormal():Bool
  {
    #if windows
    reportUnsupported('Process priority');
    return false;
    #else
    return false;
    #end
  }

  public static function startPriorityMonitoring(?targetPriority:Int = 2, ?forceLock:Bool = false, ?monitorIntervalMs:Float = 1000):Void
  {
    #if windows
    reportUnsupported('Process priority monitoring');
    #end
  }

  public static function stopPriorityMonitoring():Void
  {
    #if windows
    reportUnsupported('Process priority monitoring');
    #end
  }

  public static function isMonitoring():Bool
  {
    #if windows
    reportUnsupported('Process priority monitoring status');
    return false;
    #else
    return false;
    #end
  }

  public static function isForceLockEnabled():Bool
  {
    #if windows
    reportUnsupported('Process priority force lock');
    return false;
    #else
    return false;
    #end
  }

  public static function getTargetPriority():Int
  {
    #if windows
    reportUnsupported('Process priority target');
    return -1;
    #else
    return -1;
    #end
  }

  public static function setTargetPriority(priority:Int):Void
  {
    #if windows
    reportUnsupported('Process priority target');
    #end
  }

  public static function setForceLock(enabled:Bool, ?targetPriority:Int):Void
  {
    #if windows
    reportUnsupported('Process priority force lock');
    #end
  }

  // Efficiency Mode functions

  public static function enableEfficiencyMode():Bool
  {
    #if windows
    reportUnsupported('Efficiency mode');
    return false;
    #else
    return false;
    #end
  }

  public static function disableEfficiencyMode():Bool
  {
    #if windows
    reportUnsupported('Efficiency mode');
    return false;
    #else
    return false;
    #end
  }

  public static function toggleEfficiencyMode():Bool
  {
    #if windows
    reportUnsupported('Efficiency mode');
    return false;
    #else
    return false;
    #end
  }

  public static function isEfficiencyModeActive():Bool
  {
    #if windows
    reportUnsupported('Efficiency mode status');
    return false;
    #else
    return false;
    #end
  }

  public static function isEfficiencyModeSupported():Bool
  {
    #if windows
    reportUnsupported('Efficiency mode support check');
    return false;
    #else
    return false;
    #end
  }

  public static function getEfficiencyModeStatus():String
  {
    #if windows
    reportUnsupported('Efficiency mode status');
    return "Not supported by the current platform helpers";
    #else
    return "Not supported on this platform";
    #end
  }
}
