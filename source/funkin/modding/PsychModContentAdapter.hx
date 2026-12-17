package funkin.modding;

#if sys
import haxe.Json;
import haxe.io.Path;
import funkin.data.character.CharacterRegistry;
import funkin.data.song.SongRegistry;
import funkin.data.song.importer.MoonChartImporter;
import funkin.data.song.importer.MoonChartImporter.MoonChartSong;
import funkin.data.stage.StageRegistry;
import funkin.data.story.level.LevelRegistry;
import funkin.util.Constants;
import sys.FileSystem;
import sys.io.File;

using StringTools;

/**
 * Presents common Psych Engine data files in the native registry layout.
 */
class PsychModContentAdapter
{
  static final indexes:Map<String, PsychModContentIndex> = new Map<String, PsychModContentIndex>();
  #if FEATURE_MULTITHREADING
  static final indexMutex:sys.thread.Mutex = new sys.thread.Mutex();
  #end

  public static function clearCache():Void
  {
    #if FEATURE_MULTITHREADING
    indexMutex.acquire();
    #end
    indexes.clear();
    #if FEATURE_MULTITHREADING
    indexMutex.release();
    #end
  }

  public static function listFiles(modId:String):Array<String>
  {
    return getIndex(modId).files.copy();
  }

  public static function exists(modId:String, assetPath:String):Bool
  {
    final path = normalizeAssetPath(assetPath);
    final index = getIndex(modId);
    return index.texts.exists(path) || index.sources.exists(path);
  }

  public static function isDirectory(modId:String, assetPath:String):Bool
  {
    final prefix = normalizeAssetPath(assetPath);
    final folderPrefix = prefix == '' ? '' : '$prefix/';
    return getIndex(modId).files.exists((file) -> file.startsWith('assets/$folderPrefix'));
  }

  public static function readDirectory(modId:String, assetPath:String):Array<String>
  {
    final prefix = normalizeAssetPath(assetPath);
    final folderPrefix = prefix == '' ? 'assets/' : 'assets/$prefix/';
    final result:Array<String> = [];

    for (file in getIndex(modId).files)
    {
      if (!file.startsWith(folderPrefix)) continue;
      final remainder = file.substring(folderPrefix.length);
      if (remainder == '') continue;
      final child = remainder.split('/')[0];
      if (!result.contains(child)) result.push(child);
    }

    result.sort(Reflect.compare);
    return result;
  }

  public static function readDirectoryRecursive(modId:String, assetPath:String):Array<String>
  {
    final prefix = normalizeAssetPath(assetPath);
    final folderPrefix = prefix == '' ? 'assets/' : 'assets/$prefix/';
    return getIndex(modId).files.filter((file) -> file.startsWith(folderPrefix)).map((file) -> file.substring(folderPrefix.length));
  }

  public static function getContent(modId:String, assetPath:String):Null<String>
  {
    final path = normalizeAssetPath(assetPath);
    final index = getIndex(modId);

    // First check generated text assets.
    final text = index.texts.get(path);
    if (text != null) return text;

    // XML spritesheets are registered as file-backed sources.
    if (Path.extension(path).toLowerCase() == 'xml')
    {
      final source = index.sources.get(path);

      if (source != null && FileSystem.exists(source))
      {
        return File.getContent(source);
      }
    }

    return null;
  }

  public static function getEnabledContent(assetPath:String):Null<String>
  {
    if (normalizeAssetPath(assetPath).startsWith('mods/'))
    {
      final source = resolveEnabledPsychFile(assetPath);
      return source != null ? File.getContent(source) : null;
    }

    final modIds = ModManager.getEnabledPsychModDirectories();
    var index = modIds.length;
    while (index-- > 0)
    {
      final content = getContent(modIds[index], assetPath);
      if (content != null) return content;
    }

    return null;
  }

  static function indexCharacterIcon(index:PsychModContentIndex, modRoot:String, iconId:String):Void
  {
    final iconPath = findImage(modRoot, 'icons/icon-$iconId');
    if (iconPath == null) return;

    // First check the normal path.
    addSource(index, 'gameplay/characters/$iconId/icon-$iconId.png', iconPath);

    // Then ACTUALLY look for a PSYCH icon AND NOT THE GODDANG CHARACTER SPRITESHEET
    addSource(index, 'images/icons/icon-$iconId.png', iconPath);
  }

  public static function getEnabledBytes(assetPath:String):Null<haxe.io.Bytes>
  {
    if (normalizeAssetPath(assetPath).startsWith('mods/'))
    {
      final source = resolveEnabledPsychFile(assetPath);
      return source != null ? File.getBytes(source) : null;
    }

    final modIds = ModManager.getEnabledPsychModDirectories();
    var index = modIds.length;
    while (index-- > 0)
    {
      final bytes = getBytes(modIds[index], assetPath);
      if (bytes != null) return bytes;
    }

    return null;
  }

  public static function existsEnabledAsset(assetPath:String):Bool
  {
    if (normalizeAssetPath(assetPath).startsWith('mods/')) return resolveEnabledPsychFile(assetPath) != null;

    if (existsEnabledAudio(assetPath)) return true;

    final source = resolveEnabledPsychFile(assetPath);
    if (source != null) return true;

    final modIds = ModManager.getEnabledPsychModDirectories();
    for (modId in modIds)
    {
      if (exists(modId, assetPath)) return true;
    }

    return false;
  }

  static function resolveEnabledPsychFile(assetPath:String):Null<String>
  {
    final path = normalizeAssetPath(assetPath);
    if (!path.startsWith('mods/')) return null;

    final relativePath = path.substring('mods/'.length);
    final pathParts = relativePath.split('/');
    if (pathParts.length < 2 || pathParts.exists((part) -> part == '' || part == '.' || part == '..')) return null;

    final modId = pathParts.shift();
    if (!ModManager.getEnabledPsychModDirectories().contains(modId)) return null;

    final modRoot = Path.normalize(Path.join([ModManager.MOD_FOLDER, modId]));
    final source = Path.normalize(Path.join([modRoot, pathParts.join('/')]));
    final normalizedRoot = modRoot.replace('\\', '/');
    final normalizedSource = source.replace('\\', '/');
    if (!normalizedSource.startsWith('$normalizedRoot/')) return null;

    return FileSystem.exists(source) && !FileSystem.isDirectory(source) ? source : null;
  }

  public static function existsEnabledAudio(assetPath:String):Bool
  {
    return getEnabledAudioPath(assetPath) != null;
  }

  public static function getEnabledAudioPath(assetPath:String):Null<String>
  {
    final path = normalizeAssetPath(assetPath);
    if (!path.startsWith('gameplay/songs/')) return null;

    final extension = Path.extension(path).toLowerCase();
    if (extension != 'ogg' && extension != 'mp3' && extension != 'wav') return null;

    final modIds = ModManager.getEnabledPsychModDirectories();
    var index = modIds.length;
    while (index-- > 0)
    {
      final source = findAudioSource(getIndex(modIds[index]), path);
      if (source != null) return source;
    }
    return null;
  }

  public static function listEnabledSongIds():Array<String>
  {
    final result:Array<String> = [];
    final modIds = ModManager.getEnabledPsychModDirectories();
    for (mod in modIds)
    {
      result.appendUnique(getIndex(mod).songIds);
    }

    return result;
  }

  public static function listEnabledCharacterIds():Array<String>
  {
    final result:Array<String> = [];
    final modIds = ModManager.getEnabledPsychModDirectories();
    for (modId in modIds)
    {
      result.appendUnique(getIndex(modId).characterIds);
    }

    result.sort(Reflect.compare);
    return result;
  }

  public static function getEnabledModFolderForSong(songId:String):Null<String>
  {
    final modIds = ModManager.getEnabledPsychModDirectories();
    var index = modIds.length;
    while (index-- > 0)
    {
      final modId = modIds[index];
      if (getIndex(modId).songIds.contains(songId)) return modId;
    }

    return null;
  }

  public static function listEnabledMods():Array<PsychModContentIndex>
  {
    final result:Array<PsychModContentIndex> = [];
    final modIds = ModManager.getEnabledPsychModDirectories();
    for (mod in modIds)
    {
      result.push(getIndex(mod));
    }
    result.sort(Reflect.compare);
    return result;
  }

  public static function listEnabledStoryLevelIds():Array<String>
  {
    final result:Array<String> = [];
    final modIds = ModManager.getEnabledPsychModDirectories();
    for (modId in modIds)
    {
      result.appendUnique(getIndex(modId).storyLevelIds);
    }

    result.sort(Reflect.compare);
    return result;
  }

  public static function listEnabledStageIds():Array<String>
  {
    final result:Array<String> = [];
    final modIds = ModManager.getEnabledPsychModDirectories();
    for (modId in modIds)
    {
      result.appendUnique(getIndex(modId).stageIds);
    }

    result.sort(Reflect.compare);
    return result;
  }

  public static function getBytes(modId:String, assetPath:String):Null<haxe.io.Bytes>
  {
    final path = normalizeAssetPath(assetPath);
    final index = getIndex(modId);

    if (index.texts.exists(path)) return haxe.io.Bytes.ofString(index.texts.get(path));

    final source = index.sources.get(path) ?? findAudioSource(index, path);
    return source != null ? File.getBytes(source) : null;
  }

  static function findAudioSource(index:PsychModContentIndex, assetPath:String):Null<String>
  {
    final path = normalizeAssetPath(assetPath);
    final exactSource = index.sources.get(path);
    if (exactSource != null) return exactSource;

    final normalizedPath = path.toLowerCase();
    final targetStem = Path.withoutExtension(normalizedPath);

    for (indexedPath in index.sources.keys())
    {
      final normalizedIndexedPath = indexedPath.toLowerCase();
      if (normalizedIndexedPath == normalizedPath) return index.sources.get(indexedPath);
    }

    for (indexedPath in index.sources.keys())
    {
      if (Path.withoutExtension(indexedPath.toLowerCase()) == targetStem) return index.sources.get(indexedPath);
    }

    return null;
  }

  static function getIndex(modId:String):PsychModContentIndex
  {
    #if FEATURE_MULTITHREADING
    indexMutex.acquire();
    try
    {
      final result = getOrCreateIndex(modId);
      indexMutex.release();
      return result;
    }
    catch (e:Dynamic)
    {
      indexMutex.release();
      throw e;
    }
    #else
    return getOrCreateIndex(modId);
    #end
  }

  static function getOrCreateIndex(modId:String):PsychModContentIndex
  {
    final cached = indexes.get(modId);
    if (cached != null) return cached;

    final index:PsychModContentIndex = {
      files: [],
      texts: new Map<String, String>(),
      sources: new Map<String, String>(),
      songIds: [],
      songIdsByName: new Map<String, String>(),
      characterIds: [],
      stageIds: [],
      storyLevelIds: [],
      songIdsByWeek: new Map<String, Array<String>>()
    };

    if (modId.length == 0 || modId == '.' || modId == '..' || modId.contains('/') || modId.contains('\\'))
    {
      indexes.set(modId, index);
      return index;
    }

    final modRoot = Path.join([ModManager.MOD_FOLDER, modId]);
    if (!FileSystem.isDirectory(modRoot))
    {
      indexes.set(modId, index);
      return index;
    }

    indexCharacters(index, modRoot);
    indexStages(index, modRoot);
    indexSongs(index, modRoot);
    indexWeeks(index, modRoot, modId);

    index.files.sort(Reflect.compare);
    indexes.set(modId, index);
    return index;
  }

  static function indexCharacters(index:PsychModContentIndex, modRoot:String):Void
  {
    final charactersRoot = Path.join([modRoot, 'characters']);
    if (!FileSystem.isDirectory(charactersRoot)) return;

    for (file in sortedEntries(charactersRoot))
    {
      if (Path.extension(file).toLowerCase() != 'json') continue;
      final sourcePath = Path.join([charactersRoot, file]);
      if (FileSystem.isDirectory(sourcePath)) continue;

      final id = Path.withoutExtension(file);
      final source = parseJson(sourcePath);
      if (source == null) continue;

      final image = readString(source, ['image']);
      if (image == null) continue;

      final imagePath = findImage(modRoot, image);
      if (imagePath == null) continue;

      final assetBase = 'gameplay/characters/$id/${id}';
      addText(index, '$assetBase.json', Json.stringify(convertCharacter(id, source, assetBase)));
      addImageAliases(index, assetBase, imagePath);
      indexCharacterIcon(index, modRoot, readString(source, ['healthicon']) ?? id);
      index.characterIds.push(id);
    }
  }

  static function convertCharacter(id:String, source:Dynamic, assetBase:String):Dynamic
  {
    final position = numberArray(Reflect.field(source, 'position'), [0, 0]);
    final cameraPosition = numberArray(Reflect.field(source, 'camera_position'), [0, 0]);
    final rawAnimations = arrayValue(Reflect.field(source, 'animations'));
    final animations:Array<Dynamic> = [];

    for (animation in rawAnimations)
    {
      final name = readString(animation, ['anim']);
      final prefix = readString(animation, ['name']);
      if (name == null || prefix == null) continue;

      final item:Dynamic = {
        name: name,
        prefix: prefix,
        frameRate: intValue(Reflect.field(animation, 'fps'), 24),
        looped: boolValue(Reflect.field(animation, 'loop'), false),
        offsets: numberArray(Reflect.field(animation, 'offsets'), [0, 0])
      };

      final indices = arrayValue(Reflect.field(animation, 'indices'));
      if (indices.length > 0) item.frameIndices = indices.map((value) -> intValue(value, 0));
      animations.push(item);
    }

    final healthIconId = readString(source, ['healthicon']) ?? id;
    final result:Dynamic = {
      version: Std.string(CharacterRegistry.CHARACTER_DATA_VERSION),
      name: readString(source, ['name']) ?? id,
      assetPath: assetBase,
      renderType: 'sparrow',
      scale: numberValue(Reflect.field(source, 'scale'), 1),
      healthIcon: {
        id: healthIconId,
        shouldBop: true,
        scale: 1,
        flipX: false,
        isPixel: boolValue(Reflect.field(source, 'no_antialiasing'), false),
        offsets: [0, 25]
      },
      offsets: position,
      cameraOffsets: cameraPosition,
      isPixel: boolValue(Reflect.field(source, 'no_antialiasing'), false),
      danceEvery: 1,
      singTime: numberValue(Reflect.field(source, 'sing_duration'), 4),
      animations: animations,
      startingAnimation: animations.length > 0 ? animations[0].name : 'idle',
      flipX: boolValue(Reflect.field(source, 'flip_x'), false)
    };

    return result;
  }

  static function indexStages(index:PsychModContentIndex, modRoot:String):Void
  {
    final stagesRoot = Path.join([modRoot, 'stages']);

    // First index actual Psych stage JSON files.
    if (FileSystem.isDirectory(stagesRoot))
    {
      for (file in sortedEntries(stagesRoot))
      {
        if (Path.extension(file).toLowerCase() != 'json') continue;

        final sourcePath = Path.join([stagesRoot, file]);
        if (FileSystem.isDirectory(sourcePath)) continue;

        final id = Path.withoutExtension(file);
        final source = parseJson(sourcePath);
        if (source == null) continue;

        final nativePath = 'gameplay/stages/$id/$id.json';

        addText(index, nativePath, Json.stringify(convertStage(id, source, modRoot, index)));

        if (!index.stageIds.contains(id)) index.stageIds.push(id);
      }
    }

    // Psych also allows stages to be built entirely in Lua/HScript.
    // Such stages still need a native registry entry so PlayState can load them.
    final scriptRoots = [
      stagesRoot,
      Path.join([modRoot, 'scripts', 'stages'])
    ];

    for (scriptRoot in scriptRoots)
    {
      if (!FileSystem.isDirectory(scriptRoot)) continue;

      for (file in sortedEntries(scriptRoot))
      {
        final extension = Path.extension(file).toLowerCase();

        if (!['lua', 'hx', 'hscript'].contains(extension)) continue;

        final id = Path.withoutExtension(file);

        // A JSON stage already provides the registry entry.
        if (index.stageIds.contains(id)) continue;

        final nativePath = 'gameplay/stages/$id/$id.json';

        // Build the equivalent of Psych's default/dummy stage data.
        addText(index, nativePath, Json.stringify(convertStage(id, {}, modRoot, index)));

        index.stageIds.push(id);
      }
    }
  }

  static function convertStage(id:String, source:Dynamic, modRoot:String, index:PsychModContentIndex):Dynamic
  {
    final stageDirectory = readString(source, ['directory']);
    final props:Array<Dynamic> = [];
    final isPixelStage = boolValue(Reflect.field(source, 'isPixelStage'), false);
    var propIndex = 0;

    final sourceObjects = arrayValue(Reflect.field(source, 'objects') ?? Reflect.field(source, 'sprites') ?? Reflect.field(source, 'props'));
    final hasPsychObjectLayout = Std.isOfType(Reflect.field(source, 'objects'), Array) && sourceObjects.length > 0;

    var boyfriendZIndex:Null<Int> = null;
    var opponentZIndex:Null<Int> = null;
    var girlfriendZIndex:Null<Int> = null;

    for (objectIndex in 0...sourceObjects.length)
    {
      final sourceProp = sourceObjects[objectIndex];
      final type = readString(sourceProp, ['type']) ?? (readString(sourceProp, ['image']) != null ? 'sprite' : '');

      switch (type)
      {
        case 'boyfriend' | 'boyfriendGroup':
          boyfriendZIndex ??= objectIndex;

        case 'dad' | 'dadGroup':
          opponentZIndex ??= objectIndex;

        case 'gf' | 'gfGroup':
          girlfriendZIndex ??= objectIndex;

        case 'square':
          var color = readString(sourceProp, ['color']) ?? 'FFFFFF';
          if (!color.startsWith('#')) color = '#$color';

          props.push({
            name: readString(sourceProp, ['name']) ?? 'psych-prop-$objectIndex',
            assetPath: color,
            position: numberArray(Reflect.field(sourceProp, 'position'), [
              numberValue(Reflect.field(sourceProp, 'x'), 0),
              numberValue(Reflect.field(sourceProp, 'y'), 0)
            ]),
            zIndex: objectIndex,
            isPixel: true,
            scale: Reflect.field(sourceProp, 'scale') ?? [1, 1],
            alpha: numberValue(Reflect.field(sourceProp, 'alpha'), 1),
            scroll: numberArray(Reflect.field(sourceProp, 'scroll'), [1, 1]),
            angle: numberValue(Reflect.field(sourceProp, 'angle'), 0),
            color: '#FFFFFF',
            blend: '',
            animType: 'sparrow',
            animations: [],
            startingAnimation: null,
            isAnimated: false,
            psychFilters: intValue(Reflect.field(sourceProp, 'filters'), 3)
          });

        case 'sprite' | 'animatedSprite':
          final image = readString(sourceProp, ['image']);
          if (image == null) continue;

          final imagePath = findImage(modRoot, image, stageDirectory);
          if (imagePath == null) continue;

          final assetPath = 'gameplay/stages/$id/psych-prop-$objectIndex';
          addImageAliases(index, assetPath, imagePath);

          final animations = convertAnimations(Reflect.field(sourceProp, 'animations'));

          final isAnimated = type == 'animatedSprite';

          props.push({
            name: readString(sourceProp, ['name']) ?? 'psych-prop-$objectIndex',
            assetPath: assetPath,
            position: numberArray(Reflect.field(sourceProp, 'position'), [
              numberValue(Reflect.field(sourceProp, 'x'), 0),
              numberValue(Reflect.field(sourceProp, 'y'), 0)
            ]),
            zIndex: objectIndex,
            isPixel: isPixelStage || !boolValue(Reflect.field(sourceProp, 'antialiasing'), true),
            flipX: boolValue(Reflect.field(sourceProp, 'flipX'), false),
            flipY: boolValue(Reflect.field(sourceProp, 'flipY'), false),
            scale: Reflect.field(sourceProp, 'scale') ?? [1, 1],
            alpha: numberValue(Reflect.field(sourceProp, 'alpha'), 1),
            scroll: numberArray(Reflect.field(sourceProp, 'scroll'), [1, 1]),
            angle: numberValue(Reflect.field(sourceProp, 'angle'), 0),
            color: normalizePsychColor(readString(sourceProp, ['color']) ?? 'FFFFFF'),
            blend: '',
            animType: isAnimated ? detectAnimationType(imagePath) : 'sparrow',
            animations: animations,
            startingAnimation: isAnimated ? (readString(sourceProp, ['firstAnimation']) ?? (animations.length > 0 ? animations[0].name : null)) : null,
            isAnimated: isAnimated,
            psychFilters: intValue(Reflect.field(sourceProp, 'filters'), 3)
          });

        default:
          // Unknown object type. Leave it out rather than treating it as a sprite.
      }
    }

    final boyfriend = numberArray(Reflect.field(source, 'boyfriend'), [770, 100]);
    final opponent = numberArray(Reflect.field(source, 'opponent'), [100, 100]);
    final hideGirlfriend = boolValue(Reflect.field(source, 'hide_girlfriend'), false);
    final girlfriend = hideGirlfriend ? [-10000.0, 0.0] : numberArray(Reflect.field(source, 'girlfriend'), [400, 130]);
    final result:Dynamic = {
      version: Std.string(StageRegistry.STAGE_DATA_VERSION),
      name: readString(source, ['name']) ?? id,
      props: props,
      characters: {
        bf: {
          zIndex: boyfriendZIndex ?? (hasPsychObjectLayout ? 0 : 2),
          scale: 1,
          position: boyfriend,
          cameraOffsets: numberArray(Reflect.field(source, 'camera_boyfriend'), [0, 0]),
          alpha: !hasPsychObjectLayout || boyfriendZIndex != null ? 1 : 0,
          positionIsTopLeft: true,
        },
        dad: {
          zIndex: opponentZIndex ?? (hasPsychObjectLayout ? 0 : 1),
          scale: 1,
          position: opponent,
          cameraOffsets: numberArray(Reflect.field(source, 'camera_opponent'), [0, 0]),
          alpha: !hasPsychObjectLayout || opponentZIndex != null ? 1 : 0,
          positionIsTopLeft: true,
        },
        gf: {
          zIndex: girlfriendZIndex ?? 0,
          scale: 1,
          position: girlfriend,
          cameraOffsets: numberArray(Reflect.field(source, 'camera_girlfriend'), [0, 0]),
          scroll: [0.95, 0.95],
          alpha: (!hideGirlfriend && (!hasPsychObjectLayout || girlfriendZIndex != null)) ? 1 : 0,
          positionIsTopLeft: true,
        }
      },
      cameraZoom: numberValue(Reflect.field(source, 'defaultZoom'), 0.9),
      directory: 'shared'
    };

    return result;
  }

  static function normalizePsychColor(color:String):String
  {
    return color.startsWith('#') ? color : '#$color';
  }

  static function detectAnimationType(imagePath:String):String
  {
    final base = Path.withoutExtension(imagePath);

    // Match Psych 1.0.4's atlas selection order.
    if (FileSystem.exists('$base.xml')) return 'sparrow';
    if (FileSystem.exists('$base.json')) return 'texturepacker';
    if (FileSystem.exists('$base.txt')) return 'packer';

    return 'sparrow';
  }

  static function convertAnimations(value:Dynamic):Array<Dynamic>
  {
    final result:Array<Dynamic> = [];
    for (animation in arrayValue(value))
    {
      final name = readString(animation, ['anim', 'name']);
      final prefix = readString(animation, ['name', 'anim', 'prefix']);
      if (name == null || prefix == null) continue;

      final item:Dynamic = {
        name: name,
        prefix: prefix,
        frameRate: intValue(Reflect.field(animation, 'fps'), 24),
        looped: boolValue(Reflect.field(animation, 'loop'), false),
        offsets: numberArray(Reflect.field(animation, 'offsets'), [0, 0])
      };

      final indices = arrayValue(Reflect.field(animation, 'indices'));

      if (indices.length > 0)
      {
        item.frameIndices = indices.map((value) -> intValue(value, 0));
      }

      result.push(item);
    }
    return result;
  }

  static function indexSongs(index:PsychModContentIndex, modRoot:String):Void
  {
    final dataRoot = Path.join([modRoot, 'data']);
    if (!FileSystem.isDirectory(dataRoot)) return;

    for (songId in sortedEntries(dataRoot))
    {
      final songRoot = Path.join([dataRoot, songId]);
      if (!FileSystem.isDirectory(songRoot)) continue;

      final charts:Array<PsychChartFile> = [];
      for (file in sortedEntries(songRoot))
      {
        if (Path.extension(file).toLowerCase() != 'json') continue;
        final sourcePath = Path.join([songRoot, file]);
        if (FileSystem.isDirectory(sourcePath)) continue;

        final document = parseJson(sourcePath);
        if (document == null) continue;
        final songData:Dynamic = chartSongData(document);
        if (songData == null || !Std.isOfType(Reflect.field(songData, 'notes'), Array)) continue;

        charts.push({
          difficulty: difficultyFromFilename(songId, file),
          song: songData,
          document: document
        });
      }

      if (charts.length == 0) continue;
      charts.sort((a, b) -> Reflect.compare(a.difficulty, b.difficulty));
      indexSong(index, modRoot, songId, charts);
    }
  }

  static function indexSong(index:PsychModContentIndex, modRoot:String, id:String, charts:Array<PsychChartFile>):Void
  {
    final convertedCharts:Array<MoonChartSong> = [];
    final convertedSources:Array<PsychChartFile> = [];
    for (chart in charts)
    {
      try
      {
        convertedCharts.push(MoonChartImporter.importPsychJson(Json.stringify(chart.document), chart.difficulty, id));
        convertedSources.push(chart);
      }
      catch (e:Dynamic)
      {
        final stack = haxe.CallStack.toString(haxe.CallStack.exceptionStack());

        trace(' ERROR '.error() + 'Failed to convert Psych chart "$id" (${chart.difficulty}): ' + Std.string(e) + '\n' + stack);
      }
    }

    if (convertedCharts.length == 0) return;

    final firstSong = convertedSources[0].song;
    final difficulties:Array<String> = [];
    final chartNotes:Dynamic = {};
    final scrollSpeed:Dynamic = {};
    final firstConverted = convertedCharts[0];
    final timeChanges = [for (change in firstConverted.metadata.timeChanges) {
      t: change.timeStamp,
      bpm: change.bpm,
      n: change.timeSignatureNum,
      d: change.timeSignatureDen,
      bt: change.beatTuplets
    }];
    var stageId = readString(firstSong, ['stage']) ?? Constants.DEFAULT_STAGE;

    for (i in 0...convertedSources.length)
    {
      final difficulty = convertedSources[i].difficulty;
      final converted = convertedCharts[i];
      var convertedNotes = converted.chart.notes.get(difficulty);
      if (convertedNotes == null)
      {
        final availableDifficulties = [for (key in converted.chart.notes.keys()) key];
        if (availableDifficulties.length > 0) convertedNotes = converted.chart.notes.get(availableDifficulties[0]);
      }

      if (!difficulties.contains(difficulty)) difficulties.push(difficulty);
      Reflect.setField(chartNotes, difficulty, [for (note in convertedNotes ?? []) {
        t: note.time,
        d: note.data,
        l: note.length,
        k: note.kind
      }]);
      Reflect.setField(scrollSpeed, difficulty, converted.chart.scrollSpeed.get(difficulty) ?? 1);
    }

    final player = firstConverted.metadata.playData.characters.player;
    final opponent = firstConverted.metadata.playData.characters.opponent;
    final girlfriend = firstConverted.metadata.playData.characters.girlfriend;
    final title = readString(firstSong, ['song']) ?? id;

    final metadata:Dynamic = {
      version: Std.string(SongRegistry.SONG_METADATA_VERSION),
      songName: title,
      artist: firstConverted.metadata.artist,
      charter: firstConverted.metadata.charter ?? 'Unknown',
      generatedBy: SongRegistry.DEFAULT_GENERATEDBY,
      timeFormat: 'ms',
      timeChanges: timeChanges,
      playData: {
        difficulties: difficulties,
        characters: {
          player: player,
          girlfriend: girlfriend,
          opponent: opponent
        },
        stage: stageId,
        noteStyle: firstConverted.metadata.playData.noteStyle,
        ratings: {
        }
      }
    };

    final chart:Dynamic = {
      version: Std.string(SongRegistry.SONG_CHART_DATA_VERSION),
      generatedBy: SongRegistry.DEFAULT_GENERATEDBY,
      scrollSpeed: scrollSpeed,
      events: [for (event in firstConverted.chart.events) {
        t: event.time,
        e: event.eventKind,
        v: event.value
      }],
      notes: chartNotes
    };

    final nativeRoot = 'gameplay/songs/$id/$id';
    addText(index, '$nativeRoot-metadata.json', Json.stringify(metadata));
    addText(index, '$nativeRoot-chart.json', Json.stringify(chart));
    indexSongAudio(index, modRoot, id, boolValue(Reflect.field(firstSong, 'needsVoices'), true));
    index.songIds.push(id);
    index.songIdsByName.set(normalizePsychSongName(id), id);
    index.songIdsByName.set(normalizePsychSongName(title), id);
  }

  static function indexWeeks(index:PsychModContentIndex, modRoot:String, modId:String):Void
  {
    final seenWeekIds:Array<String> = [];
    for (relativeRoot in ['weeks', 'data/weeks'])
    {
      final weeksRoot = Path.join([modRoot, relativeRoot]);
      if (!FileSystem.isDirectory(weeksRoot)) continue;

      for (file in sortedEntries(weeksRoot))
      {
        if (Path.extension(file).toLowerCase() != 'json') continue;
        final weekId = Path.withoutExtension(file);
        if (seenWeekIds.contains(weekId)) continue;
        seenWeekIds.push(weekId);

        final week = parseJson(Path.join([weeksRoot, file]));
        if (week == null || boolValue(Reflect.field(week, 'hideStoryMode'), false)) continue;

        final songIds:Array<String> = [];
        for (weekSong in arrayValue(Reflect.field(week, 'songs')))
        {
          final songName = weekSongName(weekSong);
          if (songName == null) continue;

          final songId = index.songIdsByName.get(normalizePsychSongName(songName));
          if (songId != null && !songIds.contains(songId)) songIds.push(songId);
        }

        if (songIds.length == 0)
        {
          final requestedSongs = arrayValue(Reflect.field(week, 'songs')).map((song) -> weekSongName(song) ?? '<unknown>');

          trace(' [Psych Loader] '.info() + ' Skipping "$modId/$weekId": none of its songs matched imported charts.\nSongs: ${requestedSongs.join(", ")}');
          continue;
        }

        final storyId = storyLevelId(modId, weekId);
        final storyName = readString(week, ['storyName']) ?? weekId;
        index.songIdsByWeek.set(storyId, songIds);
        addText(index, 'ui/story-mode/levels/$storyId.json', Json.stringify({
          version: Std.string(LevelRegistry.LEVEL_DATA_VERSION),
          name: storyName,
          weekName: weekId,
          titleAsset: 'ui/story-mode/levels/$storyId',
          props: [],
          songs: songIds,
          background: '#F9CF51'
        }));
        index.storyLevelIds.push(storyId);
      }
    }
  }

  static function weekSongName(weekSong:Dynamic):Null<String>
  {
    if (Std.isOfType(weekSong, String)) return Std.string(weekSong);

    if (Std.isOfType(weekSong, Array))
    {
      final songData = arrayValue(weekSong);
      if (songData.length == 0 || songData[0] == null) return null;
      return Std.string(songData[0]);
    }

    return readString(weekSong, ['song', 'songName', 'name']);
  }

  static function storyLevelId(modId:String, weekId:String):String
  {
    final safeModId = ~/[^a-z0-9_-]+/g.replace(modId.toLowerCase(), '-');
    final safeWeekId = ~/[^a-z0-9_-]+/g.replace(weekId.toLowerCase(), '-');

    return 'psych::$safeModId::$safeWeekId';
  }

  static function normalizePsychSongName(value:String):String
  {
    return ~/[^a-z0-9]/g.replace(value.toLowerCase(), '');
  }

  static function indexSongAudio(index:PsychModContentIndex, modRoot:String, id:String, needsVoices:Bool):Void
  {
    final sourceDir = Path.join([modRoot, 'songs', id]);
    if (!FileSystem.isDirectory(sourceDir)) return;

    final targetPrefix = 'gameplay/songs/$id';
    for (file in sortedEntries(sourceDir))
    {
      final source = Path.join([sourceDir, file]);
      if (FileSystem.isDirectory(source)) continue;
      final extension = Path.extension(file).toLowerCase();
      if (extension == 'ogg' || extension == 'mp3' || extension == 'wav')
      {
        if (!needsVoices && file.toLowerCase().startsWith('voices')) continue;
        addSource(index, '$targetPrefix/$file', source);
      }
    }
  }

  static function findImage(modRoot:String, image:String, ?directory:String):Null<String>
  {
    var stem = image.trim().replace('\\', '/');

    while (stem.startsWith('/'))
    {
      stem = stem.substring(1);
    }

    if (stem.startsWith('assets/')) stem = stem.substring('assets/'.length);
    if (stem.startsWith('images/')) stem = stem.substring('images/'.length);

    stem = Path.withoutExtension(stem);

    var stageDirectory = directory == null ? '' : directory.trim().replace('\\', '/');

    while (stageDirectory.startsWith('/'))
    {
      stageDirectory = stageDirectory.substring(1);
    }

    if (stageDirectory.startsWith('assets/')) stageDirectory = stageDirectory.substring('assets/'.length);
    if (stageDirectory.startsWith('images/')) stageDirectory = stageDirectory.substring('images/'.length);

    final candidates:Array<String> = [];

    if (stageDirectory != '')
    {
      candidates.push(Path.join([modRoot, 'images', stageDirectory, '$stem.png']));
      candidates.push(Path.join([
        modRoot,
        'assets',
        stageDirectory,
        'images',
        '$stem.png'
      ]));
    }

    candidates.push(Path.join([modRoot, 'images', '$stem.png']));
    candidates.push(Path.join([modRoot, 'assets', 'images', '$stem.png']));
    candidates.push(Path.join([modRoot, '$stem.png']));

    for (candidate in candidates)
    {
      if (FileSystem.exists(candidate) && !FileSystem.isDirectory(candidate))
      {
        return candidate;
      }
    }

    return null;
  }

  static function addImageAliases(index:PsychModContentIndex, assetBase:String, sourcePng:String):Void
  {
    addSource(index, '$assetBase.png', sourcePng);
    for (extension in ['xml', 'json', 'txt'])
    {
      final sidecar = Path.withoutExtension(sourcePng) + '.$extension';

      if (FileSystem.exists(sidecar))
      {
        addSource(index, '$assetBase.$extension', sidecar);
      }
    }
  }

  static function addText(index:PsychModContentIndex, assetPath:String, text:String):Void
  {
    final path = normalizeAssetPath(assetPath);
    final file = 'assets/$path';
    if (!index.files.contains(file)) index.files.push(file);
    index.texts.set(path, text);
  }

  static function addSource(index:PsychModContentIndex, assetPath:String, source:String):Void
  {
    final path = normalizeAssetPath(assetPath);
    final file = 'assets/$path';
    if (!index.files.contains(file)) index.files.push(file);
    index.sources.set(path, source);
  }

  static function chartSongData(document:Dynamic):Null<Dynamic>
  {
    final nested:Dynamic = Reflect.field(document, 'song');
    if (nested != null && !Std.isOfType(nested, String)) return nested;
    return document;
  }

  static function difficultyFromFilename(songId:String, filename:String):String
  {
    final base = Path.withoutExtension(filename).toLowerCase();
    final id = songId.toLowerCase();
    if (base == id || base == 'song') return 'normal';

    for (prefix in [id, 'song'])
    {
      if (base.startsWith('$prefix-')) return normalizeDifficulty(base.substring(prefix.length + 1));
      if (base.startsWith('${prefix}_')) return normalizeDifficulty(base.substring(prefix.length + 1));
    }

    switch (base)
    {
      case 'easy' | 'normal' | 'hard' | 'erect' | 'nightmare':
        return normalizeDifficulty(base);
    }

    return 'normal';
  }

  static function normalizeDifficulty(difficulty:String):String
  {
    final normalized = difficulty.replace('_', '-');
    return normalized == '' ? 'normal' : normalized;
  }

  static function parseJson(path:String):Null<Dynamic>
  {
    try
    {
      return Json.parse(File.getContent(path));
    }
    catch (e:Dynamic)
    {
      trace('Failed to parse Psych mod data "$path": ${Std.string(e)}');
      return null;
    }
  }

  static function sortedEntries(path:String):Array<String>
  {
    final result = FileSystem.readDirectory(path);
    result.sort(Reflect.compare);
    return result;
  }

  static function readString(source:Dynamic, fields:Array<String>):Null<String>
  {
    if (source == null) return null;
    for (field in fields)
    {
      final value:Dynamic = Reflect.field(source, field);
      if (value != null && Std.string(value).trim() != '') return Std.string(value).trim();
    }
    return null;
  }

  static function arrayValue(value:Dynamic):Array<Dynamic>
  {
    return Std.isOfType(value, Array) ? cast value : [];
  }

  static function numberArray(value:Dynamic, fallback:Array<Float>):Array<Float>
  {
    final values = arrayValue(value);
    if (values.length < 2) return fallback.copy();
    return [
      numberValue(values[0], fallback[0]),
      numberValue(values[1], fallback[1])
    ];
  }

  static function numberValue(value:Dynamic, fallback:Float):Float
  {
    if (value == null) return fallback;
    final parsed = Std.parseFloat(Std.string(value));
    return Math.isNaN(parsed) ? fallback : parsed;
  }

  static function intValue(value:Dynamic, fallback:Int):Int
  {
    if (value == null) return fallback;
    final parsed = Std.parseInt(Std.string(value));
    return parsed == null ? fallback : parsed;
  }

  static function boolValue(value:Dynamic, fallback:Bool):Bool
  {
    return value == null ? fallback : value == true;
  }

  static function normalizeAssetPath(path:String):String
  {
    var result = Path.normalize(path).replace('\\', '/');
    while (result.startsWith('/'))
      result = result.substring(1);
    if (result.startsWith('assets/')) result = result.substring('assets/'.length);
    return result;
  }
}

private typedef PsychChartFile =
{
  var difficulty:String;
  var song:Dynamic;
  var document:Dynamic;
}

private typedef PsychModContentIndex =
{
  var files:Array<String>;
  var texts:Map<String, String>;
  var sources:Map<String, String>;
  var songIds:Array<String>;
  var songIdsByName:Map<String, String>;
  var characterIds:Array<String>;
  var stageIds:Array<String>;
  var storyLevelIds:Array<String>;
  var songIdsByWeek:Map<String, Array<String>>;
}
#end
