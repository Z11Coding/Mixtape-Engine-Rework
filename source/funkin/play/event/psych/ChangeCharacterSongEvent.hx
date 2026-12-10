package funkin.play.event.psych;

// Data from the chart
import funkin.data.song.SongData.SongEventData;
// Data from the event schema
import funkin.data.event.SongEventSchema;
import funkin.data.event.SongEventSchema.SongEventFieldType;
// Event specific imports.
import funkin.graphics.FunkinCamera;
import haxe.DynamicAccess;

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
    // Does nothing if there is no PlayState camera or stage.
    if (PlayState.instance == null || PlayState.instance.currentStage == null) return;

    var value1:Null<String> = data.getString('value1');
		var value2:Null<String> = data.getString('value2');
    var target:Null<BaseCharacter> = getTarget(data);
    var targetType = target.characterType;
    var currentStage = PlayState.instance.currentStage;

    if(target.id != value2) {
      if(!currentStage.characters.exists(value2)) {
        currentStage.preloadCharacter(value2, targetType);
      }

      var oldChar = target;
      var lastAlpha:Float = target.alpha;
      target.alpha = 0.00001;
      target.shader = null;
      currentStage.changeCharacter(target, value2, targetType);
      target.alpha = lastAlpha;
    }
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
    // Does nothing if there is no PlayState camera or stage.
    if (PlayState.instance == null || PlayState.instance.currentStage == null) return null;

    var targetName:String = data.getString('value1') ?? DEFAULT_TARGET;

    switch (targetName.toLowerCase().trim())
    {
      case 'dad' | 'opponent':
        return PlayState.instance.currentStage.getDad();
      case 'gf' | 'girlfriend':
        return PlayState.instance.currentStage.getGirlfriend();
      default:
        return PlayState.instance.currentStage.getBoyfriend();
    }
  }
}
