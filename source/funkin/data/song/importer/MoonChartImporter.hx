package funkin.data.song.importer;

import funkin.data.song.SongData.SongChartData;
import funkin.data.song.SongData.SongEventData;
import funkin.data.song.SongData.SongMetadata;
import funkin.data.song.SongData.SongNoteData;
import funkin.data.song.SongData.SongOffsets;
import funkin.data.song.SongData.SongTimeChange;
import funkin.data.song.SongRegistry;
import funkin.util.Constants;
import haxe.Json;
import haxe.io.Path;
import moonchart.Moonchart;
import moonchart.backend.FormatData.Format;
import moonchart.backend.FormatData.FormatData;
import moonchart.backend.FormatDetector;
import moonchart.backend.Util;
import moonchart.formats.BasicFormat.DynamicFormat;
import moonchart.formats.fnf.FNFVSlice;
import moonchart.formats.fnf.legacy.FNFPsych;

typedef MoonChartSong =
{
  metadata:SongMetadata,
  chart:SongChartData
}

/**
 * Because why stop at just psych and v-slice?
 * This is the moochart bridge that will handle all chart loading non-native to V-Slice
 * And because i need an excuse to actually use moonchart lmao
 */
class MoonChartImporter
{
  static function ensureInitialized():Void
  {
    if (!FormatDetector.initialized) Moonchart.init();
  }

  public static function importFile(path:String, ?fallbackTitle:String):MoonChartSong
  {
    return importFiles([path], fallbackTitle);
  }

  public static function importFiles(paths:Array<String>, ?fallbackTitle:String):MoonChartSong
  {
    ensureInitialized();
    if (paths == null || paths.length == 0) throw 'No chart file was selected';
    if (paths.length > 2) throw 'WHOW WHOW WHOW! ONE FILE AT A TIME, PAL!';

    final orderedPaths = paths.copy();
    var onlyJsonFiles = orderedPaths.length > 1;
    for (path in orderedPaths)
    {
      if (Path.extension(path).toLowerCase() != 'json') onlyJsonFiles = false;
    }

    if (onlyJsonFiles)
    {
      var metadataPath:Null<String> = null;
      for (path in orderedPaths)
      {
        if (StringTools.contains(Util.getText(path), '"playData":'))
        {
          metadataPath = path;
          break;
        }
      }

      if (metadataPath != null)
      {
        orderedPaths.remove(metadataPath);
        orderedPaths.push(metadataPath);
      }
    }

    final format = FormatDetector.findFormat(orderedPaths);
    final formatData = FormatDetector.getFormatData(format);
    if (formatData.findMeta != null && orderedPaths.length > 1)
    {
      final metadataPath = formatData.findMeta(orderedPaths);
      if (metadataPath != null && orderedPaths.contains(metadataPath))
      {
        orderedPaths.remove(metadataPath);
        orderedPaths.push(metadataPath);
      }
    }

    final source = FormatDetector.instanceFromFiles(orderedPaths);
    final title = fallbackTitle ?? haxe.io.Path.withoutExtension(haxe.io.Path.withoutDirectory(orderedPaths[0]));
    return importFormat(source, title);
  }

  public static function importPsychJson(chartJson:String, difficulty:String, ?fallbackTitle:String):MoonChartSong
  {
    ensureInitialized();
    final psychChart = new FNFPsych().fromJson(chartJson, null, difficulty);
    return importFormat(cast psychChart, fallbackTitle);
  }

  public static function importFormat(source:DynamicFormat, ?fallbackTitle:String):MoonChartSong
  {
    final vSlice = new FNFVSlice().fromFormat(source);
    if (vSlice.data == null) throw 'Couldn\'t generate chart data for ${FormatDetector.getInstanceFormat(source)}: Data is Null!';
    if (vSlice.meta == null) throw 'Couldn\'t generate song metadata for ${FormatDetector.getInstanceFormat(source)}: Metadata is Null!';

    final nativeMetadata = new SongMetadata(
      nonEmpty(vSlice.meta.songName, fallbackTitle ?? Moonchart.DEFAULT_TITLE),
      nonEmpty(vSlice.meta.artist, Moonchart.DEFAULT_ARTIST),
      vSlice.meta.charter
    );
    nativeMetadata.timeChanges = [];
    for (change in vSlice.meta.timeChanges ?? [])
    {
      nativeMetadata.timeChanges.push(new SongTimeChange(change.t, change.bpm, change.d ?? 4, 4, null, [change.n ?? 4]));
    }
    if (nativeMetadata.timeChanges.length == 0) nativeMetadata.timeChanges.push(new SongTimeChange(0, 100));

    final playData = vSlice.meta.playData;
    if (playData != null)
    {
      nativeMetadata.playData.album = playData.album;
      nativeMetadata.playData.previewStart = playData.previewStart;
      nativeMetadata.playData.previewEnd = playData.previewEnd;
      nativeMetadata.playData.stage = nonEmpty(playData.stage, 'mainStage');
      nativeMetadata.playData.noteStyle = nonEmpty(playData.noteStyle, Constants.DEFAULT_NOTE_STYLE);
      nativeMetadata.playData.songVariations = (playData.songVariations ?? []).copy();

      final characters = playData.characters;
      if (characters != null)
      {
        nativeMetadata.playData.characters.player = nonEmpty(characters.player, 'bf');
        nativeMetadata.playData.characters.opponent = nonEmpty(characters.opponent, 'dad');
        nativeMetadata.playData.characters.girlfriend = nonEmpty(characters.girlfriend, 'gf');
        nativeMetadata.playData.characters.instrumental = characters.instrumental ?? '';
        nativeMetadata.playData.characters.altInstrumentals = (characters.altInstrumentals ?? []).copy();
        nativeMetadata.playData.characters.opponentVocals = characters.opponentVocals?.copy() ?? [nativeMetadata.playData.characters.opponent];
        nativeMetadata.playData.characters.playerVocals = characters.playerVocals?.copy() ?? [nativeMetadata.playData.characters.player];
      }

      if (playData.ratings != null)
      {
        for (difficulty => rating in playData.ratings.resolve()) nativeMetadata.playData.ratings.set(difficulty, rating);
      }
    }

    final offsets = vSlice.meta.offsets;
    if (offsets != null)
    {
      final nativeOffsets = nativeMetadata.offsets ?? new SongOffsets();
      nativeOffsets.instrumental = offsets.instrumental ?? 0;
      if (offsets.vocals != null)
      {
        for (character => offset in offsets.vocals.resolve()) nativeOffsets.vocals.set(character, offset);
      }
      nativeMetadata.offsets = nativeOffsets;
    }

    final noteData:Map<String, Array<SongNoteData>> = [];
    final scrollSpeeds:Map<String, Float> = [];
    for (difficulty => notes in vSlice.data.notes.resolve())
    {
      noteData.set(difficulty, [for (note in notes) new SongNoteData(note.t, note.d, note.l ?? 0, note.k ?? '')]);
      scrollSpeeds.set(difficulty, vSlice.data.scrollSpeed.get(difficulty) ?? 1);
    }

    nativeMetadata.playData.difficulties = [for (difficulty in noteData.keys()) difficulty];
    if (nativeMetadata.playData.difficulties.length == 0) nativeMetadata.playData.difficulties = playData?.difficulties?.copy() ?? [Constants.DEFAULT_DIFFICULTY];

    final events:Array<SongEventData> = [];
    for (event in vSlice.data.events ?? []) events.push(new SongEventData(event.t, event.e, event.v));

    return {
      metadata: nativeMetadata,
      chart: new SongChartData(scrollSpeeds, events, noteData)
    };
  }

  public static function exportToFormat(chart:SongChartData, metadata:SongMetadata, format:Format, outputDirectory:String):Dynamic
  {
    ensureInitialized();
    final vSlice = new FNFVSlice().fromJson(Json.stringify(buildVSliceChart(chart)), Json.stringify(buildVSliceMetadata(metadata)));
    final target:DynamicFormat = FormatDetector.createFormatInstance(format);
    target.fromFormat(cast vSlice);
    return target.save(outputDirectory);
  }

  public static function getFormats():Array<FormatData>
  {
    ensureInitialized();
    return[for (format in FormatDetector.getList()) FormatDetector.getFormatData(format)];
  }

  static function buildVSliceChart(chart:SongChartData):Dynamic
  {
    final notes:Dynamic = {};
    for (difficulty => difficultyNotes in chart.notes)
    {
      Reflect.setField(notes, difficulty, [for (note in difficultyNotes) {
        t: note.time,
        d: note.data,
        l: note.length,
        k: note.kind
      }]);
    }

    final scrollSpeed:Dynamic = {};
    for (difficulty => speed in chart.scrollSpeed) Reflect.setField(scrollSpeed, difficulty, speed);

    final events = [for (event in chart.events) {
      t: event.time,
      e: event.eventKind,
      v: event.value
    }];

    return {
      version: SongRegistry.SONG_CHART_DATA_VERSION.toString(),
      generatedBy: SongRegistry.DEFAULT_GENERATEDBY,
      scrollSpeed: scrollSpeed,
      notes: notes,
      events: events
    };
  }

  static function buildVSliceMetadata(metadata:SongMetadata):Dynamic
  {
    final timeChanges = (metadata.timeChanges ?? []).map(change -> {
      t: change.timeStamp,
      bpm: change.bpm,
      n: change.beatTuplets != null && change.beatTuplets.length > 0 ? change.beatTuplets[0] : 4,
      d: change.timeSignatureNum
    });
    if (timeChanges.length == 0) timeChanges.push({
      t: 0.0,
      bpm: 100.0,
      n: 4,
      d: 4
    });

    final ratings:Dynamic = {};
    for (difficulty => rating in metadata.playData.ratings) Reflect.setField(ratings, difficulty, rating);

    final characters = metadata.playData.characters;
    final offsets = metadata.offsets;
    final vocalOffsets = mapToObject(offsets?.vocals);
    final altInstrumentalOffsets = mapToObject(offsets?.altInstrumentals);

    return {
      version: SongRegistry.SONG_METADATA_VERSION.toString(),
      generatedBy: SongRegistry.DEFAULT_GENERATEDBY,
      songName: metadata.songName,
      artist: metadata.artist,
      charter: metadata.charter ?? '',
      timeFormat: 'ms',
      looped: metadata.looped,
      offsets: {
        instrumental: offsets?.instrumental ?? 0,
        vocals: vocalOffsets,
        altInstrumentals: altInstrumentalOffsets,
        altVocals: {
        }
      },
      timeChanges: timeChanges,
      playData: {
        album: metadata.playData.album ?? Moonchart.DEFAULT_ALBUM,
        previewStart: Std.int(metadata.playData.previewStart),
        previewEnd: Std.int(metadata.playData.previewEnd),
        ratings: ratings,
        stage: metadata.playData.stage,
        difficulties: metadata.playData.difficulties.copy(),
        songVariations: metadata.playData.songVariations.copy(),
        noteStyle: metadata.playData.noteStyle,
        characters: {
          player: characters.player,
          opponent: characters.opponent,
          girlfriend: characters.girlfriend,
          instrumental: characters.instrumental,
          altInstrumentals: characters.altInstrumentals.copy(),
          opponentVocals: characters.opponentVocals?.copy() ?? [],
          playerVocals: characters.playerVocals?.copy() ?? []
        }
      }
    };
  }

  static function nonEmpty(value:Null<String>, fallback:String):String
  {
    return value == null || value.length == 0 ? fallback : value;
  }

  static function mapToObject<T>(map:Null<Map<String, T>>):Dynamic
  {
    final result:Dynamic = {};
    if (map != null)
    {
      for (key => value in map) Reflect.setField(result, key, value);
    }
    return result;
  }
}
