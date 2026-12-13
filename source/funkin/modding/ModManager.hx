package funkin.modding;

import haxe.Json;
import haxe.io.Path;
import funkin.assets.Assets.AssetType;
import funkin.assets.Paths.AssetPath;
import funkin.util.Constants;
import polymod.Polymod;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

@:nullSafety
class ModManager
{
  public static inline final ENGINE_VSLICE:String = 'VSlice';
  public static inline final ENGINE_PSYCH:String = 'Psych';
  public static inline final ENGINE_CODENAME:String = 'Codename';
  public static inline final ENGINE_MIXTAPE:String = 'Mixtape';
  public static inline final ENGINE_UNKNOWN:String = 'Unknown';
  public static var mods:Map<String, Map<String, Dynamic>> = [];
  public static var instance:Null<ModManager> = null;
  public static var API_VERSION(get, never):String;
  public static final API_VERSION_RULE:thx.semver.VersionRule = '>=0.8.0 <0.10.0';
  public static final MOD_FOLDER:String =
    #if (REDIRECT_ASSETS_FOLDER && mac)
    '../../../../../../../example_mods'
    #elseif REDIRECT_ASSETS_FOLDER
    '../../../../example_mods'
    #else
    'mods'
    #end;
  public static final CORE_FOLDER:Null<String> =
    #if (REDIRECT_ASSETS_FOLDER && mac)
    '../../../../../../../assets'
    #elseif REDIRECT_ASSETS_FOLDER
    '../../../../assets'
    #else
    null
    #end;
  public static final ENABLED_MODS_PATH:String = '$MOD_FOLDER/enabled.txt';
  public static var loadedModDirs(get, never):Array<String>;
  public static var loadedModIds(get, never):Array<String>;
  public static var enabledModIds(get, set):Array<String>;

  /**
   * The folder name of the Psych mod providing the currently playing song, or null for base-game content.
   */
  public static var activeModFolder(default, null):Null<String> = null;

  static final PSYCH_METADATA_FILE:String = '_polymod_meta.json';
  static final PSYCH_PACK_FILE:String = 'pack.json';
  static final SEMVER_PATTERN:EReg = ~/^\d+\.\d+\.\d+([+-][0-9A-Za-z.-]+)?$/;
  static final LEADING_SEMVER_PATTERN:EReg = ~/^v?(\d+\.\d+\.\d+)/;

  static function get_API_VERSION():String
  {
    final version = Constants.VERSION.trim();
    if (LEADING_SEMVER_PATTERN.match(version)) return LEADING_SEMVER_PATTERN.matched(1);

    trace('Mod API version "$version" is not SemVer; using 0.9.0 for mod compatibility.');
    return '0.9.0';
  }

  static function get_loadedModDirs():Array<String>
  {
    return PolymodHandler.loadedModDirs;
  }

  static function get_loadedModIds():Array<String>
  {
    return PolymodHandler.loadedModIds;
  }

  static function get_enabledModIds():Array<String>
  {
    return PolymodHandler.enabledModIds;
  }

  static function set_enabledModIds(value:Array<String>):Array<String>
  {
    return PolymodHandler.enabledModIds = value;
  }

  public static function createModRoot():Void
  {
    PolymodHandler.createModRoot();
  }

  public static function modExists(path:String):Bool
  {
    return PolymodHandler.modExists(path);
  }

  public static function modReadDirectory(path:String):Array<String>
  {
    return PolymodHandler.modReadDirectory(path);
  }

  public static function modGetContent(path:String):Null<String>
  {
    return PolymodHandler.modGetContent(path);
  }

  public static function loadAllMods():Void
  {
    PolymodHandler.loadAllMods();
  }

  public static function loadEnabledMods():Void
  {
    PolymodHandler.loadEnabledMods();
  }

  public static function loadNoMods():Void
  {
    PolymodHandler.loadNoMods();
  }

  public static function loadModsById(modIds:Array<String>):Void
  {
    PolymodHandler.loadModsById(modIds);
  }

  public static function loadScripts(async:Bool = true):lime.app.Future<
    {success:Int, total:Int}>
  {
    return PolymodHandler.loadScripts(async);
  }

  public static function getAllMods(force:Bool = false)
  {
    return PolymodHandler.getAllMods(force);
  }

  public static function getAllModsIncludingIncompatible(force:Bool = false)
  {
    return PolymodHandler.getAllModsIncludingIncompatible(force);
  }

  public static function cacheMods(discoveredMods:Array<polymod.Polymod.ModMetadata>):Void
  {
    mods = [];
    for (mod in discoveredMods)
    {
      final engine = getModEngine(mod.dirName);
      var engineMods = mods.get(engine);
      if (engineMods == null)
      {
        engineMods = [];
        mods.set(engine, engineMods);
      }
      engineMods.set(mod.id, mod);
    }
  }

  public static function isModCompatible(mod:polymod.Polymod.ModMetadata):Bool
  {
    return PolymodHandler.isModCompatible(mod);
  }

  public static function getAllModIds():Array<String>
  {
    return PolymodHandler.getAllModIds();
  }

  public static function getAllModDirs():Array<String>
  {
    return PolymodHandler.getAllModDirs();
  }

  public static function enableMod(modId:String):Void
  {
    PolymodHandler.enableMod(modId);
  }

  public static function disableMod(modId:String):Void
  {
    PolymodHandler.disableMod(modId);
  }

  public static function disableAllMods():Void
  {
    PolymodHandler.disableAllMods();
  }

  public static function getEnabledMods()
  {
    return PolymodHandler.getEnabledMods();
  }

  public static function getDisabledMods()
  {
    return PolymodHandler.getDisabledMods();
  }

  public static function getDisabledModsIncludingIncompatible(force:Bool = false)
  {
    return PolymodHandler.getDisabledModsIncludingIncompatible(force);
  }

  public static function forceReloadAssets():Void
  {
    PolymodHandler.forceReloadAssets();
  }

  #if js
  public static function addModByBytes(modPath:String, modBytes:haxe.io.Bytes):Void
  {
    PolymodHandler.addModByBytes(modPath, modBytes);
  }

  @:nullSafety(Off)
  public static function loadModFromFileDialog(?onComplete:Void->Void):Void
  {
    PolymodHandler.loadModFromFileDialog(onComplete);
  }
  #end

  public static function readModDirectory():Array<String>
  {
    return PolymodHandler.readModDirectory();
  }

  public static function queryPersistentAssets(type:AssetType):Array<AssetPath>
  {
    return PolymodHandler.queryPersistentAssets(type);
  }

  public static function getModEngine(folder:String):String
  {
    #if sys
    if (!isValidModFolder(folder)) return ENGINE_UNKNOWN;

    final modPath = getModPath(folder);
    if (!FileSystem.isDirectory(modPath)) return ENGINE_UNKNOWN;

    final packPath = Path.join([modPath, PSYCH_PACK_FILE]);
    final metadataPath = Path.join([modPath, PSYCH_METADATA_FILE]);

    if (FileSystem.exists(packPath))
    {
      final pack = getPack(folder);
      final declaredEngine = readString(pack, ['engine', 'modEngine', 'format']);

      if (declaredEngine != null)
      {
        return normalizeEngine(declaredEngine);
      }

      return ENGINE_PSYCH;
    }

    if (FileSystem.exists(metadataPath)) return ENGINE_VSLICE;

    return ENGINE_UNKNOWN;
    #else
    return ENGINE_UNKNOWN;
    #end
  }

  public static function getEngineNickname(engine:String):String
  {
    return switch (normalizeEngine(engine))
    {
      case ENGINE_VSLICE:
        'V-Slice';
      case ENGINE_PSYCH:
        'Psych Engine';
      case ENGINE_CODENAME:
        'Codename Engine';
      default:
        'Unknown';
    }
  }

  public static function getPack(folder:String):Null<Dynamic>
  {
    #if sys
    if (!isValidModFolder(folder)) return null;

    final packPath = Path.join([getModPath(folder), PSYCH_PACK_FILE]);
    if (!FileSystem.exists(packPath)) return null;

    try
    {
      return Json.parse(File.getContent(packPath));
    }
    catch (e:Dynamic)
    {
      trace('Failed to parse Psych mod pack file "$packPath": ${Std.string(e)}');
      return null;
    }
    #else
    return null;
    #end
  }

  public static function getPsychModDirectories():Array<String>
  {
    #if sys
    if (!FileSystem.exists(MOD_FOLDER)) return [];

    return FileSystem.readDirectory(MOD_FOLDER).filter((folder) -> getModEngine(folder) == ENGINE_PSYCH);
    #else
    return [];
    #end
  }

  public static function getEnabledPsychModDirectories():Array<String>
  {
    final psychMods = mods.get(ENGINE_PSYCH);
    if (psychMods == null) return enabledModIds.filter((modId) -> getModEngine(modId) == ENGINE_PSYCH);

    final result:Array<String> = [];
    for (enabledModId in enabledModIds)
    {
      var foundDirectory:Null<String> = null;
      for (modId => metadata in psychMods)
      {
        final directory = readString(metadata, ['dirName']) ?? modId;
        final title = readString(metadata, ['title']);
        if (enabledModId == modId || enabledModId == directory || enabledModId == title)
        {
          foundDirectory = directory;
          break;
        }
      }

      if (foundDirectory != null && !result.contains(foundDirectory)) result.push(foundDirectory);
    }

    return result;
  }

  public static function setActiveModForSong(songId:String):Void
  {
    #if sys
    activeModFolder = PsychModContentAdapter.getEnabledModFolderForSong(songId);
    #else
    activeModFolder = null;
    #end
  }

  public static function clearActiveMod():Void
  {
    activeModFolder = null;
  }

  public static function getPsychMetadataForPath(path:String):Null<ModMetadata>
  {
    #if sys
    final normalizedPath = normalizePath(path);
    final normalizedRoot = normalizePath(MOD_FOLDER);
    final prefix = normalizedRoot.endsWith('/') ? normalizedRoot : '$normalizedRoot/';
    if (!normalizedPath.startsWith(prefix)) return null;

    final relativePath = normalizedPath.substring(prefix.length);
    final parts = relativePath.split('/');
    if (parts.length != 2 || parts[1] != PSYCH_METADATA_FILE) return null;

    return getPsychMetadata(parts[0]);
    #else
    return null;
    #end
  }

  public static function getPsychMetadataContentForPath(path:String):Null<String>
  {
    final metadata = getPsychMetadataForPath(path);
    if (metadata == null) return null;

    final serialized:Dynamic = Json.parse(metadata.toJsonStr());
    Reflect.setField(serialized, 'id', metadata.id);
    return Json.stringify(serialized);
  }

  public static function normalizePolymodMetadataContent(path:String, content:String):String
  {
    if (!normalizePath(path).endsWith('/$PSYCH_METADATA_FILE')) return content;

    var metadata:Dynamic;
    try
    {
      metadata = Json.parse(content);
    }
    catch (e:Dynamic)
    {
      trace('Failed to parse mod metadata "$path": ${Std.string(e)}');
      return content;
    }

    var changed = false;
    for (field in ['api_version', 'mod_version', 'apiVersion', 'modVersion'])
    {
      final value:Dynamic = Reflect.field(metadata, field);
      if (value == null) continue;

      final isApiVersion = field == 'apiVersion' || field == 'api_version';
      final fallback = isApiVersion ? API_VERSION : '1.0.0';
      final normalized = normalizeMetadataVersion(value, fallback);
      if (Std.string(value) != normalized)
      {
        trace('Mod metadata "$path" has invalid $field "$value"; using "$normalized".');
        Reflect.setField(metadata, field, normalized);
        changed = true;
      }
    }

    return changed ? Json.stringify(metadata) : content;
  }

  static function getPsychMetadata(folder:String):Null<ModMetadata>
  {
    if (getModEngine(folder) != ENGINE_PSYCH) return null;

    final pack = getPack(folder);
    if (pack == null) return null;

    final modVersion = readString(pack, ['mod_version', 'modVersion', 'version']);
    final title = readString(pack, ['title', 'name', 'modName']) ?? folder;
    final description = readString(pack, ['description', 'modDescription']) ?? 'Psych Engine mod';
    final author = readString(pack, ['author', 'creator']);

    var metadata:ModMetadata = new ModMetadata();
    metadata.id = folder;
    metadata.dirName = folder;
    metadata.title = title;
    metadata.description = description;
    metadata.homepage = readString(pack, ['homepage', 'url']) ?? '';
    metadata.apiVersion = API_VERSION;
    metadata.modVersion = normalizeVersion(modVersion);
    metadata.license = readString(pack, ['license']) ?? '';
    metadata.metadata = ["engine" => ENGINE_PSYCH, "format" => 'Psych Engine'];
    metadata.dependencies = [];
    metadata.optionalDependencies = [];
    metadata.contributors = [];
    final authorName:String = author ?? '';
    if (authorName.length > 0) metadata.contributors.push({
      name: authorName
    });
    return metadata;
  }

  static function normalizeMetadataVersion(value:Dynamic, fallback:String):String
  {
    if (!Std.isOfType(value, String)) return fallback;

    final version:String = cast value;
    if (SEMVER_PATTERN.match(version)) return version;
    if (LEADING_SEMVER_PATTERN.match(version)) return LEADING_SEMVER_PATTERN.matched(1);
    return fallback;
  }

  static function normalizeVersion(version:Null<String>):String
  {
    if (version == null || !SEMVER_PATTERN.match(version)) return '1.0.0';
    return version;
  }

  static function normalizeEngine(engine:String):String
  {
    return switch (engine.trim().toLowerCase())
    {
      case 'vslice' | 'v-slice' | 'v slice':
        ENGINE_VSLICE;
      case 'psych' | 'psych engine' | 'pe':
        ENGINE_PSYCH;
      case 'codename' | 'codename engine' | 'ce':
        ENGINE_CODENAME;
      case 'mixtape' | 'mixtape engine' | 'mix' | 'me':
        ENGINE_MIXTAPE;
      default:
        ENGINE_UNKNOWN;
    }
  }

  static function readString(source:Null<Dynamic>, fields:Array<String>):Null<String>
  {
    if (source == null) return null;

    for (field in fields)
    {
      final value:Dynamic = Reflect.field(source, field);
      if (value != null && Std.string(value).trim().length > 0) return Std.string(value).trim();
    }

    return null;
  }

  static function getModPath(folder:String):String
  {
    return Path.join([MOD_FOLDER, folder]);
  }

  static function isValidModFolder(folder:String):Bool
  {
    return folder.length > 0 && folder != '.' && folder != '..' && !folder.contains('/') && !folder.contains('\\');
  }

  static function normalizePath(path:String):String
  {
    var normalizedPath = Path.normalize(path).replace('\\', '/');
    while (normalizedPath.endsWith('/'))
    {
      normalizedPath = normalizedPath.substr(0, normalizedPath.length - 1);
    }
    return normalizedPath;
  }
}
