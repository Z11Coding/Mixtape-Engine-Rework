package funkin.play.event.psych;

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
    final newCharacterId:Null<String> = data.getString('value2');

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
  }

  public override function getEventSchema():SongEventSchema
  {
    return new SongEventSchema([
      {
        name: "value1",
        title: "Value 1",
        type: SongEventFieldType.STRING,
        defaultValue: "",
      },
      {
        name: "value2",
        title: "Value 2",
        type: SongEventFieldType.STRING,
        defaultValue: "",
      }
    ]);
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

    final targetName = (data.getString('value1') ?? 'boyfriend').trim().toLowerCase();
    final stage = PlayState.instance.currentStage;

    return switch (targetName)
    {
      case 'dad' | 'opponent' | '2':
        stage.getDad();

      case 'gf' | 'girlfriend' | '1':
        stage.getGirlfriend();

      default:
        stage.getBoyfriend();
    }
  }
}
