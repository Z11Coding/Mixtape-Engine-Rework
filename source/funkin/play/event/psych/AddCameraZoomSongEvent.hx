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
 * This class handles song events which bop the cam psych style.
 * This event will trigger a brief camera zoom
 *
 * Example: Zoom the HUD and Game cameras the default amount
 * ```json
 * {
 *   "e": "Add Camera Zoom",
 *   "v": {
 *    "value1": "",
 *    "value2": ""
 *  }
 * }
 * ```
 *
 * Example: Zoom the HUD camera without zooming the Game camera.
 * ```json
 * {
 *   "e": "Add Camera Zoom",
 *   "v": {
 *    "value1": "0.015",
 *    "value2": ""
 *   }
 * }
 * ```
 */
class AddCameraZoomSongEvent extends SongEvent
{
  public function new()
  {
    super('Add Camera Zoom', { //Needs the spacing, otherwise it wont be recognized
      processOldEvents: true
    });
  }

  public override function getTitle():String
  {
    return 'Add Camera Zoom';
  }

  public override function handleEvent(data:SongEventData):Void
  {
    // Does nothing if there is no PlayState camera or stage.
    if (PlayState.instance == null) return;

    var flValue1:Null<Float> = data.getFloat('value1');
		var flValue2:Null<Float> = data.getFloat('value2');
		if(Math.isNaN(flValue1)) flValue1 = null;
		if(Math.isNaN(flValue2)) flValue2 = null;

    if(FlxG.camera.zoom < 1.35) {
      if(flValue1 == null) flValue1 = 0.015;
      if(flValue2 == null) flValue2 = 0.03;

      FlxG.camera.zoom += flValue1;
      PlayState.instance.camHUD.zoom += flValue2;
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
}
