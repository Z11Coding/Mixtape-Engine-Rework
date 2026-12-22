package backend.util;

import haxe.io.Bytes;
import lime.app.Application;
import lime.ui.FileDialog;
import lime.ui.FileDialogFilter;
import openfl.net.FileFilter;
#if sys
import sys.io.File;
#end

/**
 * Native, callback-based file dialogs built on Lime's standard FileDialog API.
 *
 * This intentionally uses asynchronous callbacks: opening a native dialog must
 * not block the game loop while the platform processes the user's selection.
 */
class FileDialogUtil
{
  static function convertFilters(filters:Array<FileFilter>):Array<FileDialogFilter>
  {
    if (filters == null || filters.length == 0) return null;

    var result:Array<FileDialogFilter> = [];
    for (filter in filters)
    {
      var extensions = StringTools.replace(filter.extension, "*.", "");
      result.push(new FileDialogFilter(filter.description, extensions));
    }
    return result;
  }

  /**
   * Prompt for one file and return its selected path.
   * On HTML5 this dialog is unsupported and the cancel callback is invoked.
   */
  public static function openFile(title:String, filters:Array<FileFilter>, onSelect:String->Void,
    ?onCancel:Void->Void, ?onError:Dynamic->Void, ?defaultPath:String):Void
  {
    #if html5
    if (onCancel != null) onCancel();
    #else
    try
    {
      FileDialog.openFile(Application.current.window, title, function(paths:Array<String>, activeFilter:FileDialogFilter):Void
      {
        if (paths != null && paths.length > 0)
        {
          if (onSelect != null) onSelect(paths[0]);
        }
        else if (onCancel != null)
        {
          onCancel();
        }
      }, convertFilters(filters), defaultPath, false);
    }
    catch (e:Dynamic)
    {
      if (onError != null) onError(e); else trace('File dialog error: $e');
    }
    #end
  }

  /**
   * Prompt for a directory and return its selected path.
   */
  public static function openDirectory(title:String, onSelect:String->Void,
    ?onCancel:Void->Void, ?onError:Dynamic->Void, ?defaultPath:String):Void
  {
    #if html5
    if (onCancel != null) onCancel();
    #else
    try
    {
      FileDialog.openDirectory(Application.current.window, title, function(paths:Array<String>):Void
      {
        if (paths != null && paths.length > 0)
        {
          if (onSelect != null) onSelect(paths[0]);
        }
        else if (onCancel != null)
        {
          onCancel();
        }
      }, defaultPath, false);
    }
    catch (e:Dynamic)
    {
      if (onError != null) onError(e); else trace('Directory dialog error: $e');
    }
    #end
  }

  /**
   * Prompt for a save path, append the first filter's extension when needed,
   * write text data, and return the saved path.
   */
  public static function saveTextFile(title:String, defaultName:String, data:String,
    filters:Array<FileFilter>, onSaved:String->Void, ?onCancel:Void->Void, ?onError:Dynamic->Void):Void
  {
    #if html5
    if (onCancel != null) onCancel();
    #else
    try
    {
      FileDialog.saveFile(Application.current.window, title, function(path:String, activeFilter:FileDialogFilter):Void
      {
        if (path == null || path == "")
        {
          if (onCancel != null) onCancel();
          return;
        }

        try
        {
          var outputPath = ensureExtension(path, filters);
          #if sys
          File.saveContent(outputPath, data);
          #end
          if (onSaved != null) onSaved(outputPath);
        }
        catch (e:Dynamic)
        {
          if (onError != null) onError(e); else trace('Could not save file: $e');
        }
      }, convertFilters(filters), defaultName);
    }
    catch (e:Dynamic)
    {
      if (onError != null) onError(e); else trace('Save dialog error: $e');
    }
    #end
  }

  /**
   * Prompt for a save path, append the first filter's extension when needed,
   * write byte data, and return the saved path.
   */
  public static function saveBytesFile(title:String, defaultName:String, data:Bytes,
    filters:Array<FileFilter>, onSaved:String->Void, ?onCancel:Void->Void, ?onError:Dynamic->Void):Void
  {
    #if html5
    if (onCancel != null) onCancel();
    #else
    try
    {
      FileDialog.saveFile(Application.current.window, title, function(path:String, activeFilter:FileDialogFilter):Void
      {
        if (path == null || path == "")
        {
          if (onCancel != null) onCancel();
          return;
        }

        try
        {
          var outputPath = ensureExtension(path, filters);
          #if sys
          File.saveBytes(outputPath, data);
          #end
          if (onSaved != null) onSaved(outputPath);
        }
        catch (e:Dynamic)
        {
          if (onError != null) onError(e); else trace('Could not save bytes: $e');
        }
      }, convertFilters(filters), defaultName);
    }
    catch (e:Dynamic)
    {
      if (onError != null) onError(e); else trace('Save dialog error: $e');
    }
    #end
  }

  static function ensureExtension(path:String, filters:Array<FileFilter>):String
  {
    if (filters == null || filters.length == 0) return path;

    var extension = filters[0].extension;
    extension = StringTools.replace(extension, "*.", "");
    extension = StringTools.replace(extension, ".", "");

    if (extension == "" || path.toLowerCase().endsWith("." + extension.toLowerCase())) return path;

    return path.endsWith(".") ? path + extension : path + "." + extension;
  }
}
