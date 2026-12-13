package funkin.play.event.psych;

// Things for character loading
import funkin.data.character.CharacterRegistry;
import funkin.assets.Assets.AssetType;
import funkin.assets.Paths.AssetPath;
// Data from the chart
import funkin.data.song.SongData.SongEventData;
// Data from the event schema
import funkin.data.event.SongEventSchema;
import funkin.data.event.SongEventSchema.SongEventFieldType;
// Event specific imports.
import funkin.play.character.BaseCharacter;
import funkin.play.PlayState;

/**
 * This event will change the specified character.
 *
 * Example: Change dad to Week 4 BF
 * ```json
 * {
 *   "e": "Change Character",
 *   "v": {
 *    "value1": "dad",
 *    "value2": "bf-car"
 *  }
 * }
 * ```
 *
 * Example: Change gf to Skid & Pump.
 * ```json
 * {
 *   "e": "Change Character",
 *   "v": {
 *    "value1": "gf",
 *    "value2": "spookykids"
 *   }
 * }
 * ```
 */
class ChangeCharacterSongEvent extends SongEvent
{
  public function new()
  {
    // Needs to be like this, otherwise it wont be recognized
    super('Change Character', {
      processOldEvents: true
    });
  }

  public override function getTitle():String
  {
    return 'Change Character';
  }

  public override function handleEvent(data:SongEventData):Void
  {
    if (PlayState.instance == null || PlayState.instance.currentStage == null) return;

    final currentStage = PlayState.instance.currentStage;
    final target = getTarget(data);
    final newCharacterId:Null<String> = getEventValue(data, 'value2');

    if (target == null || newCharacterId == null || newCharacterId.trim() == '') return;

    final targetType = target.characterType;

    if (target.characterId == newCharacterId) return;

    // Preload the replacement character.
    if (!currentStage.preloadCharacter(newCharacterId, targetType)) return;

    final lastAlpha:Float = target.alpha;

    target.alpha = 0.00001;
    target.shader = null;

    currentStage.changeCharacter(target, newCharacterId, targetType);

    target.alpha = lastAlpha;

    trace(' INFO '.info() + ' Changed ${target.characterId} to $newCharacterId.');
  }

  public override function getEventSchema():SongEventSchema
  {
    return new SongEventSchema([
      {
        name: "VALUE_1",
        title: "Value 1",
        type: SongEventFieldType.STRING,
        defaultValue: "",
      },
      {
        name: "VALUE_2",
        title: "Value 2",
        type: SongEventFieldType.STRING,
        defaultValue: "",
      }
    ]);
  }

  static function getEventValue(data:SongEventData, key:String):Null<String>
  {
    return switch (key)
    {
      case 'value1':
        data.getString('value1') ?? data.getString('VALUE_1');

      case 'value2':
        data.getString('value2') ?? data.getString('VALUE_2');

      default:
        data.getString(key);
    };
  }

  /**
   * Get the sprite which this PlayAnimation event will target.
   *
   * @param data The song data for the event.
   * @return The sprite to target, or `null` if the target is invalid.
   */
  public function getTarget(data:SongEventData):Null<BaseCharacter>
  {
    if (PlayState.instance == null || PlayState.instance.currentStage == null) return null;

    final targetName = (getEventValue(data, 'value1') ?? 'boyfriend').trim().toLowerCase();
    final stage = PlayState.instance.currentStage;

    return switch (targetName)
    {
      case 'dad' | 'opponent' | '1':
        stage.getDad();

      case 'gf' | 'girlfriend' | '2':
        stage.getGirlfriend();

      case 'bf' | 'boyfriend' | 'player' | '0' | '':
        stage.getBoyfriend();

      default:
        trace(' WARNING '.warning() + ': Unknown Change Character target: $targetName');
        null;
    }
  }

  override public function queryAssets(type:AssetType, data:SongEventData):Array<AssetPath>
  {
    final characterId = getEventValue(data, 'value2');

    if (characterId == null || characterId.trim() == '') return [];

    return CharacterRegistry.instance.queryAssets(type, characterId);
  }
}
