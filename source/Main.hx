package;

import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxState;
import funkin.PlayerSettings;
import funkin.ui.FullScreenScaleMode;
import funkin.Preferences;
import funkin.ui.debug.FunkinDebugDisplay;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import funkin.util.platform.WindowUtils;
import openfl.events.NativeProcessExitEvent;
#if HSCRIPT_ALLOWED
import crowplexus.iris.Iris;
import funkin.modding.psych.scripting.HScript.HScriptInfos;
#end
import llua.Lua;

using funkin.util.AnsiUtil;

/**
 * The main class which initializes HaxeFlixel and starts the game in its initial state.
 */
class Main extends Sprite
{
  public static function main():Void
  {
    Lib.current.addChild(new Main());
    // Stolen from Psych Online. Thanks for making the next hour of my life not hell.
    // Lib.current.addChild(new archipelago.console.SideUI());
    // Lib.current.addChild(new archipelago.console.obj.Alert());
  }

  @:dox(hide)
  public static var audioDisconnected:Bool = false;
  public static var changeID:Int = 0;

  public function new()
  {
    #if windows
    funkin.util.platform.CppAPI.setWindowOpacity(0);
    #end

    super();

    if (stage != null)
    {
      init();
    }
    else
    {
      addEventListener(Event.ADDED_TO_STAGE, init);
    }
  }

  function init(?event:Event):Void
  {
    if (hasEventListener(Event.ADDED_TO_STAGE))
    {
      removeEventListener(Event.ADDED_TO_STAGE, init);
    }

    setupGame();
  }

  /**
   * The debug display at the top left.
   */
  public static var debugDisplay:FunkinDebugDisplay;

  function runPreGameStuff():Void
  {
    #if (cpp && windows)
    funkin.util.platform.os.Native.fixScaling();
    #end

    #if windows
    funkin.util.platform.CppAPI._setWindowLayered();
    funkin.util.platform.CppAPI.darkMode();
    funkin.util.platform.CppAPI.allowHighDPI();
    funkin.util.platform.CppAPI.setOld();
    #end

    #if (windows && cpp)
    // Disable the Windows "ghosting" effect that dims unresponsive windows.
    funkin.external.windows.WinAPI.disableWindowsGhosting();

    // Disable Windows error reporting (avoids sending bug reports to Microsoft).
    funkin.external.windows.WinAPI.disableErrorReporting();
    #end

    WindowUtils.init();

    #if windows
    funkin.util.platform.CppAPI.setWindowOpacity(1);
    #end

    #if HSCRIPT_ALLOWED
    Iris.warn = function(x, ?pos:haxe.PosInfos)
    {
      Iris.logLevel(WARN, x, pos);
      var newPos:HScriptInfos = cast pos;
      if (newPos.showLine == null) newPos.showLine = true;
      var msgInfo:String = (newPos.funcName != null ? '(${newPos.funcName}) - ' : '') + '${newPos.fileName}:';
      #if LUA_ALLOWED
      if (newPos.isLua == true)
      {
        msgInfo += 'HScript:';
        newPos.showLine = false;
      }
      #end
      if (newPos.showLine == true)
      {
        msgInfo += '${newPos.lineNumber}:';
      }
      msgInfo += ' $x';
      // if (PlayState.instance != null) PlayState.instance.addTextToDebug('WARNING: $msgInfo', FlxColor.YELLOW);
    }
    Iris.error = function(x, ?pos:haxe.PosInfos)
    {
      Iris.logLevel(ERROR, x, pos);
      var newPos:HScriptInfos = cast pos;
      if (newPos.showLine == null) newPos.showLine = true;
      var msgInfo:String = (newPos.funcName != null ? '(${newPos.funcName}) - ' : '') + '${newPos.fileName}:';
      #if LUA_ALLOWED
      if (newPos.isLua == true)
      {
        msgInfo += 'HScript:';
        newPos.showLine = false;
      }
      #end
      if (newPos.showLine == true)
      {
        msgInfo += '${newPos.lineNumber}:';
      }
      msgInfo += ' $x';
      // if (PlayState.instance != null) PlayState.instance.addTextToDebug('ERROR: $msgInfo', FlxColor.RED);
    }
    Iris.fatal = function(x, ?pos:haxe.PosInfos)
    {
      Iris.logLevel(FATAL, x, pos);
      var newPos:HScriptInfos = cast pos;
      if (newPos.showLine == null) newPos.showLine = true;
      var msgInfo:String = (newPos.funcName != null ? '(${newPos.funcName}) - ' : '') + '${newPos.fileName}:';
      #if LUA_ALLOWED
      if (newPos.isLua == true)
      {
        msgInfo += 'HScript:';
        newPos.showLine = false;
      }
      #end
      if (newPos.showLine == true)
      {
        msgInfo += '${newPos.lineNumber}:';
      }
      msgInfo += ' $x';
      // if (PlayState.instance != null) PlayState.instance.addTextToDebug('FATAL: $msgInfo', 0xFFBB0000);
    }
    #end

    #if LUA_ALLOWED Lua.set_callbacks_function(cpp.Callable.fromStaticFunction(funkin.modding.psych.scripting.CallbackHandler.call)); #end

    // #if ACHIEVEMENTS_ALLOWED Achievements.load(); #end
  }

  function setupGame():Void
  {
    runPreGameStuff();

    #if VIDEOS_ALLOWED
    hxvlc.util.Handle.init(#if (hxvlc >= "1.8.0") ['--no-lua'] #end);
    #end

    WindowUtils.onClosing = function()
    {
      // if (commandPrompt != null) commandPrompt.active = false;
      // commandPrompt = null;
      handleStateBasedClosing();
    }

    // addChild gets called by the user settings code.
    debugDisplay = new FunkinDebugDisplay(10, 10, 0xFFFFFF);

    // Add this signal so the player can toggle the debug display using a hotkey.
    FlxG.signals.postUpdate.add(handleDebugDisplayKeys);

    #if mobile
    // Add this signal so we can reposition and resize the memory and fps counter.
    FlxG.signals.preUpdate.add(repositionCounters.bind(true));
    #end

    // Force a `FunkinCamera` to be the default camera.
    // This allows the blend mode shader to work everywhere.
    untyped FlxG.cameras = new funkin.graphics.FunkinCameraFrontEnd();

    // Use the existent instance of the game,
    // if it doesnt exist just create it as before,
    // should NEVER be the case to create it again though.
    final game:FlxGame = FlxG.game != null ? FlxG.game : funkin.FunkinGame.init();

    #if desktop
    @:privateAccess
    game._startFullscreen = FlxG.stage.window.fullscreen;
    #end

    // FlxG.game._customSoundTray wants just the class, it calls new from
    // create() in there, which gets called when it's added to the stage
    // which is why it needs to be added before addChild(game) here
    @:privateAccess
    game._customSoundTray = funkin.ui.options.FunkinSoundTray;

    addChild(game);

    #if CRASH_HANDLER
    Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onCrash);
    #if cpp
    untyped __global__.__hxcpp_set_critical_error_handler(onCrash);
    #end
    #end

    #if FEATURE_DEBUG_FUNCTIONS
    #if !FLX_NO_DEBUG game.debugger.interaction.addTool(new funkin.util.TrackerToolButtonUtil()); #end
    funkin.util.macro.ConsoleMacro.init();
    #end

    #if !html5
    FlxG.scaleMode = new FullScreenScaleMode();
    #end

    #if mobile
    // Reposition and resize the memory and fps counter without lerping.
    repositionCounters(false);
    #end

    #if hxcpp_debug_server
    trace('hxcpp_debug_server is enabled! You can now connect to the game with a debugger.');
    #else
    trace('hxcpp_debug_server is disabled! This build does not support debugging.');
    #end

    Lib.current.loaderInfo.addEventListener(NativeProcessExitEvent.EXIT, onClosing); // help-

    // shader coords fix
    FlxG.signals.gameResized.add((w, h) -> resetSpriteCaches());
    FlxG.signals.focusGained.add(resetSpriteCaches);

    FlxG.signals.gameResized.add((w, h) ->
    {
      if (FullScreenScaleMode.instance != null)
      {
        @:privateAccess {
          FullScreenScaleMode.instance.horizontalAlign = FullScreenScaleMode.enabled ? LEFT : CENTER;
          FullScreenScaleMode.instance.verticalAlign = FullScreenScaleMode.enabled ? TOP : CENTER;
          FullScreenScaleMode.instance.onMeasure(w, h);
        }
      }
    });

    funkin.util.plugins.ConsolePlugin.initialize();
  }

  function handleDebugDisplayKeys():Void
  {
    if (PlayerSettings.player1.controls == null || !PlayerSettings.player1.controls.check(DEBUG_DISPLAY)) return;

    var nextMode:DebugDisplayMode;

    switch (Preferences.debugDisplay)
    {
      case DebugDisplayMode.Off:
        nextMode = DebugDisplayMode.Simple;
      case DebugDisplayMode.Simple:
        nextMode = DebugDisplayMode.Advanced;
      case DebugDisplayMode.Advanced:
        nextMode = DebugDisplayMode.Off;
    }

    Preferences.debugDisplay = nextMode;
  }

  // shader coords fix

  function resetSpriteCaches()
  {
    for (cam in FlxG.cameras.list)
    {
      if (cam != null && cam.filters != null) resetSpriteCache(cam.flashSprite);
    }
    if (FlxG.game != null) resetSpriteCache(FlxG.game);
  }

  static function resetSpriteCache(sprite:Sprite):Void
  {
    @:privateAccess {
      sprite.__cacheBitmap = null;
      sprite.__cacheBitmapData = null;
    }
  }

  public static function onClosing(e:Event):Void
  {
    e.preventDefault();
    trace("Closing...");
  }

  private static var gameClosing:Bool = false;

  public static inline function closeGame():Void
  {
    if (gameClosing) return;
    gameClosing = true;

    // Flush all queued traces before exit
    // backend.modules.TraceManager.flushAllQueuedTraces();

    // Clean up trace system threading
    #if sys
    // backend.modules.TraceManager.stopTraceThread();
    #end

    // Track command exit through CrashReporter
    /*#if !debug
      try
      {
        yutautil.CrashReporter.logActivity("Main", "closeGame", "Game is closing...");
      }
      catch (trackError:Dynamic)
      {
        trace("Failed to track game exit: " + trackError);
      }
      #end */

    // if (Main.commandPrompt != null)
    // 	commandPrompt.remove();

    // Remove terminal output/input so the process will close properly.
    funkin.util.platform.NativeAPI.freeConsole();

    WindowUtils.preventClosing = false;
    Lib.application.window.close();

    closeGame();
  }

  public static var pressedOnce:Bool = false;

  public static function handleStateBasedClosing()
  {
    if (!pressedOnce || WindowUtils.__triedClosing)
    {
      pressedOnce = true;
      // Set the closing flag to disable controls

      switch (Type.getClassName(Type.getClass(FlxG.state)).split(".")[Lambda.count(Type.getClassName(Type.getClass(FlxG.state)).split(".")) - 1])
      {
        case "ChartingStateOG":
          // new Prompt("Are you sure you want to exit? Your progress will not be saved.", function (result:Bool) {

        default:
          // Default behavior: close the window
          FlxG.autoPause = false;
          funkin.ui.MusicBeatState.isClosing = true;

          funkin.ui.transition.Transition.switchState(() -> new funkin.ui.ExitState(), {
            assetQuery: funkin.ui.transition.Transition.NO_ASSETS,
            transition: None
          });
      }
    }
    else
    {
      Main.closeGame();
    }
    WindowUtils.__triedClosing = false;
    WindowUtils.preventClosing = true;
  }

  // Code was entirely made by sqirra-rng for their fnf engine named "Izzy Engine", big props to them!!!
  // very cool person for real they don't get enough credit for their work

  #if CRASH_HANDLER
  /**
   * Extract the source expression from a crash location using TypeCollectionMacro data
   * Attempts to retrieve the exact expression that caused the crash
   * Only works if the loader is actually initialized - returns null otherwise to avoid delays
   */
  private static function getCrashExpressionFromLocation(file:String, line:Int, column:Int):String
  {
    try
    {
      // Check if the loader is initialized and has data
      if (!yutautil.typeregistry.BuildDataLoader.isLoaded()) return null;

      // Normalize file path for consistency
      var normalizedFile = file.replace("\\", "/");

      // Try to load build data and find the function at this location
      var allFunctions:Array<Dynamic> = yutautil.typeregistry.BuildDataLoader.getAllFunctions();

      if (allFunctions == null || allFunctions.length == 0) return null;

      // Find function containing this location
      var matchingFunction:Dynamic = null;
      for (func in allFunctions)
      {
        if (func == null) continue;

        var funcFile = Std.string(func.filePath).replace("\\", "/");
        var funcStartLine:Int = func.startLine;
        var funcEndLine:Int = func.endLine;

        // Check if crash is within this function's range
        if (funcFile.indexOf(normalizedFile) != -1 && line >= funcStartLine && line <= funcEndLine)
        {
          matchingFunction = func;
          break;
        }
      }

      if (matchingFunction == null) return null;

      // Get the source code for this function
      var sourceCode:String = Std.string(matchingFunction.sourceCode);
      if (sourceCode == null || sourceCode.length == 0) return null;

      // Split source into lines
      var sourceLines:Array<String> = sourceCode.split("\n");

      // Calculate relative line within the function (1-indexed in callstack)
      var funcStartLine:Int = Std.parseInt(Std.string(matchingFunction.startLine));
      var relativeLineIndex:Int = (line - funcStartLine);

      if (relativeLineIndex < 0 || relativeLineIndex >= sourceLines.length) return null;

      var crashLine:String = sourceLines[relativeLineIndex];
      if (crashLine == null || crashLine.length == 0) return null;

      // Extract expression around the crash column
      // Try to find meaningful boundaries (whitespace, operators, brackets)
      var colIndex:Int = column - 1; // Convert to 0-indexed
      if (colIndex < 0) colIndex = 0;
      if (colIndex >= crashLine.length) colIndex = crashLine.length - 1;

      // Find the start of the expression (scan backwards for whitespace or operators)
      var exprStart:Int = colIndex;
      while (exprStart > 0)
      {
        var char = crashLine.charAt(exprStart - 1);
        if (char == " " || char == "\t" || char == "(" || char == "[" || char == "{" || char == "=" || char == "," || char == ";" || char == ":") break;
        exprStart--;
      }

      // Find the end of the expression (scan forwards for whitespace or operators)
      var exprEnd:Int = colIndex + 1;
      while (exprEnd < crashLine.length)
      {
        var char = crashLine.charAt(exprEnd);
        if (
          char == " "
          || char == "\t"
          || char == "("
          || char == "["
          || char == "{"
          || char == "="
          || char == ","
          || char == ";"
          || char == ")"
          || char == "]"
          || char == "}"
        ) break;
        exprEnd++;
      }

      // Extract the expression
      var expression:String = crashLine.substring(exprStart, exprEnd).trim();

      // If expression is too short or empty, return the whole line trimmed
      if (expression.length == 0 || expression.length == 1) expression = crashLine.trim();

      // Limit expression length for readability
      if (expression.length > 200) expression = expression.substring(0, 197) + "...";

      return expression;
    }
    catch (e:Dynamic)
    {
      trace("Error extracting crash expression: " + e);
      return null;
    }
  }

  public static function onCrash(e:UncaughtErrorEvent):Void
  {
    "Crash Handler Code for Mixtape Engine Rework.".NativeComment();
    // Prevent further propagation of the error to avoid crashing the application
    e.preventDefault();

    // DANGEROUS DEBUG OPTION: If ignoreThrows is enabled, just prevent crash escalation and return
    if (ClientPrefs.data.ignoreThrows)
    {
      trace('Crash ignored due to ignoreThrows debug setting: ${e.error}');
      return;
    }

    var errMsg:String = "";
    var errType:String = e.error;
    var path:String;
    var callStack:Array<StackItem> = CallStack.exceptionStack(true);
    var dateNow:String = Date.now().toString();
    var crashState:String = (Type.getClassName(Type.getClass(FlxG.state)));

    for (stackItem in callStack)
    {
      switch (stackItem)
      {
        case FilePos(s, file, line, column):
          if (file.contains("FlxTween.hx"))
          {
            FlxTween.globalManager.clear();
            trace("Tween Error occurred. Clearing all tweens.");
            if (ClientPrefs.data.ignoreTweenErrors) return;
          }
          if (file.contains("hscript/Interp.hx"))
          {
            var interpErrorMsg = "(Internal Critical Error) " + e.error;
            trace(interpErrorMsg);
            if (Std.isOfType(FlxG.state, states.PlayState))
            {
              cast(FlxG.state, states.PlayState).addTextToDebug(interpErrorMsg, FlxColor.RED);
            }
            return;
          }
        default:
          trace("Unhandled stack item: " + stackItem);
          dummy();
      }
    }

    dateNow = dateNow.replace(" ", "_");
    dateNow = dateNow.replace(":", "'");

    path = "./crash/" + "MixtapeEngine_" + dateNow + ".txt";

    // Check if this is our custom UnexpectedCrashException
    var isUnexpectedCrash = false;
    var unexpectedCrashData:Dynamic = null;

    #if !debug
    try
    {
      var errorString = Std.string(e.error);
      if (errorString.indexOf("UnexpectedCrashException") != -1)
      {
        isUnexpectedCrash = true;
        // Try to extract crash data if available
        if (Reflect.hasField(e.error, "previousCrashData"))
        {
          unexpectedCrashData = Reflect.field(e.error, "previousCrashData");
        }
      }
    }
    catch (extractError:Dynamic)
    {
      trace("Could not extract unexpected crash data: " + extractError);
    }
    #end

    for (stackItem in callStack)
    {
      switch (stackItem)
      {
        case FilePos(s, file, line, column):
          errMsg += file + " (line " + line + ")\n";

          // Try to extract and display the crash expression using TypeCollectionMacro data
          var crashExpr = getCrashExpressionFromLocation(file, line, column);
          if (crashExpr != null)
          {
            errMsg += "  Expression: " + crashExpr + "\n";
          }
        default:
          Sys.println(stackItem);
      }
    }

    errMsg += "\nUncaught Error: " + e.error;
    errMsg += "\nError Code: " + new DetailedException(e).errorCode;
    errMsg += "\n(Error Codes in Beta. May be long...)";
    errMsg += "\nIn State: " + crashState;

    // Add special handling for unexpected crashes
    if (isUnexpectedCrash)
    {
      errMsg += "\n\n*** UNEXPECTED CRASH DETECTED ***";
      errMsg += "\nThis crash was detected from a previous session.";
      if (unexpectedCrashData != null)
      {
        errMsg += "\nPrevious session info: " + haxe.Json.stringify(unexpectedCrashData, "  ");
      }
      errMsg += "\nCheck the logger folder for detailed crash tracking reports.";
    }

    #if !debug
    // Generate enhanced crash report with tracking data
    try
    {
      yutautil.CrashReporter.generateEnhancedCrashReport("Uncaught exception: " + e.error);
    }
    catch (reportError:Dynamic)
    {
      trace("Failed to generate enhanced crash report: " + reportError);
    }
    #end

    // remove if you're modding and want the crash log message to contain the link
    // please remember to actually modify the link for the github page to report the issues to.
    errMsg += "\nPlease report this error to the GitHub page: https://github.com/Z11Gaming/Mixtape-Engine-Rework";
    errMsg += "\n\n> Crash Handler written by: sqirra-rng";
    errMsg += "\n\n> Modified by: Yutamon";
    errMsg += "\n\n> Enhanced Crash Tracking: Enabled";

    if (!FileSystem.exists("./crash/")) FileSystem.createDirectory("./crash/");

    File.saveContent(path, errMsg + "\n");

    Sys.println(errMsg);
    Sys.println("Crash dump saved in " + Path.normalize(path));

    #if !debug
    Sys.println("Enhanced crash report with tracking data saved in ./logger/ folder");
    #end

    if (ClientPrefs.data.showCrash)
    {
      function lineBreaker(msg:String, lineLength:Int = 80):String
      {
        function findBreakPoint(text:String, maxLength:Int):Int
        {
          // Look for good break points: punctuation, camelCase, underscores
          var breakChars = [
            ".",
            ",",
            ":",
            ";",
            "!",
            "?",
            "-",
            "_",
            "(",
            ")",
            "[",
            "]",
            "{",
            "}"
          ];

          // Search backwards from max length for a good break point
          for (i in 0...Math.floor(maxLength * 0.8))
          {
            var pos = maxLength - i - 1;
            if (pos < 0) break;

            var char = text.charAt(pos);

            // Break after punctuation
            if (breakChars.contains(char))
            {
              return pos + 1;
            }

            // Break at camelCase boundaries (lowercase followed by uppercase)
            if (pos > 0 && pos < text.length - 1)
            {
              var prevChar = text.charAt(pos - 1);
              var nextChar = text.charAt(pos);
              if (prevChar == prevChar.toLowerCase() && nextChar == nextChar.toUpperCase())
              {
                return pos;
              }
            }
          }

          return 0; // No good break point found
        }

        var brokenMsg:String = "";
        var currentLine:String = "";
        var words = msg.split(" ");

        for (word in words)
        {
          // Check if adding this word would exceed the line length
          if (currentLine.length > 0 && (currentLine.length + word.length + 1) > lineLength)
          {
            // Add current line and start new one
            brokenMsg += currentLine.trim() + "\n";
            currentLine = word;
          }
          else
          {
            // Add word to current line
            if (currentLine.length > 0) currentLine += " ";
            currentLine += word;
          }

          // Handle very long words that exceed line length by themselves
          if (currentLine.length > lineLength)
          {
            // Try to break at punctuation or camelCase boundaries
            var breakPoint = findBreakPoint(currentLine, lineLength);
            if (breakPoint > 0)
            {
              brokenMsg += currentLine.substring(0, breakPoint) + "\n";
              currentLine = currentLine.substring(breakPoint);
            }
            else
            {
              // Force break if no good break point found
              brokenMsg += currentLine.substring(0, lineLength) + "\n";
              currentLine = currentLine.substring(lineLength);
            }
          }
        }

        // Add any remaining content
        if (currentLine.length > 0)
        {
          brokenMsg += currentLine;
        }

        return brokenMsg;
      }

      var alertMsg = errMsg;
      if (isUnexpectedCrash)
      {
        alertMsg =
          "UNEXPECTED CRASH DETECTED!\n\nThe engine crashed unexpectedly in a previous session.\nDetailed crash tracking reports are available in the logger folder.\n\n"
          + alertMsg;
      }
      Application.current.window.alert((alertMsg), isUnexpectedCrash ? "Unexpected Crash!" : "Error!");
    }

    if (flxSignalCrash) FlxG.resetGame(); // Don't even bother to try and fix it just restart

    backend.MusicBeatState.playErrorSound = true;
    trace("Crash caused in: " + Type.getClassName(Type.getClass(FlxG.state)));
    // Handle different states

    // Handle different states
    var stateClassName = Type.getClassName(Type.getClass(FlxG.state)).split(".")[Lambda.count(Type.getClassName(Type.getClass(FlxG.state)).split(".")) - 1];
    var stateClass:Class<Dynamic> = Type.getClass(FlxG.state);
    var handled = false;

    if (stateClass == null)
    {
      trace("State class is null. Either signals broke, or the game is bricked.");
      try
      {
        var exitStuff:Array<Dynamic> = [];
        exitStuff = exitStuff.concat(states.ExitState.cleanupFunctions).concat(states.ExitState.returnFunctions);
        for (callbacks in exitStuff)
        {
          try
          {
            callbacks();
          }
          catch (e:Dynamic)
          {
            trace("Error in exit callback: " + e);
          }
        }
        // do restart process
        var restartProcess = new Process("Mixtape.exe", ["GameBricked", "restart"]);
        Main.closeGame();
      }
      catch (e:Dynamic)
      {
        trace("Error occurred while executing exit callbacks: " + e);
        // do restart process
        var restartProcess = new Process("Mixtape.exe", ["GameBricked", "restart"]);
        Main.closeGame();
      }
    }

    while (stateClass != null && !handled)
    {
      switch (stateClassName)
      {
        case "PlayState":
          PlayState.Crashed = true;
          if (errType.contains("Null Object Reference"))
          {
            FlxG.sound.music != null ? FlxG.sound.music.stop() : null;
            FlxG.sound.play(Paths.sound("metal_pipe"));
            if (PlayState.isStoryMode)
            {
              FlxG.switchState(new states.StoryMenuState());
            }
            else
            {
              FreeplayManager.openFreeplay();
            }
            PlayState.Crashed = false;
          }
          handled = true;

        case "ChartingState":
          if (e.error.toLowerCase().contains("null object reference"))
          {
            Application.current.window.alert("You tried to load a Chart that doesn't exist!", "Chart Error");
          }
          handled = true;

        case "FreeplayState", "StoryModeState":
          FlxG.switchState(new states.CategoryState());
          handled = true;

        case "MainMenuState":
          FlxG.switchState(new states.TitleState());
          handled = true;

        case "TitleState":
          Application.current.window.alert(
            "Something went extremely wrong... You may want to check some things in the files!\nFailed to load TitleState!",
            "Fatal Error"
          );
          trace("Unable to recover...");
          FlxG.switchState(new states.ExitState());
          handled = true;

        case "CacheState":
          Application.current.window.alert("Major Error occurred while caching data.\nSkipping Cache Operation.", "Fatal Error");
          FlxG.switchState(new states.What());
          handled = true;

        case "What":
          trace("Restarting Game...");
          FlxG.switchState(new states.TitleState());
          handled = true;

        case "OptionsState", "GameJoltState":
          if (Sys.args().indexOf("-livereload") != -1)
          {
            Sys.println("Cannot restart from compiled build.");
            Application.current.window.alert("The game encountered a critical error.", "Game Bricked");
            Application.current.window.alert("Unable to restart due to running a Compiled build.", "Error");
          }
          else
          {
            Application.current.window.alert("The game encountered a critical error and will now restart.", "Game Bricked");
            trace("The game was bricked. Restarting...");
            var mainGame = Main.game;
            var initialState = Type.getClass(mainGame.initialState);
            var restartProcess = new Process("Mixtape.exe", ["GameJoltBug", "restart"]);
            FlxG.switchState(new states.ExitState());
          }
          trace("Recommended to recompile the game to fix the issue.");
          handled = true;

        case "APDisconnectSubstate":
          Application.current.window.alert("The game encountered a critical error and will now restart.", "AP Disconnect Error");
          trace("AP Disconnect Error. Restarting...");
          var mainGame = Main.game;
          var initialState = Type.getClass(mainGame.initialState);
          var restartProcess = new Process("Mixtape.exe", ["APDisconnectError", "restart"]);
          // FlxG.switchState(new states.ExitState());
          Main.closeGame();
          handled = true;
        case "ExitState":
          Application.current.window.alert("Somehow, a crash occurred during the exiting process. Forcing exit.", "???");
          trace("Performing Emergency Exit.");
          Main.closeGame();
          handled = true;

        case "null", null:
          // This is a null state, which means signals failed, and the game is bricked.
          // We need to restart the game.
          // Kill the game process and restart it.
          var restartProcess = new Process("Mixtape.exe", ["GameBricked", "restart"]);
          Main.closeGame(); // We can't switch to a new state if the game is bricked, so just close it.

        default:
          stateClass = Type.getSuperClass(stateClass);
          stateClassName = stateClass != null ? Type.getClassName(stateClass).split(".")[Lambda.count(Type.getClassName(stateClass).split(".")) - 1] : null;
      }
    }

    if (!handled)
    {
      var mainGame = Main.game;
      FlxG.switchState(Type.createInstance(states.TitleState, []));
      trace("Unhandled state: " + (Type.getClassName(Type.getClass(FlxG.state))));
      trace("Restarting Game...");
    }

    // Additional error handling or recovery mechanisms can be added here

    for (stackItem in callStack)
    {
      switch (stackItem)
      {
        case FilePos(s, file, line, column):
          if (file.contains("FlxSound.hx"))
          {
            FlxG.sound.music != null ? FlxG.sound.music.stop() : null;
            trace("Music Error occurred. Stopping music.");
          }
          if (file.contains("flixel/FlxG.hx"))
          {
            trace("Critical FLXG Error occurred. Restarting game...");
            new Process("Mixtape.exe", ["CriticalError", "restart"]);
            Main.closeGame();
          }

        default:
          dummy();
      }
    }

    // FlxG.switchState(TransitionState.requiredTransition.targetState);
  }
  #end

  #if mobile
  function repositionCounters(lerp:Bool):Void
  {
    // Calling this so it gets scaled based on the resolution of the game and device's resolution.
    var scale:Float = Math.max(Math.min(FlxG.stage.stageWidth / FlxG.width, FlxG.stage.stageHeight / FlxG.height), 1);

    if (debugDisplay != null)
    {
      debugDisplay.scaleX = debugDisplay.scaleY = scale;

      if (FlxG.game != null)
      {
        final thypos:Float = Math.max(FullScreenScaleMode.notchSize.x, 10);

        if (lerp)
        {
          debugDisplay.x = flixel.math.FlxMath.lerp(debugDisplay.x, FlxG.game.x + thypos, FlxG.elapsed * 3);
        }
        else
        {
          debugDisplay.x = FlxG.game.x + thypos;
        }

        debugDisplay.y = FlxG.game.y + (10 * scale);
      }
    }
  }
  #end
}
