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
    // Does nothing if there is no PlayState camera or stage.
    if (PlayState.instance == null || PlayState.instance.currentStage == null) return;

    var value1:Null<String> = data.getString('value1');
    var value2:Null<String> = data.getString('value2');
    var target:Null<FlxSprite> = getTarget(data);

    switch (value1.toLowerCase().trim())
    {
      case 'both':
        PlayState.instance.currentStage.getBoyfriend().tempVocals = true;
        PlayState.instance.currentStage.getBoyfriend().playAnimation('hey', true, true);
        PlayState.instance.currentStage.getGirlfriend().tempVocals = true;
        PlayState.instance.currentStage.getGirlfriend().playAnimation('cheer', true, true);
      case 'all':
        PlayState.instance.currentStage.getBoyfriend().tempVocals = true;
        PlayState.instance.currentStage.getBoyfriend().playAnimation('hey', true, true);
        PlayState.instance.currentStage.getGirlfriend().tempVocals = true;
        PlayState.instance.currentStage.getGirlfriend().playAnimation('cheer', true, true);
        PlayState.instance.currentStage.getDad().tempVocals = true;
        PlayState.instance.currentStage.getDad().playAnimation('hey', true, true);
      default:
        var targetChar:BaseCharacter = cast target;
        targetChar.tempVocals = true;
        targetChar.playAnimation('hey', true, true);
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
      case 'bf' | 'boyfriend' | '0':
        return PlayState.instance.currentStage.getBoyfriend();
      case 'dad2' | 'opponent2' | '22':
        return PlayState.instance.currentStage.getDad();
      case 'gf' | 'girlfriend' | '1':
        return PlayState.instance.currentStage.getGirlfriend();
      default:
        return PlayState.instance.currentStage.getNamedProp(targetName);
    }
  }
}
