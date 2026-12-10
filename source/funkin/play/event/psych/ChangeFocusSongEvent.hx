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
 * This class handles song events which changes.
 * This event will trigger a brief camera zoom
 *
 * Example: Set the focus to dad
 * ```json
 * {
 *   "e": "Change Focus",
 *   "v": {
 *    "value1": "dad",
 *    "value2": ""
 *  }
 * }
 * ```
 *
 * Example: Now turn it off.
 * ```json
 * {
 *   "e": "Change Focus",
 *   "v": {
 *    "value1": "",
 *    "value2": ""
 *   }
 * }
 * ```
 */
class ChangeFocusSongEvent extends SongEvent
{
  public function new()
  {
    super('Change Focus', { //Needs the spacing, otherwise it wont be recognized
      processOldEvents: true
    });
  }

  public override function getTitle():String
  {
    return 'Change Focus';
  }

  public override function handleEvent(data:SongEventData):Void
  {
    // Does nothing if there is no PlayState camera or stage.
    if (PlayState.instance == null) return;

    var value1:Null<String> = data.getString('value1');
		var value2:Null<String> = data.getString('value2');

    // Get target position based on char.
    var targetX:Float = 0.0;
    var targetY:Float = 0.0;

    var currentStage = PlayState.instance.currentStage;

    PlayState.instance.isCameraOnForcedPos = true;
    switch (value1.toLowerCase().trim())
    {
      case 'dad' | 'opponent':
        if (currentStage.getDad() == null)
        {
          trace('No dad to focus to.');
          return;
        }
        var dadPoint = currentStage.getDad().cameraFocusPoint;
        targetX += dadPoint.x;
        targetY += dadPoint.y;
      case 'gf':
        if (currentStage.getGirlfriend() == null)
        {
          trace('No GF to focus to.');
          return;
        }
        var gfPoint = currentStage.getGirlfriend().cameraFocusPoint;
        targetX += gfPoint.x;
        targetY += gfPoint.y;
      case 'bf' | 'boyfriend':
        if (currentStage.getBoyfriend() == null)
        {
          trace('No BF to focus to.');
          return;
        }
        var bfPoint = currentStage.getBoyfriend().cameraFocusPoint;
        targetX += bfPoint.x;
        targetY += bfPoint.y;
      /*case 'dad2' | 'opponent2': // TODO: Readd this
        moveCameraToDad2();
      case 'bf2' | 'boyfriend2':
        moveCameraToBF2();*/
      default:
        PlayState.instance.resetCamera(false, true, false);
        return;
    }
    PlayState.instance.resetCamera(false, false, false);
    PlayState.instance.cancelCameraFollowTween();
    PlayState.instance.cameraFollowPoint.setPosition(targetX, targetY);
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
}
