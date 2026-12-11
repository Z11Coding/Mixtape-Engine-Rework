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
 * This event will trigger the Hey! animation.
 *
 * Example: Trigger they "Hey!" or "Cheer" animation for dad
 * ```json
 * {
 *   "e": "Hey!",
 *   "v": {
 *    "value1": "dad",
 *    "value2": ""
 *  }
 * }
 * ```
 *
 * Example: Now do it for everyone.
 * ```json
 * {
 *   "e": "Hey!",
 *   "v": {
 *    "value1": "all",
 *    "value2": ""
 *   }
 * }
 * ```
 */
class HeySongEvent extends SongEvent
{
  public function new()
  {
    // Needs to be like this, otherwise it wont be recognized
    super('Hey!');
  }

  public override function getTitle():String
  {
    return 'Hey!';
  }

  public static final DEFAULT_TARGET:String = 'boyfriend';

  public override function handleEvent(data:SongEventData):Void
  {
    if (PlayState.instance == null || PlayState.instance.currentStage == null) return;

    final stage = PlayState.instance.currentStage;
    final targetName = (data.getString('value1') ?? DEFAULT_TARGET).trim().toLowerCase();

    switch (targetName)
    {
      case 'both':
        playHey(stage.getBoyfriend(), 'hey');
        playHey(stage.getGirlfriend(), 'cheer');

      case 'all':
        playHey(stage.getBoyfriend(), 'hey');
        playHey(stage.getGirlfriend(), 'cheer');
        playHey(stage.getDad(), 'hey');

      default:
        playHey(getTarget(data), 'hey');
    }
  }

  function playHey(target:Null<BaseCharacter>, animation:String):Void
  {
    if (target == null) return;

    target.tempVocals = true;
    target.playAnimation(animation, true, true);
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

    final stage = PlayState.instance.currentStage;
    final targetName = (data.getString('value1') ?? DEFAULT_TARGET).trim().toLowerCase();

    return switch (targetName)
    {
      case 'bf' | 'boyfriend' | '0':
        stage.getBoyfriend();

      case 'dad' | 'opponent' | '2':
        stage.getDad();

      case 'gf' | 'girlfriend' | '1':
        stage.getGirlfriend();

      default:
        stage.getBoyfriend();
    }
  }
}
