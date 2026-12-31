package backend;

#if sys
import sys.FileSystem;
#end
import lime.utils.Assets as LimeAssets;
using StringTools;

/**
 * One-time filesystem inventory for the packaged assets and loose mod folders.
 * Mixtape retains direct Psych/V-Slice mod folders while using V-Slice-style
 * shared lookups and cached recursive listings.
 */
class AssetCatalog
{
  static var initialized:Bool = false;
  static var files:Map<String, Bool> = new Map();
  static var directories:Map<String, Array<String>> = new Map();
  static var allFiles:Array<String> = [];
  static var crawlCache:Map<String, Array<String>> = new Map();
  static var scanCount:Int = 0;

  public static function initialize(force:Bool = false):Void
  {
    if (initialized && !force) return;
    files = new Map();
    directories = new Map();
    allFiles = [];
    crawlCache = new Map();
    scanCount = 0;

    #if sys
    scanDirectory("assets");
    #if MODS_ALLOWED
    scanDirectory("mods");
    #end
    try
    {
      for (assetPath in LimeAssets.list()) addListedAsset(assetPath);
    }
    catch (_:Dynamic) {}
    #else
    for (assetPath in LimeAssets.list()) addListedAsset(assetPath);
    #end

    allFiles.sort(function(a:String, b:String):Int return Reflect.compare(a, b));
    initialized = true;
    #if VERBOSE_ASSET_CACHE
    trace('[ASSET-CACHE] Indexed ' + allFiles.length + ' files across ' + scanCount + ' directories.');
    #end
  }

  public static function invalidate():Void
  {
    initialized = false;
    files = new Map();
    directories = new Map();
    allFiles = [];
    crawlCache = new Map();
    scanCount = 0;
  }

  public static inline function isInitialized():Bool return initialized;

  public static function exists(path:String):Bool
  {
    var normalized:String = normalize(path);
    if (initialized)
    {
      if (files.exists(normalized) || directories.exists(normalized)) return true;
      if (isIndexedRoot(normalized)) return false;
    }
    #if sys
    try { return FileSystem.exists(path); } catch (_:Dynamic) { return false; }
    #else
    return LimeAssets.exists(path);
    #end
  }

  public static function isDirectory(path:String):Bool
  {
    var normalized:String = normalize(path);
    if (initialized)
    {
      if (directories.exists(normalized)) return true;
      if (isIndexedRoot(normalized)) return false;
    }
    #if sys
    try { return FileSystem.isDirectory(path); } catch (_:Dynamic) { return false; }
    #else
    return false;
    #end
  }

  public static function readDirectory(path:String):Array<String>
  {
    var normalized:String = normalize(path);
    if (initialized)
    {
      var entries:Null<Array<String>> = directories.get(normalized);
      if (entries != null) return entries.copy();
      if (isIndexedRoot(normalized)) return [];
    }
    #if sys
    try
    {
      var entries:Array<String> = FileSystem.readDirectory(path);
      entries.sort(function(a:String, b:String):Int return Reflect.compare(a, b));
      return entries;
    }
    catch (_:Dynamic) return [];
    #else
    return [];
    #end
  }

  public static function listFiles(directory:String, extension:String):Array<String>
  {
    if (!initialized) initialize();
    var normalizedDirectory:String = normalize(directory);
    var normalizedExtension:String = extension.startsWith(".") ? extension : '.' + extension;
    var cacheKey:String = normalizedDirectory + "|" + normalizedExtension;
    var cached:Null<Array<String>> = crawlCache.get(cacheKey);
    if (cached != null) return cached.copy();

    var prefix:String = normalizedDirectory;
    if (prefix.length > 0 && !prefix.endsWith("/")) prefix += "/";
    var results:Array<String> = [];

    if (initialized && isIndexedRoot(normalizedDirectory))
    {
      for (file in allFiles)
        if (file.startsWith(prefix) && file.endsWith(normalizedExtension)) results.push(file);
    }
    else
    {
      #if sys
      walkDirectory(normalizedDirectory, normalizedExtension, results);
      #end
    }

    results.sort(function(a:String, b:String):Int return Reflect.compare(a, b));
    crawlCache.set(cacheKey, results);
    return results.copy();
  }

  public static function getStatsString():String
  {
    return 'initialized=' + initialized + ', files=' + allFiles.length
      + ', directories=' + scanCount + ', cachedListings=' + Lambda.count(crawlCache);
  }

  #if sys
  static function scanDirectory(directory:String):Void
  {
    var normalized:String = normalize(directory);
    if (normalized == "" || !FileSystem.exists(normalized) || !FileSystem.isDirectory(normalized)) return;
    var entries:Array<String>;
    try { entries = FileSystem.readDirectory(normalized); } catch (_:Dynamic) { return; }
    entries.sort(function(a:String, b:String):Int return Reflect.compare(a, b));
    var mergedEntries:Null<Array<String>> = directories.get(normalized);
    if (mergedEntries == null) mergedEntries = [];
    for (entry in entries)
      if (!mergedEntries.contains(entry)) mergedEntries.push(entry);
    mergedEntries.sort(function(a:String, b:String):Int return Reflect.compare(a, b));
    directories.set(normalized, mergedEntries);
    scanCount++;

    for (entry in entries)
    {
      var fullPath:String = normalized + '/' + entry;
      try
      {
        if (FileSystem.isDirectory(fullPath))
          scanDirectory(fullPath);
        else if (!files.exists(fullPath))
        {
          files.set(fullPath, true);
          allFiles.push(fullPath);
        }
      }
      catch (_:Dynamic) {}
    }
  }

  static function walkDirectory(directory:String, extension:String, output:Array<String>):Void
  {
    if (directory == "" || !FileSystem.exists(directory) || !FileSystem.isDirectory(directory)) return;
    var entries:Array<String>;
    try { entries = FileSystem.readDirectory(directory); } catch (_:Dynamic) { return; }
    for (entry in entries)
    {
      var fullPath:String = normalize(directory + '/' + entry);
      try
      {
        if (FileSystem.isDirectory(fullPath))
          walkDirectory(fullPath, extension, output);
        else if (fullPath.endsWith(extension))
          output.push(fullPath);
      }
      catch (_:Dynamic) {}
    }
  }
  #end

  static function addListedAsset(path:String):Void
  {
    var normalized:String = normalize(path);
    if (normalized == "" || files.exists(normalized)) return;
    files.set(normalized, true);
    allFiles.push(normalized);
    var parts:Array<String> = normalized.split("/");
    if (parts.length < 2) return;
    for (i in 0...(parts.length - 1))
    {
      var directory:String = parts.slice(0, i + 1).join("/");
      var child:String = parts[i + 1];
      var entries:Null<Array<String>> = directories.get(directory);
      if (entries == null)
      {
        entries = [];
        directories.set(directory, entries);
      }
      if (!entries.contains(child)) entries.push(child);
    }
  }

  static function normalize(path:String):String
  {
    if (path == null) return "";
    var result:String = StringTools.replace(path, "\\", "/");
    while (result.startsWith("./")) result = result.substring(2);
    while (result.length > 1 && result.endsWith("/")) result = result.substring(0, result.length - 1);
    return result;
  }

  static inline function isIndexedRoot(path:String):Bool
  {
    return path == "assets" || path.startsWith("assets/") || path == "mods" || path.startsWith("mods/");
  }
}
