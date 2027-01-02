package objects.notes;

import backend.modchartSystem.ModConstants;
import backend.modchartSystem.ModHandler;
import backend.modchartSystem.NoteData;
import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxFrame;
import flixel.graphics.tile.FlxDrawTrianglesItem.DrawData;
import flixel.math.FlxAngle;
import flixel.math.FlxMath;
import flixel.math.FlxRect;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import lime.math.Vector2;
import objects.funkin.data.SongNoteData;
import objects.funkin.graphics.FunkinSprite;
import objects.funkin.graphics.ZSprite;
import objects.notes.StrumNote;
import openfl.display.BitmapData; // for converting data to pass into the shader
import openfl.display.TriangleCulling;
import openfl.geom.Vector3D;
import shaders.HSVNotesShader;
import shaders.RGBPalette.RGBShaderReference;
import shaders.RGBPalette;

using backend.funkin.util.tools.ArrayTools;
using backend.funkin.util.tools.FloatTools;

/**
 * It's SustainTrail, but made based off note for the sake of not confusing the frick out of me
 * Because incase you can't tell, converting Base Game to Psych is extremely difficult lmao
 */
class SustainNote extends ZSprite // doesn't use the correct base (ZSpriteProjected instead of ZSprite), but it should be fine so it's whatever
{
	public var spawned:Bool = false;
	public var poolOwner:Null<SustainGroup> = null;
	public var pooled:Bool = false;
	public var swapTween:Null<FlxTween> = null;
	public var swapTweenStarted:Bool = false;
	public var swapTweenPreviousCopyX:Bool = true;

	public function resetSwapTween():Void {
		if (swapTween != null) swapTween.cancel();
		swapTween = null;
		if (swapTweenStarted) copyX = swapTweenPreviousCopyX;
		swapTweenStarted = false;
	}

  public var extraData:Map<String, Dynamic> = new Map<String, Dynamic>();
	public var noteModData:NoteData;

	public var parentST:Float = 0;
	public var parentSL:Float = 0;
	public var strumTime:Float = 0;
	public var mustPress:Bool = false;
	public var doOppStuff:Bool = false;
	public var noteData:Int = 0;
	public var canBeHit:Bool = false;
	public var tooLate:Bool = false;
	public var tooEarly:Bool = true;
	public var wasGoodHit:Bool = false;
	public var hasBeenHit:Bool = false;
	public var hasMissed:Bool = false;
	public var mayHit:Bool = false;
	public var missed:Bool = false;
	public var ignoreNote:Bool = false;
	public var hitByOpponent:Bool = false; //For Opponent notes

	public var blockHit:Bool = false; // only works for player
	public var forceBlockHit:Bool = false;

	public var noteDensity:Float = 1;

	public var sustainLength:Float = 0;
	public var isSustainNote:Bool = true;
	public var isSustainEnd:Bool = false;
	public var noteType(default, set):String = null;

	private function set_noteType(value:String):String {
		noteSplashData.texture = PlayfieldManager.SONG != null ? PlayfieldManager.SONG.splashSkin : 'noteSplashes';
		if (ClientPrefs.data.noteColorStyle == 'Normal' && rgbShader != null && useRGBShader) defaultRGB();

		if(noteData > -1 && noteType != value) {
			if (value != null && value.length > 1) NoteTypesConfig.applyNoteTypeData(this, value);
      if (hitsound != 'hitsound' && hitsoundVolume > 0) Paths.sound(hitsound);
			noteType = value;
			reloadNote();
		}
		return value;
	}

	public var eventName:String = '';
	public var eventLength:Int = 0;
	public var eventVal1:String = '';
	public var eventVal2:String = '';

	public var inEditor:Bool = Type.getClassName(Type.getClass(FlxG.state)) == 'editors.ChartingState';

	public var animSuffix:String = '';
	public var gfNote:Bool = false;
	public var exNote:Bool = false;
	public var earlyHitMult:Float = 0.5;
	public var lateHitMult:Float = 1;
	public var lowPriority:Bool = false;

	public var noteSplashData:NoteSplashData = {
		disabled: false,
		texture: null,
		antialiasing: !PlayState.isPixelStage,
		useGlobalShader: false,
		useRGBShader: (PlayfieldManager.SONG != null) ? (!PlayfieldManager.SONG.disableNoteRGB) : true,
		r: -1,
		g: -1,
		b: -1,
		a: 1
	};
	public var noteHoldSplash:SustainSplash;

	// Lua shit
	public var noteSplashDisabled:Bool = false;

	public var offsetX:Float = 0;
	public var offsetY:Float = 0;
	public var offsetAngle:Float = 0;
	public var multAlpha:Float = 1;
	public var multSpeed:Float = 1;

	public var copyX:Bool = true;
	public var copyY:Bool = true;
	public var copyAngle:Bool = false;
	public var copyAlpha:Bool = true;
	public var copyScaleX:Bool = true;
	public var copyScaleY:Bool = true;

	public var hitHealth:Float = 0.023;
	public var missHealth:Float = 0.0475;
	public var rating:String = 'unknown';
	public var ratingMod:Float = 0; //9 = unknown, 0.25 = shit, 0.5 = bad, 0.75 = good, 1 = sick
	public var ratingDisabled:Bool = false;

	public var sustainScale:Float = 1.0;

	public var noAnimation:Bool = false;
	public var noMissAnimation:Bool = false;
	public var hitCausesMiss:Bool = false;
	public var distance:Float = 2000; //plan on doing scroll directions soon -bb

	public var pixelNote:Bool = false;

	var changeSize:Bool = false;

	// Mixtape Stuff
	public var row:Int = 0;
	public var cod:String = null;
	public var alphaLimit:Float = 1;
	public var expectedData:Int = -1;
	public var autoGenerated:Bool = false;
	public var changeAnim:Bool = true;
	public var publicTexture:String = '';
	public var botNote:Bool = false;
	public static var hardAlpha:Float = 1; // For hard mode
	public static var defaultWidth:Float = 0;
	public static var defaultHeight:Float = 0;

	//Action Engine Stuff
	public var noteIndex:Int = -1;

	// Archipelago Stuff
	private var isCheck:Bool = false;
	private var checkInfo:{note:Note, loc:Int};
	public var isMine:Bool = false;
	public var isAlert:Bool = false;
	public var isHeal:Bool = false;
	public var isFreeze:Bool = false;
	public var isFakeHeal:Bool = false;
	public var trueNoteData:Int = 0;
	public var specialNote:Bool = false;
	public var ignoreMiss:Bool = false;
	public var spinAmount:Float = 0;
	public var rootNote:Note;
	public var formerPress:Bool = false;
	var justMixedUp:Bool = false;
	var posTween:FlxTween;

	//Base Game Stuff
	// The Hue, Saturation, Value Shader attached to this note sprites. Mainly used for quant coloured note styles
  public var hsvShader:HSVNotesShader;
	public var vwooshing:Bool = false;

	//WITF Engine Stuff
	// Multiplies the hitWindow size by this amount. Unused if FEATURE_WITF_INPUTS is enabled.
  public var hitWindowMultiplier:Float = 1;

  public var hitsoundDisabled:Bool = false;
	public var hitsound:String = 'hitsound';
	public var hitsoundChartEditor:Bool = true;
	/**
	 * Forces the hitsound to be played even if the user's hitsound volume is set to 0
	**/
	public var hitsoundForce:Bool = false;
	public var hitsoundVolume(get, default):Float = 0;
	function get_hitsoundVolume():Float {
		if(ClientPrefs.data.hitsoundVolume > 0)
			return ClientPrefs.data.hitsoundVolume;
		return hitsoundForce ? hitsoundVolume : 0.0;
	}


  public var rgbShader:RGBShaderReference;

  public var texture(default, set):String = null;

  public var useRGBShader(default, set):Bool = true;

	private function set_useRGBShader(value:Bool):Bool {
		if (useRGBShader != value)
		{
			useRGBShader = value;
			if (rgbShader != null) rgbShader.enabled = value;
			syncNoteShader();
		}
		return value;
	}

	private function set_texture(value:String):String {
		if (value.length == 0) value = Paths.defaultSkin;
		if (!pixelNote && texture != value)
		{
			changeSize = false;
			Paths.ensureNoteSkin(value);
			if (frames != @:privateAccess Paths.noteSkinFramesMap.get(value)) frames = @:privateAccess Paths.noteSkinFramesMap.get(value);
			if (animation != @:privateAccess Paths.noteSkinAnimsMap.get(value)) animation.copyFrom(@:privateAccess Paths.noteSkinAnimsMap.get(value));
			_animFrames = null; // animations were replaced, reloadNote must rebuild its own

			antialiasing = ClientPrefs.data.antialiasing;

			if (!changeSize)
			{
				changeSize = true;
				setGraphicSize(Std.int(width * ExtraKeys.scales[ExtraKeys.mania]));
				updateHitbox();
			}
			offsetX = 0;
		}
		else if (!pixelNote) return value;
		else if (pixelNote && inEditor) reloadNote(value);
		texture = value;
		return value;
	}

	var noteColor:Array<FlxColor>;
	public function defaultRGB()
	{
		if (rgbShader == null) return;

		final keyData = ExtraKeys.keysShit.get(ExtraKeys.mania);
		if(keyData == null || noteData < 0) return;
		final laneIndices:Array<Int> = cast keyData.get(PlayState.isPixelStage ? 'pixelAnimIndex' : 'colArray');
		final palette = PlayState.isPixelStage ? ClientPrefs.data.arrowRGBPixelExtra : ClientPrefs.data.arrowRGBExtra;
		if(laneIndices == null || noteData >= laneIndices.length) return;
		final colorIndex = laneIndices[noteData];
		if(colorIndex < 0 || colorIndex >= palette.length) return;
		noteColor = palette[colorIndex];

    if (noteColor != null && noteColor.length >= 3) {
      rgbShader.r = noteColor[0];
      rgbShader.g = noteColor[1];
      rgbShader.b = noteColor[2];

      #if ARCHIPELAGO_ALLOWED
      if (this is archipelago.APNote)
      {
        trace("AP Color.");
        shader = null;
      }
      #end
    }
    else
		{
			if (rgbShader != null) {
				rgbShader.r = 0xFFFF0000;
				rgbShader.g = 0xFF00FF00;
				rgbShader.b = 0xFF0000FF;
			}
		}
	}

  /**
   * The triangles corresponding to the hold, followed by the endcap.
   * `top left, top right, bottom left`
   * `top left, bottom left, bottom right`
   */
  static final TRIANGLE_VERTEX_INDICES:Array<Int> = [
    0,
    1,
    2,
    1,
    2,
    3,
    4,
    5,
    6,
    5,
    6,
    7
  ];

  public var fullSustainLength:Float = 0;
  public var parentStrumline:Strumline;
  public var cover:SustainSplash = null;

  /**
   * The note data associated with this hold note sprite.
   * This is used to store the strum time, length, and other properties.
   */
  public var noteInfo:Null<SongNoteData>;

  /**
   * Set this to `false` to disable scoring for this note.
   * The note will no longer count towards ratings, points, or accuracy.
   * @default `true` to enable scoring.
   */
  public var scoreable:Bool = true;

  /**
   * The Y Offset of the note.
   */
  public var yOffset:Float = 0.0;

  /**
   * Set to `true` if the user hit the note and is currently holding the sustain.
   * Should display associated effects.
   */
  public var hitNote:Bool = false;

  /**
   * Set to `true` if the user missed the note or released the sustain.
   * Should make the trail transparent.
   */
  public var missedNote:Bool = false;

  /**
   * Set to `true` after handling additional logic for missing notes.
   */
  public var handledMiss:Bool = false;

  // maybe BlendMode.MULTIPLY if missed somehow, drawTriangles does not support!

  /**
   * A `Vector` of floats where each pair of numbers is treated as a coordinate location (an x, y pair).
   */
  public var vertices:DrawData<Float> = new DrawData<Float>();

  public var vertices_array:Array<Float> = [];

  /**
   * A `Vector` of integers or indexes, where every three indexes define a triangle.
   */
  public var indices:DrawData<Int> = new DrawData<Int>();

  /**
   * A `Vector` of normalized coordinates used to apply texture mapping.
   */
  public var uvtData:DrawData<Float> = new DrawData<Float>();

  /**
   * A `Vector` representing each vertex colour. Doesn't work though :(
   */
  public var colors:DrawData<Int> = null;

  var zoom:Float = 1;

  /**
   * What part of the trail's end actually represents the end of the note.
   * This can be used to have a little bit sticking out.
   */
  public var endOffset:Float = 0.5; // 0.73 is roughly the bottom of the sprite in the normal graphic!

  /**
   * At what point the bottom for the trail's end should be clipped off.
   * Used in cases where there's an extra bit of the graphic on the bottom to avoid antialiasing issues with overflow.
   */
  public var bottomClip:Float = 0.9;

  /**
   * Whether the note will receive custom vertex data
   */
  public var customVertexData:Bool = false;

  public var isPixel:Bool;

  var graphicWidth:Float = 0;
  var headCenterX:Float = Strumline.STRUMLINE_SIZE / 2;
  var headCenterY:Float = Strumline.STRUMLINE_SIZE / 2;
  var graphicHeight:Float = 0;

  /**
   * Normally you would take strumTime:Float, noteData:Int, sustainLength:Float, parentNote:Note (?)
   * @param NoteData
   * @param SustainLength Length in milliseconds.
   * @param fileName
   */
  public function new(?newStrumTime:Float, ?newNoteData:Int, ?sustainLength:Float, ?parentStrum:Strumline)
  {
    super(0, 0);
    this.parentStrumline = parentStrum;
    this.hsvShader = new HSVNotesShader();
    pixelNote = PlayState.isPixelStage;
    isPixel = pixelNote;

    // BASIC SETUP
    if (!Math.isNaN(sustainLength)) {
      this.sustainLength = sustainLength;
      this.fullSustainLength = sustainLength;
    }
    if (!Math.isNaN(newNoteData) && pixelNote) this.noteData = newNoteData;
    if (!Math.isNaN(newStrumTime)) strumTime = newStrumTime;

    noteModData = new NoteData();

    setIndices(TRIANGLE_VERTEX_INDICES);

		y -= 2000;

    antialiasing = ClientPrefs.data.antialiasing && !pixelNote;

    if(noteData > -1) {
			texture = '';

      try{ rgbShader = new RGBShaderReference(this, initializeGlobalRGBShader(noteData, this), syncNoteShader); }
      catch(e) {};
      if(PlayfieldManager.SONG != null && PlayfieldManager.SONG.disableNoteRGB) useRGBShader = false;

      if (PlayState.isPixelStage || getNoteSkinPostfix().toLowerCase() == '-retribution')
				rgbShader.enabled = false;

      x += BaseNote.swagWidth * (noteData % ExtraKeys.ammo[ExtraKeys.mania]);
		}
    syncNoteShader();

		if (isSustainNote)
		{
			alphaLimit = 0.6;
		}

    this.active = true; // This NEEDS to be true for the note to be drawn!
  }

  public static function initializeGlobalRGBShader(noteData:Int = 0, ?note:SustainNote = null)
	{
		if (note == null)
		{
			if(BaseNote.globalRgbShaders[noteData] == null)
			{
				var newRGB:RGBPalette = new RGBPalette();
				BaseNote.globalRgbShaders[noteData] = newRGB;

				var arr:Array<FlxColor> = ClientPrefs.data.noteColorStyle != 'Quant-Based' ? (!PlayState.isPixelStage) ? ClientPrefs.data.arrowRGBExtra[noteData] : ClientPrefs.data.arrowRGBPixelExtra[noteData] : ClientPrefs.data.quantRGB[noteData];
				if (arr != null && noteData > -1 && noteData <= arr.length)
				{
					newRGB.r = arr[0];
					newRGB.g = arr[1];
					newRGB.b = arr[2];
				}
			}
			return BaseNote.globalRgbShaders[noteData];
		}
		else switch(ClientPrefs.data.noteColorStyle)
		{
			case 'Quant-Based':
        if(BaseNote.globalRgbShaders[0] == null)
        {
          var newRGB:RGBPalette = new RGBPalette();
          BaseNote.globalRgbShaders[0] = newRGB;

          var arr:Array<FlxColor> = (!note.pixelNote) ? ClientPrefs.data.arrowRGBExtra[3] : ClientPrefs.data.arrowRGBPixelExtra[3];
          if (noteData > -1)
          {
            newRGB.r = arr[0];
            newRGB.g = arr[1];
            newRGB.b = arr[2];
          }
        }
        return BaseNote.globalRgbShaders[0];
			case 'Grayscale', 'Rainbow', 'Char-Based':
        if(BaseNote.globalRgbShaders[0] == null)
        {
          var newRGB:RGBPalette = new RGBPalette();
          BaseNote.globalRgbShaders[0] = newRGB;

          if (noteData > -1)
          {
            newRGB.r = 0xFFA0A0A0;
            newRGB.g = FlxColor.WHITE;
            newRGB.b = 0xFF424242;
          }
        }
        return BaseNote.globalRgbShaders[0];
			default:
        if(BaseNote.globalRgbShaders[noteData] == null)
        {
          var newRGB:RGBPalette = new RGBPalette();
          BaseNote.globalRgbShaders[noteData] = newRGB;

          var arr:Array<FlxColor> = (!note.pixelNote) ? ClientPrefs.data.arrowRGBExtra[noteData] : ClientPrefs.data.arrowRGBPixelExtra[noteData];
          if (noteData > -1 && noteData <= arr.length)
          {
            newRGB.r = arr[0];
            newRGB.g = arr[1];
            newRGB.b = arr[2];
          }
        }
			  return BaseNote.globalRgbShaders[noteData];
		}
	}

  var _lastNoteOffX:Float = 0;
	static var _lastValidChecked:String; //optimization
	public var originalHeight:Float = 6;
	private function reloadNote(?texture:String = '', ?postfix:String = '') {
		if(texture == null) texture = '';
		if(postfix == null) postfix = '';

		var skin:String = texture + postfix;
		if(texture.length < 1)
		{
			skin = PlayfieldManager.SONG != null ? PlayfieldManager.SONG.arrowSkin : null;
			if (skin == null || skin.length < 1)
				skin = "noteSkins/NOTE_assets" + postfix;
		}

		var animName:String = null;
		if(animation != null && animation.curAnim != null) {
			animName = animation.curAnim.name;
		}

		var skinPixel:String = skin;
		var lastScaleY:Float = (scale != null ? scale.y : ExtraKeys.scales[ExtraKeys.mania]);
		var skinPostfix:String = getNoteSkinPostfix();
		var customSkin:String = skin + skinPostfix;
		var path:String = pixelNote ? 'pixelUI/' : '';
		if(skinPostfix != '' && (customSkin == _lastValidChecked || Paths.noteSkinFileExists('images/' + path + customSkin + '.png')))
		{
			skin = customSkin;
			_lastValidChecked = customSkin;
		}
		else skinPostfix = '';

    //Now lets do a psych 0.6.x and below check to see if the notes ARE there, just not in a noteSkins folder
		var pixelFolder:String = PlayState.isPixelStage ? 'pixelUI/' : '';
		var skinPostfix:String = Note.getNoteSkinPostfix();
		if (Paths.noteSkinFileExists('images/$pixelFolder$texture$skinPostfix.png')) { // If a varient of a skin exists and is selected, load it
			skin = texture + skinPostfix;
		} else if (Paths.noteSkinFileExists('images/${pixelFolder}noteSkins/$texture$skinPostfix.png')) { // If a noteSkins folder exists and the note is in it, use that
			skin = 'noteSkins/$texture$skinPostfix';
		}

		defaultWidth = 157;
		defaultHeight = 154;

		if(pixelNote) {
      switch (noteType)
			{
				case 'Mine Note':
					loadGraphic(Paths.image("streamervschat/pixelUI/minenote"), false);
				case 'Warning Note':
					loadGraphic(Paths.image("streamervschat/pixelUI/warningnote"), false);
				case 'Heal Note':
					loadGraphic(Paths.image("streamervschat/pixelUI/healnote"), false);
				case 'Ice Note':
					loadGraphic(Paths.image("streamervschat/pixelUI/icenote"), false);
				case 'Fake Heal Note':
					loadGraphic(Paths.image("streamervschat/pixelUI/fakehealnote"), false);
				default:
          if(isSustainNote) {
						publicTexture = 'pixelUI/' + skinPixel + 'ENDS' + skinPostfix;
            var graphic = Paths.image('pixelUI/' + skinPixel + 'ENDS' + skinPostfix);
            loadGraphic(graphic, true, Math.floor(graphic.width / ExtraKeys.pixelNotesDivisionValue[graphic.width == 126 ? 1 : 0]), Math.floor(graphic.height / 2));
            originalHeight = graphic.height / 2;
          } else {
						publicTexture = 'pixelUI/' + skinPixel + skinPostfix;
            var graphic = Paths.image('pixelUI/' + skinPixel + skinPostfix);
            loadGraphic(graphic, true, Math.floor(graphic.width / ExtraKeys.pixelNotesDivisionValue[graphic.width == 306 ? 1 : 0]), Math.floor(graphic.height / 5));
          }
          setGraphicSize(Std.int(width * PlayState.daPixelZoom * ExtraKeys.pixelScales[ExtraKeys.mania]));
          loadPixelNoteAnims();
          antialiasing = false;

          // This is a ribbon mesh, not a stretched legacy sustain sprite.
          // Its native head/body centering is calculated once below.
      }
		} else {
      switch (noteType)
			{
				case 'Mine Note':
					loadGraphic(Paths.image("streamervschat/minenote"), false);
				case 'Warning Note':
					loadGraphic(Paths.image("streamervschat/warningnote"), false);
				case 'Heal Note':
					loadGraphic(Paths.image("streamervschat/healnote"), false);
				case 'Ice Note':
					loadGraphic(Paths.image("streamervschat/icenote"), false);
				case 'Fake Heal Note':
					loadGraphic(Paths.image("streamervschat/fakehealnote"), false);
				default:
          frames = Paths.getSparrowAtlas(skin);
          loadNoteAnims();
          if(!isSustainNote)
          {
            centerOffsets();
            centerOrigin();
          }
          antialiasing = ClientPrefs.data.antialiasing;
      }
		}
		if(isSustainNote) {
			scale.y = lastScaleY;
		}
		updateHitbox();

		if(animName != null)
			animation.play(animName, true);

		if(inEditor) {
			setGraphicSize(states.editors.ChartingState.GRID_SIZE, states.editors.ChartingState.GRID_SIZE);
			updateHitbox();
		}
	}

	public static function getNoteSkinPostfix()
	{
		var skin:String = '';
		if(ClientPrefs.data.noteSkin != ClientPrefs.defaultData.noteSkin)
			skin = '-' + ClientPrefs.data.noteSkin.trim().toLowerCase().replace(' ', '_');
		return skin;
	}

  // What the current lane animations were built from.
  var _animFrames:flixel.graphics.frames.FlxFramesCollection;
  var _animMania:Int = -1;
  var _animNoteData:Int = -1;

  function loadNoteAnims() {
    final letters:Array<String> = ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters');
    if (_animFrames != frames || _animMania != ExtraKeys.mania || _animNoteData != noteData || !animation.exists(letters[noteData] + ' hold'))
    {
      _animFrames = frames;
      _animMania = ExtraKeys.mania;
      _animNoteData = noteData;
  		for (i in 0...ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters').length)
  		{
  			attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' tail', ExtraKeys.colArray4k[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]] + ' hold end');
        attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' hold', ExtraKeys.colArray4k[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]] + ' hold piece');
        attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' hold', ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' hold');
        attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' tail', ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' tail');

        attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' tail', 'pruple end hold');
        attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' tail', ExtraKeys.colArray4k[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]] + ' hold end');

        attemptToAddAnimationByPrefix(ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[i] + ' hold', ExtraKeys.colArray4k[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]] + ' hold piece');
  		}
    }
		setGraphicSize(Std.int(width * ExtraKeys.scales[ExtraKeys.mania]), Std.int(defaultHeight * ExtraKeys.scales[ExtraKeys.mania] * 5));
		updateHitbox();
	}

	function loadPixelNoteAnims() {
		// Optimize Anim Loading.
		var colorIndex:Int = ExtraKeys.keysShit.get(ExtraKeys.mania).get('pixelAnimIndex')[noteData];
		var animName:String = ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[noteData];

		if (animName != null) {
			var graphic = Paths.image(publicTexture);
			animation.add(animName, [colorIndex + ExtraKeys.pixelNotesDivisionValue[graphic.width == 306 ? 1 : 0]]);
			if (isSustainNote)
			{
				animation.add(animName + ' hold', [colorIndex]);
				// ENDS has two rows: body first, cap second. A third row does not exist.
				animation.add(animName + ' tail', [colorIndex + ExtraKeys.pixelNotesDivisionValue[graphic.width == 126 ? 1 : 0]]);
			}
		}
	}

	function attemptToAddAnimationByPrefix(name:String, prefix:String, framerate:Float = 24, doLoop:Bool = true)
	{
		try {
			var animFrames = [];
			@:privateAccess
			animation.findByPrefix(animFrames, prefix); // adds valid frames to animFrames
			if(animFrames.length < 1) return;

			animation.addByPrefix(name, prefix, framerate, doLoop);
		}
		catch(e){
			//trace("Anim was null!: " + prefix);
		}
	}

  /**
   * Sets the indices for the triangles.
   * @param indices The indices to set.
   */
  public function setIndices(indices:Array<Int>):Void
  {
    if (this.indices.length == indices.length)
    {
      for (i in 0...indices.length)
      {
        this.indices[i] = indices[i];
      }
    }
    else
    {
      this.indices = new DrawData<Int>(indices.length, false, indices);
    }
  }

  /**
   * Sets the vertices for the triangles.
   * @param vertices The vertices to set.
   */
  public function setVertices(vertices:Array<Float>):Void
  {
    if (this.vertices.length == vertices.length)
    {
      for (i in 0...vertices.length)
      {
        this.vertices[i] = vertices[i];
      }
    }
    else
    {
      this.vertices = new DrawData<Float>(vertices.length, false, vertices);
    }
  }

  /**
   * Sets the UV data for the triangles.
   * @param uvtData The UV data to set.
   */
  public function setUVTData(uvtData:Array<Float>):Void
  {
    if (this.uvtData.length == uvtData.length)
    {
      for (i in 0...uvtData.length)
      {
        this.uvtData[i] = uvtData[i];
      }
    }
    else
    {
      this.uvtData = new DrawData<Float>(uvtData.length, false, uvtData);
    }
  }

  // Playfield Speed, then Strumline speed, then if both fail, default to 1
  function getBaseScrollSpeed():Float
  {
    return (PlayfieldManager.instance.songSpeed ?? (parentStrumline?.scrollSpeed ?? 1.0));
  }

  var previousScrollSpeed:Float = 1;
  var previousMultSpeed:Float = 1;

  override function update(elapsed):Void
  {
    if (previousScrollSpeed != (parentStrumline?.scrollSpeed ?? 1.0) || previousMultSpeed != multSpeed)
    {
      triggerRedraw();
    }
    previousScrollSpeed = parentStrumline?.scrollSpeed ?? 1.0;
    previousMultSpeed = multSpeed;

    if (Main.isPlayState() && PlayState.instance.cpuControlled) return;
    super.update(elapsed);
    if (mustPress)
    {
      canBeHit = (strumTime > MegaManager.conductor.musicPosition - (RConductor.safeZoneOffset * lateHitMult) &&
            strumTime < MegaManager.conductor.musicPosition + (RConductor.safeZoneOffset * earlyHitMult));

      if (strumTime < MegaManager.conductor.musicPosition - RConductor.safeZoneOffset && !wasGoodHit && !ignoreNote)
        tooLate = true;
      else tooLate = false;
    }
    else
    {
      canBeHit = false;

      if (strumTime < MegaManager.conductor.musicPosition + (RConductor.safeZoneOffset * earlyHitMult))
      {
        if(strumTime <= MegaManager.conductor.musicPosition)
          wasGoodHit = true;
      }
    }

		if (tooLate && !inEditor)
		{
			if (alpha > 0.3)
				alpha = 0.3;
		}
  }

  inline public function followStrum(strum:StrumNote, songSpeed:Float = 1):Void
	{
		refreshGraphicExtent();
		// Mesh vertices already contain the skin scale and the sustain length.
		// Legacy sprite stretching and its magic Y offsets must not be applied again.
		flipY = strum.downScroll;
		distance = backend.funkin.util.GRhythmUtil.getNoteY(strumTime, songSpeed * multSpeed, flipY, parentStrumline?.conductorInUse);
		if(copyAlpha) alpha = strum.alpha * multAlpha;
		if(copyX) x = strum.x + headCenterX - graphicWidth / 2 + offsetX + Math.cos(strum.direction * Math.PI / 180) * distance;
		if(copyY) y = strum.y + headCenterY + offsetY + Math.sin(strum.direction * Math.PI / 180) * distance - (flipY ? graphicHeight : 0);
		return;
	}

	public function clipToStrumNote(myStrum:StrumNote)
	{
		final center:Float = myStrum.y + offsetY + BaseNote.swagWidth / 2;
		if (!isSustainNote || (!mustPress && ignoreNote) ||
			(mustPress && !wasGoodHit && canBeHit)) return;

		if (clipRect == null) clipRect = FlxRect.get(0, 0, frameWidth, frameHeight);
		final swagRect = clipRect;

		if (myStrum.downScroll)
		{
			if (y - offset.y * scale.y + height >= center)
			{
				swagRect.height = (center - y) / scale.y;
				swagRect.y = frameHeight - swagRect.height;
				swagRect.width = frameWidth;
			}
		}
		else if (y + offset.y * scale.y <= center)
		{
			swagRect.y = (center - y) / scale.y;
			swagRect.height = (height / scale.y) - swagRect.y;
			swagRect.width = width / scale.x;
		}

		// Bypass accessor + directly update _frame like the Codename approach
		@:bypassAccessor clipRect = swagRect;
		@:privateAccess if (frame != null && _frame != null)
			_frame = frame.clipTo(swagRect, _frame);
		dirty = true;
	}

	@:noCompletion
	override function set_clipRect(rect:FlxRect):FlxRect {
		@:bypassAccessor clipRect = rect;

		@:privateAccess if (frame != null) {
			if (rect != null && _frame != null)
				_frame = frame.clipTo(rect, _frame);
			else if (_frame != null)
				_frame = frame.copyTo(_frame);
			dirty = true;
		}

		return rect;
	}

  /**
   * Calculates height of a sustain note for a given length (milliseconds) and scroll speed.
   * @param	susLength	The length of the sustain note in milliseconds.
   * @param	scroll		The current scroll speed.
   */
  public static inline function sustainHeight(susLength:Float, scroll:Float)
  {
    return (susLength * Constants.PIXELS_PER_MS * scroll);
  }

  function set_sustainLength(s:Float):Float
  {
    if (s < 0.0) s = 0.0;

    this.sustainLength = s;
    triggerRedraw();
    return this.sustainLength;
  }

  public function refreshGraphicExtent():Void
  {
    final extent = sustainHeight(fullSustainLength > 0 ? fullSustainLength : sustainLength,
      (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed);
    if (graphicHeight != extent) { graphicHeight = extent; updateHitbox(); }
  }

  function triggerRedraw():Void
  {
    // Keep the original ribbon extent stable while the live remaining duration
    // shrinks. Otherwise the clip offset shrinks with it and the root drifts.
    graphicHeight = sustainHeight(fullSustainLength > 0 ? fullSustainLength : sustainLength, (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed);
    if (!usingHazModHolds) // Don't update cuz we updateClipping every frame anyway in Strumline.hx
      updateClipping(); // Commenting this out = holds don't render for 1 frame when being hit. Keeping this means the hold renders incorrectly... what?
    updateHitbox();
  }

  function setupHoldNoteGraphic():Void
  {
    reloadNote(texture);

    antialiasing = ClientPrefs.data.antialiasing && !PlayState.isPixelStage;

    if (isPixel)
    {
      endOffset = bottomClip = 1;
      antialiasing = false;
    }
    else
    {
      endOffset = 0.5;
      bottomClip = 0.9;
    }
    zoom = 1.0;

    // Atlas frames already represent one hold, unlike the packed 8-strip sheet.
    // The mesh uses normalized mod scales (1 = normal), so bake in the same
    // native skin scale as the note heads here. Raw atlas pixels made holds
    // about 43% wider than the skin intended at the normal 0.7 note scale.
    final bodyFrame = getHoldBodyFrame();
    final skinScale = pixelNote ? PlayState.daPixelZoom * ExtraKeys.pixelScales[ExtraKeys.mania]
      : ExtraKeys.scales[ExtraKeys.mania];
    graphicWidth = frames.frames.length > 1 && bodyFrame != null ? bodyFrame.frame.width * skinScale * zoom
      : getAnimationFrame(animation?.curAnim?.name).frame.width / ((ExtraKeys.ammo[ExtraKeys.mania])*2) * zoom;
    // Resolve the actual head center once per skin load, not per mesh sample.
    // Match Note's integer-sized native graphic instead of a lane-size guess.
    headCenterX = Strumline.STRUMLINE_SIZE / 2;
    headCenterY = Strumline.STRUMLINE_SIZE / 2;
    var headFrames = Paths.noteSkinFramesMap.get(texture);
    var headAnims = Paths.noteSkinAnimsMap.get(texture);
    var letter:String = ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[noteData];
    var headAnim = headAnims?.getByName(letter);
    if (!pixelNote && headFrames != null && headFrames.frames.length > 0 && headAnim != null && headAnim.frames.length > 0)
    {
      var headFrame = headFrames.frames[headAnim.frames[0]];
      if (headFrame.sourceSize.x > 0)
        headCenterX = Std.int(headFrame.sourceSize.x * skinScale) / 2;
      if (headFrame.sourceSize.y > 0)
        headCenterY = Std.int(headFrame.sourceSize.y * skinScale) / 2;
    }
    if(pixelNote)
    {
      final headGraphic = Paths.image(StringTools.replace(publicTexture, 'ENDS', ''));
      final columns = ExtraKeys.pixelNotesDivisionValue[headGraphic.width == 306 ? 1 : 0];
      headCenterX = Math.floor(headGraphic.width / columns) * skinScale / 2;
      headCenterY = Math.floor(headGraphic.height / 5) * skinScale / 2;
    }
    graphicHeight = sustainHeight(fullSustainLength > 0 ? fullSustainLength : sustainLength, (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed);
    if (parentStrumline != null)
    {
      if (parentStrumline.sustainGraphicWidth == null)
      {
        parentStrumline.sustainGraphicWidth = graphicWidth;
      }
    }
    flipY = ClientPrefs.data.downScroll;
    alpha = 1.0;

    if (useHSVShader)
    {
      if (hsvShader == null) hsvShader = new HSVNotesShader();
      this.shader = hsvShader;
    }

    updateClipping();
  }

  function getAnimationFrame(name:String):FlxFrame
  {
    if (frames == null) return null;

    var noteAnimation = animation.getByName(name);
    if (noteAnimation == null || noteAnimation.frames.length == 0) return null;

    var frameIndex:Int = noteAnimation.frames[0];
    if (frameIndex < 0 || frameIndex >= frames.frames.length) return null;
    return frames.frames[frameIndex];
  }

  override public function updateHitbox():Void
  {
    width = graphicWidth;
    height = graphicHeight;

    offset.set(0, 0);

    origin.set(width * 0.5, height * 0.5);
  }

  var usingHazModHolds:Bool = true;

  /**
   * Sets up new vertex and UV data to clip the trail.
   * If flipY is true, top and bottom bounds swap places.
   * @param songTime	The time to clip the note at, in milliseconds.
   */
  public function updateClipping(?songTime:Float):Void
  {
    refreshGraphicExtent();
    final clippingTime:Float = songTime ?? ModConstants.getSongPosition();
    if (getAnimationFrame(animation?.curAnim?.name) == null || customVertexData)
    {
      return;
    }

    usingHazModHolds = parentStrumline != null && parentStrumline.mods != null;
    if (!usingHazModHolds)
    {
      // trace("AW FUCK, THERE IS NO WAY TO SAMPLE MOD DATA!");
      updateClipping_Vanilla(clippingTime);
      usingHazModHolds = false;
      return;
    }

    if (usingHazModHolds)
    {
      if (!parentStrumline.doUpdateClipsInDraw) updateClipping_mods(clippingTime);
      else
        return;
    }
    else
    {
      updateClipping_Vanilla(clippingTime);
    }
  }

  var fakeNote:ZSprite;
  var perspectiveShift:Vector3D = new Vector3D(0, 0, 0); // z is scale dif

  function resetFakeNote():Void
  {
    fakeNote.alpha = 1;
    fakeNote.scale.set(ModConstants.noteScale, ModConstants.noteScale);
    return;
  }

  public var renderEnd:Bool = false; // test
  public var piece:Int = 0; // test
  public var previousPiece:SustainNote = null;
  public var cullMode = TriangleCulling.NONE;
  public var whichStrumNote:StrumNote;

  private var old3Dholds:Bool = false;
  private var holdResolution:Int = 4;
  private var useOldStealthGlowStyle:Bool = false;

  // Extra math for if you need information about the hold's TRUE curPos (not affected by being held down or not).

  function extraHoldRootInfo(t:Float):Void
  {
    if (this.hsvShader == null) return;
    var strumTimmy:Float = t - whichStrumNote?.strumExtraModData?.strumPos ?? 0.0;

    var notePos:Float = parentStrumline.calculateNoteYPos(strumTimmy, multSpeed);
    distanceFromReceptor_unscaledpos = notePos;
    updateStealthGlowV2();
  }

  var shaderColsBitmap:BitmapData; // ToDo, see below:

  /**
   * Forwards data to the hsvShader to render stealth transitions smoothly.
   * Hopefully will be updated in the future to use an array instead cuz at the moment, only supports 1 of each type (sudden, hidden, vanish)
   */
  function updateStealthGlowV2():Void
  {
    /**
     * Future code:
     * Grab an array of all the stealth samples in this hold.
     * Afterwards, we then create a bitmap using the following format:
     * y 0 = stealth glow value
     * y 1 = alpha
     * y 2 = red
     * y 3 = green
     * y 4 = blue
     * y 5 = stealth glow red
     * y 6 = stealth glow green
     * y 7 = stealth glow blue
     * and x represent what piece the data was sampled at
     *
     * So if we access shaderColsBitmap[3, 1] and get '0.5', then the 4th piece has an alpha value of 0.5.
     *
     * This bitmap data is then forwarded into the shader to then be used to apply to the texture.
     * Make sure this bitmap data is on another separate channel to avoid overwriting our base graphic.
     */

    this.hsvShader.setFloat('_stealthSustainSuddenAmount', 0.0);
    this.hsvShader.setFloat('_stealthSustainHiddenAmount', 0.0);
    this.hsvShader.setFloat('_stealthSustainVanishAmount', 0.0);

    useOldStealthGlowStyle = whichStrumNote?.strumExtraModData?.useOldStealthGlowStyle ?? false;
    if (useOldStealthGlowStyle)
    {
      return;
    }

    this.hsvShader.setFloat('_stealthSustainSuddenNoGlow', whichStrumNote?.strumExtraModData?.sudden_noGlow ?? 0.0);
    this.hsvShader.setFloat('_stealthSustainHiddenNoGlow', whichStrumNote?.strumExtraModData?.hidden_noGlow ?? 0.0);
    this.hsvShader.setFloat('_stealthSustainVanishNoGlow', whichStrumNote?.strumExtraModData?.vanish_noGlow ?? 0.0);

    // get the info we need
    var sStart:Float = whichStrumNote?.strumExtraModData?.suddenStart ?? 500.0;
    var sEnd:Float = whichStrumNote?.strumExtraModData?.suddenEnd ?? 300.0;

    var hStart:Float = whichStrumNote?.strumExtraModData?.hiddenStart ?? 500.0;
    var hEnd:Float = whichStrumNote?.strumExtraModData?.hiddenEnd ?? 300.0;

    this.hsvShader.setFloat('_stealthSustainSuddenAmount', whichStrumNote?.strumExtraModData?.suddenModAmount ?? 0.0);
    this.hsvShader.setFloat('_stealthSustainHiddenAmount', whichStrumNote?.strumExtraModData?.hiddenModAmount ?? 0.0);
    this.hsvShader.setFloat('_stealthSustainVanishAmount', whichStrumNote?.strumExtraModData?.vanishModAmount ?? 0.0);

    this.hsvShader.setBool('_isHold', true);
    this.hsvShader.setFloat('_holdHeight', holdResolution);

    final holdPosFromReceptor:Float = (distanceFromReceptor_unscaledpos - (whichStrumNote?.noteModData?.curPos_unscaled ?? 0)) * (flipY ? -1 : 1);

    final magicNumber:Float = Constants.PIXELS_PER_MS * (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed;

    final spacingBetweenEachUVpiece:Float = /*this.fullSustainLength*/ this.bodyLength * magicNumber;

    // Sudden math
    final holdPosFromSuddenStart:Float = holdPosFromReceptor - sStart;
    final holdPosFromSuddenEnd:Float = holdPosFromReceptor - sEnd;

    final test1:Float = holdPosFromSuddenStart / spacingBetweenEachUVpiece * -1;
    final test2:Float = holdPosFromSuddenEnd / spacingBetweenEachUVpiece * -1;

    this.hsvShader.setFloat('_stealthSustainSuddenStart', test2);
    this.hsvShader.setFloat('_stealthSustainSuddenEnd', test1);

    // Hidden math
    final holdPosFromHiddenStart:Float = holdPosFromReceptor - hStart;
    final holdPosFromHiddenEnd:Float = holdPosFromReceptor - hEnd;

    final test1:Float = holdPosFromHiddenStart / spacingBetweenEachUVpiece * -1;
    final test2:Float = holdPosFromHiddenEnd / spacingBetweenEachUVpiece * -1;

    this.hsvShader.setFloat('_stealthSustainHiddenStart', test1);
    this.hsvShader.setFloat('_stealthSustainHiddenEnd', test2);

    // FUCK ME

    sStart = whichStrumNote?.strumExtraModData?.vanish_SuddenStart ?? 202.5;
    sEnd = whichStrumNote?.strumExtraModData?.vanish_SuddenEnd ?? 125.0;

    hStart = whichStrumNote?.strumExtraModData?.vanish_HiddenStart ?? 475.0;
    hEnd = whichStrumNote?.strumExtraModData?.vanish_HiddenEnd ?? 397.5;

    final holdPosFromSuddenStart:Float = holdPosFromReceptor - sStart;
    final holdPosFromSuddenEnd:Float = holdPosFromReceptor - sEnd;

    final test1:Float = holdPosFromSuddenStart / spacingBetweenEachUVpiece * -1;
    final test2:Float = holdPosFromSuddenEnd / spacingBetweenEachUVpiece * -1;

    this.hsvShader.setFloat('_stealthSustainVanish_SuddenStart', test2);
    this.hsvShader.setFloat('_stealthSustainVanish_SuddenEnd', test1);

    final holdPosFromHiddenStart:Float = holdPosFromReceptor - hStart;
    final holdPosFromHiddenEnd:Float = holdPosFromReceptor - hEnd;

    final test1:Float = holdPosFromHiddenStart / spacingBetweenEachUVpiece * -1;
    final test2:Float = holdPosFromHiddenEnd / spacingBetweenEachUVpiece * -1;

    this.hsvShader.setFloat('_stealthSustainVanish_HiddenStart', test1);
    this.hsvShader.setFloat('_stealthSustainVanish_HiddenEnd', test2);
  }

  // reuse this vector2 and vector3 variable instead of creating a bunch of new ones all the time
  var tempVec2:Vector2 = new Vector2(0, 0);
  var tempVec3:Vector3D = new Vector3D(0, 0, 0);
  // Scratch state for the per-frame mesh builder. Sustains can call the
  // projection path hundreds of times per frame, so keep these objects alive.
  var clipInputVec3:Vector3D = new Vector3D(0, 0, 0);
  var clipPerspectivePivot:Vector2 = new Vector2(0, 0);
  var clipRotateOrigin:Vector2 = new Vector2(0, 0);
  var clipRotateRoot:Vector2 = new Vector2(0, 0);
  var clipRotatePoint:Vector2 = new Vector2(0, 0);
  var clipVertexBuffer:Array<Float> = [];
  var clipUVBuffer:Array<Float> = [];
  var clipIndexBuffer:Array<Int> = [];
  var clipColorBuffer:Array<Int> = [];
  var atlasVertexBuffer:Array<Float> = [];
  var atlasUVBuffer:Array<Float> = [];
  var atlasIndexBuffer:Array<Int> = [];
  var atlasColorBuffer:Array<Int> = [];

  function getHoldBodyFrame():FlxFrame
  {
    var name = animation?.curAnim?.name;
    if (name == null) return null;
    name = StringTools.replace(name, "tail", "hold");
    name = StringTools.replace(name, "holdend", "hold");
    name = StringTools.replace(name, "hold end", "hold piece");
    return getAnimationFrame(name);
  }

  /** The cap must use the same native pixel-to-screen scale as the body. */
  function getCapPixelHeight():Float
  {
    final body = getHoldBodyFrame();
    final cap = getAnimationFrame(animation?.curAnim?.name);
    if(cap == null) return 0;
    return cap.frame.height * (body != null && body.frame.width > 0 ? graphicWidth / body.frame.width : zoom);
  }

  /** Split repeats at their UV seam, so an atlas hold never tiles other sprites. */
  function buildAtlasHold(raw:Array<Float>, rawColors:Array<Int>, segments:Int, capFirst:Int, capTop:Float = 0, capBottom:Float = 1):Bool
  {
    if (frames == null || frames.frames.length <= 1) return false;
    var body = getHoldBodyFrame();
    var cap = getAnimationFrame(animation?.curAnim?.name);
    if (body == null || cap == null) return false;
    atlasVertexBuffer.resize(0);
    atlasUVBuffer.resize(0);
    atlasIndexBuffer.resize(0);
    atlasColorBuffer.resize(0);
    for (piece in 0...(segments + (capFirst >= 0 ? 1 : 0)))
    {
      var first = piece < segments ? piece * 2 : capFirst;
      var frame = piece < segments ? body : cap;
      // Flxframe.uv.right/height store right/bottom coordinates, not extents.
      // Sample texel centers so linear filtering cannot borrow the adjacent
      // packed sprite and draw a horizontal seam at every body repeat.
      final insetX = antialiasing ? 0.5 / graphic.width : 0.0;
      final insetY = antialiasing ? 0.5 / graphic.height : 0.0;
      final left = frame.uv.left + insetX, right = frame.uv.right - insetX;
      final top = frame.uv.top + insetY, bottom = frame.uv.bottom - insetY;
      var uvTop:Float = piece < segments ? top : FlxMath.lerp(top, bottom, capTop);
      var uvBottom:Float = piece < segments ? bottom : FlxMath.lerp(top, bottom, capBottom);
      var start = Std.int(atlasVertexBuffer.length / 2);
      for (corner in 0...4)
      {
        var source = first + corner;
        atlasVertexBuffer.push(raw[source * 2]);
        atlasVertexBuffer.push(raw[source * 2 + 1]);
        atlasUVBuffer.push(corner % 2 == 0 ? left : right);
        atlasUVBuffer.push(corner < 2 ? uvTop : uvBottom);
        atlasColorBuffer.push(rawColors[source * 2]);
      }
      atlasIndexBuffer.push(start); atlasIndexBuffer.push(start + 2); atlasIndexBuffer.push(start + 1);
      atlasIndexBuffer.push(start + 1); atlasIndexBuffer.push(start + 2); atlasIndexBuffer.push(start + 3);
    }
    setVerts(atlasVertexBuffer);
    setIndices(atlasIndexBuffer);
    setUVTData(atlasUVBuffer);
    if (colors == null) colors = new DrawData<Int>();
    colors.length = atlasColorBuffer.length;
    for (i in 0...atlasColorBuffer.length) colors[i] = atlasColorBuffer[i];
    return true;
  }

  /** Rebuild a vanilla straight sustain with tiled atlas frames instead of sampling neighboring atlas sprites. */
  function buildVanillaAtlasHold(source:DrawData<Float>, clipHeight:Float, partHeight:Float, bottomHeight:Float):Bool
  {
    if (frames == null || frames.frames.length <= 1) return false;
    final body = getHoldBodyFrame();
    final cap = getAnimationFrame(animation?.curAnim?.name);
    if (body == null || cap == null || body.frame.width <= 0 || body.frame.height <= 0) return false;

    final bodyPixelHeight:Float = body.frame.height * (graphicWidth / body.frame.width);
    final bodyDrawHeight:Float = Math.abs(source[5] - source[1]);
    final segments:Int = Std.int(FlxMath.bound(Math.ceil(bodyDrawHeight / Math.max(1, bodyPixelHeight)), 1, 256));
    clipVertexBuffer.resize(0);
    for (segment in 0...(segments + 1))
    {
      final t:Float = segment / segments;
      clipVertexBuffer.push(FlxMath.lerp(source[0], source[4], t));
      clipVertexBuffer.push(FlxMath.lerp(source[1], source[5], t));
      clipVertexBuffer.push(FlxMath.lerp(source[2], source[6], t));
      clipVertexBuffer.push(FlxMath.lerp(source[3], source[7], t));
    }

    if (renderEnd)
    {
      // Duplicate the body endpoint as the tail's top edge, then append its bottom edge.
      clipVertexBuffer.push(source[8]); clipVertexBuffer.push(source[9]);
      clipVertexBuffer.push(source[10]); clipVertexBuffer.push(source[11]);
      clipVertexBuffer.push(source[12]); clipVertexBuffer.push(source[13]);
      clipVertexBuffer.push(source[14]); clipVertexBuffer.push(source[15]);
    }

    clipColorBuffer.resize(clipVertexBuffer.length);
    for (i in 0...clipColorBuffer.length) clipColorBuffer[i] = color;
    final capHeight:Float = getCapPixelHeight();
    final capTop:Float = partHeight > 0 || capHeight <= 0 ? 0 : FlxMath.bound((bottomHeight - clipHeight) / capHeight, 0, bottomClip);
    final capFirst:Int = renderEnd ? (segments + 1) * 2 : -1;
    return buildAtlasHold(clipVertexBuffer, clipColorBuffer, segments, capFirst, capTop, bottomClip);
  }

  // 953.27ms with tracy. Ouch.
  // OPTIMISE ME!
  // Call this function to sample where a note would be at this strum position.

  function susSample(strumTimmy:Float, isRoot:Bool = false, dumbHeight:Float = 0):Void
  {
    strumTimmy = strumTimmy - whichStrumNote?.strumExtraModData?.strumPos ?? 0;
    var notePos:Float = parentStrumline.calculateNoteYPos(strumTimmy, multSpeed);

    if (
      parentStrumline.mods.mathCutOffCheck(notePos, noteData % (ExtraKeys.mania+1))
      || (
        !isRoot
        && whichStrumNote.strumExtraModData.noHoldMathShortcut < 0.5
        && hitNote
        && !missedNote
        && ((notePos < 0.5 && !flipY) || (notePos > -0.5 && flipY))
      )
    )
    {
      return;
    }

    resetFakeNote();
    noteModData.defaultValues();
    noteModData.alpha = fakeNote.alpha;
    noteModData.scaleX = fakeNote.scale.x;
    noteModData.scaleY = fakeNote.scale.y;
    noteModData.strumTime = strumTimmy;
    noteModData.direction = noteData % (ExtraKeys.mania+1);
    noteModData.curPos_unscaled = notePos;
    noteModData.whichStrumNote = whichStrumNote;
    noteModData.noteType = "hold";
    noteModData.width = graphicWidth;
    noteModData.height = 0;

    var scrollMult:Float = 1.0;
    for (mod in parentStrumline.mods.mods_speed)
    {
      if (mod.targetLane != -1 && noteModData.direction != mod.targetLane) continue;
      scrollMult *= mod.speedMath(noteModData.direction, noteModData.curPos_unscaled, parentStrumline, true);
    }
    for (mod in noteModData.noteMods)
    {
      if (mod.targetLane != -1 && noteModData.direction != mod.targetLane) continue;
      scrollMult *= mod.speedMath(noteModData.direction, noteModData.curPos_unscaled, parentStrumline, true);
    }
    noteModData.speedMod = scrollMult;

    // Center the ribbon on the head's actual skin geometry. Follow the live
    // receptor directly, avoiding a second layout calculation and allocation.
    noteModData.x = whichStrumNote.x + headCenterX - graphicWidth / 2;

    var sillyPos:Float = parentStrumline.calculateNoteYPos(noteModData.strumTime, multSpeed) * scrollMult;
    // calculateNoteYPos already resolves up/downscroll. Match the same native
    // head center as Note, instead of adding a fixed 4K-only lane offset.
    noteModData.y = whichStrumNote.y + sillyPos + headCenterY;

    // noteModData.x -= whichStrumNote.strumExtraModData.noteStyleOffsetX; // undo strum offset
    noteModData.y -= whichStrumNote.strumExtraModData.noteStyleOffsetY;

    noteModData.z = whichStrumNote.z;
    noteModData.curPos = sillyPos;

    for (mod in (parentStrumline.mods.mods_notes))
    {
      if (mod.targetLane != -1 && noteModData.direction != mod.targetLane) continue;
      mod.noteMath(noteModData, parentStrumline, true, false);
    }

    for (mod in noteModData.noteMods)
    {
      if (mod.targetLane != -1 && noteModData.direction != mod.targetLane) continue;
      mod.noteMath(noteModData, parentStrumline, true, false);
    }

    noteModData.funnyOffMyself();

    is3D = (whichStrumNote.strumExtraModData?.threeD ?? false) || (parentStrumline?.projection3D?.enabled ?? false);
    // old3Dholds = (whichStrumNote.strumExtraModData?.old3Dholds ?? false);
    old3Dholds = noteModData?.old3Dholds ?? false;

    fakeNote.applyNoteData(noteModData, !is3D);

    fakeNote.scale.x *= noteModData.scaleX2; // Account for scale2! Don't need to worry about angle... for now?
    fakeNote.scale.y *= noteModData.scaleY2;

    // The native head center above already handles downscroll alignment.

    tempVec2.x = fakeNote.x;
    tempVec2.y = fakeNote.y;

    if (
      old3Dholds
      || !is3D
    ) perspectiveShift.z = ModConstants.applyPerspective_returnScale(fakeNote, graphicWidth, 8 /*dumbHeight*/, noteModData.perspectiveOffset);

    // caluclate diff
    perspectiveShift.x = fakeNote.x - tempVec2.x;
    perspectiveShift.y = fakeNote.y - tempVec2.y;

    var scaleX = FlxMath.remapToRange(fakeNote.scale.x, 0, ModConstants.noteScale, 0, 1);
    var scaleY = FlxMath.remapToRange(fakeNote.scale.y, 0, ModConstants.noteScale, 0, 1);

    final forwardHolds:Bool = noteModData.usingForwardHolds();
    final straightHoldsModAmount:Float = noteModData.straightHolds;

    if (isRoot)
    {
      if (previousPiece != null)
      {
        holdRootX = previousPiece.holdRootX;
        holdRootY = previousPiece.holdRootY;
        holdRootZ = previousPiece.holdRootZ;
        // holdRootAngle = previousPiece.holdRootAngle;
        holdRootScaleX = previousPiece.holdRootScaleX;
        holdRootScaleY = previousPiece.holdRootScaleY;
      }
      else
      {
        holdRootX = fakeNote.x;
        holdRootY = fakeNote.y;
        holdRootZ = fakeNote.z;
        holdRootScaleX = scaleX;
        holdRootScaleY = scaleY;
      }
    }
    else
    {
      if (forwardHolds) // Prevents holds from going backwards
      {
        var flipThingy:Bool = flipY;
        if (noteModData.getReverse() > 0.5)
        {
          flipThingy = !flipThingy;
        }

        if ((flipThingy && fakeNote.y > holdRootY) || (!flipThingy && fakeNote.y < holdRootY))
        {
          fakeNote.y = FlxMath.lerp(fakeNote.y, holdRootY, 1.0);
        }
      }

      if (straightHoldsModAmount != 0)
      {
        fakeNote.x = FlxMath.lerp(fakeNote.x, holdRootX, straightHoldsModAmount);
        fakeNote.z = FlxMath.lerp(fakeNote.z, holdRootZ, straightHoldsModAmount);
        scaleX = FlxMath.lerp(scaleX, holdRootScaleX, straightHoldsModAmount);
        scaleY = FlxMath.lerp(scaleY, holdRootScaleY, straightHoldsModAmount);
      }
    }
    fakeNote.scale.set(scaleX, scaleY);

    if ((!is3D || old3Dholds) && !(parentStrumline?.projection3D?.enabled ?? false))
    {
      ModConstants.playfieldSkew(
        fakeNote,
        noteModData.skewX_playfield,
        noteModData.skewY_playfield,
        whichStrumNote.strumExtraModData.playfieldX,
        whichStrumNote.strumExtraModData.playfieldY,
        (graphicWidth / 2),
        0
      );
      // undo the strum skew
      fakeNote.x -= whichStrumNote.strumExtraModData.skewMovedX;
      fakeNote.y -= whichStrumNote.strumExtraModData.skewMovedY;
      fakeNote.skew.x += noteModData.skewX_playfield;
      fakeNote.skew.y += noteModData.skewY_playfield;
    }

    // temp fix for sus notes covering the entire fucking screen
    if (fakeNote.z > zCutOff)
    {
      fakeNote.alpha = 0;
      fakeNote.scale.set(0.0, 0.0);
    }
  }

  var zCutOff:Float = 835;
  var is3D:Bool = false;

  function applyPerspective(pos:Vector3D, rotatePivot:Vector2):Vector2
  {
    if ((!is3D || old3Dholds) && !(parentStrumline?.projection3D?.enabled ?? false))
    {
      tempVec2.setTo(pos.x, pos.y);

      // apply skew
      // Currently doesn't work when the sustain moves on the z axis!
      var xPercent_SkewOffset:Float =
        tempVec2.x
        - fakeNote.x
        - (graphicWidth / 2 * (perspectiveShift.z)); // this is dumb but at least for the time being, it makes the disconnect less bad.
      if (fakeNote.skew.y != 0) tempVec2.y += xPercent_SkewOffset * Math.tan(fakeNote.skew.y * FlxAngle.TO_RAD);
      return tempVec2;
    }
    else
    {
      tempVec3.setTo(pos.x, pos.y, pos.z);

      // apply skew
      var xPercent_SkewOffset:Float = tempVec3.x - fakeNote.x - (graphicWidth / 2);
      if (fakeNote.skew.y != 0) tempVec3.y += xPercent_SkewOffset * Math.tan(fakeNote.skew.y * FlxAngle.TO_RAD);

      // Rotate
      final angleY:Float = noteModData.angleY;

      tempVec2.setTo(tempVec3.x, tempVec3.z);
      clipPerspectivePivot.setTo(rotatePivot.x, tempVec3.z);
      rotateAroundInPlace(clipPerspectivePivot, tempVec2, angleY);
      tempVec3.x = tempVec2.x;
      tempVec3.z = tempVec2.y;

      // v0.8.0a -> playfield skewing
      var playfieldSkewOffset_Y:Float = pos.x - (whichStrumNote?.strumExtraModData?.playfieldX ?? FlxG.width / 2);
      var playfieldSkewOffset_X:Float = pos.y - (whichStrumNote?.strumExtraModData?.playfieldY ?? FlxG.height / 2);

      if (noteModData.skewX_playfield != 0) tempVec3.x += playfieldSkewOffset_X * Math.tan(noteModData.skewX_playfield * FlxAngle.TO_RAD);
      if (noteModData.skewY_playfield != 0) tempVec3.y += playfieldSkewOffset_Y * Math.tan(noteModData.skewY_playfield * FlxAngle.TO_RAD);

      var playfieldSkewOffset_Z:Float = pos.y - (whichStrumNote?.strumExtraModData?.playfieldY ?? FlxG.height / 2);
      if (noteModData.skewZ_playfield != 0) tempVec3.z += playfieldSkewOffset_Z * Math.tan(noteModData.skewZ_playfield * FlxAngle.TO_RAD);

      if (parentStrumline?.projection3D != null) parentStrumline.projection3D.transform(tempVec3);
      tempVec3.z *= 0.001;
      final thisNotePos:Vector3D = ModConstants.perspectiveMath(tempVec3, 0, 0, noteModData.perspectiveOffset);
      tempVec2.setTo(thisNotePos.x, thisNotePos.y);
      return tempVec2;
    }
  }

  /** Projects raw coordinates without allocating a temporary Vector3D. */
  inline function applyPerspectiveAt(x:Float, y:Float, z:Float, rotatePivot:Vector2):Vector2
  {
    clipInputVec3.setTo(x, y, z);
    return applyPerspective(clipInputVec3, rotatePivot);
  }

  /** Rotates a point in place to avoid ModConstants.rotateAround allocations. */
  function rotateAroundInPlace(origin:Vector2, point:Vector2, degrees:Float):Vector2
  {
    if (degrees == 0) return point;
    final angle:Float = degrees * FlxAngle.TO_RAD;
    final dx:Float = point.x - origin.x;
    final dy:Float = point.y - origin.y;
    final cos:Float = FlxMath.fastCos(angle);
    final sin:Float = FlxMath.fastSin(angle);
    point.setTo(origin.x + cos * dx - sin * dy, origin.y + sin * dx + cos * dy);
    return point;
  }

  var spiralHoldOldMath:Bool = false;
  var tinyOffsetForSpiral:Float = 0.01;
  var lastOrientAngle:Float = 0; // same bandaid fix for orient.
  private var holdRootX:Float = 0.0;
  private var holdRootY:Float = 0.0;
  private var holdRootZ:Float = 0.0;
  // private var holdRootAngle:Float = 0.0;
  // private var holdRootAlpha:Float = 0.0;
  private var holdRootScaleX:Float = 1.0;
  private var holdRootScaleY:Float = 1.0;

  private function clipTimeThing(songTimmy:Float, strumtimm:Float, piece:Int = 0):Float
  {
    var returnVal:Float = 0.0;
    // if (hitNote && !missedNote) returnVal = songTimmy - strumTime;
    if (!(hitNote && !missedNote)) return 0.0;
    if (songTimmy >= strumtimm)
    {
      returnVal = songTimmy - strumtimm;
      returnVal -= (grain * tinyOffsetForSpiral) * piece;
    }
    if (returnVal < 0) returnVal = 0;
    return returnVal;
  }

  // If set to false, will disable the hold being hidden when being dropped
  public var hideOnMiss:Bool = true;
  // The angle the hold note is coming from with spiral holds! used for hold covers!
  public var baseAngle:Float = 0;
  // TEST
  // public var distanceFromReceptor_pos:Float = 0;
  public var distanceFromReceptor_unscaledpos:Float = 0;
  // The lower the number, the more hold segments are rendered and calculated!
  public var grain:Float = ModConstants.defaultHoldGrain;

  var bodyLength:Float = 0;

  /**
   * Sets up new vertex and UV data to clip the trail.
   * @param songTime	The time to clip the note at, in milliseconds.
   * @param uvSetup	Should UV's be updated?.
   */
  public function updateClipping_mods(?songTime:Float, uvSetup:Bool = true):Void
  {
    parentStrumline?.getFieldProjection3D();
    // Skip all the logic if this note is considered a 'miss' and we already was hit.
    if (hitNote && missedNote && hideOnMiss)
    {
      visible = false;
      return;
    }

    // Make sure we're at the proper position!
    // This is cuz hold notes are always set to this exact position, then the tris are set to make it appear where it needs to be on the screen.
    // Done cuz I'm lazy and it made the calcs easier lol
    this.x = noteModData.x;
    this.y = noteModData.y;
    if (fakeNote == null) fakeNote = new ZSprite();
    // Honor explicit gameplay/probe timestamps; use the conductor only for
    // legacy callers that omit the argument.
    final songTimmy:Float = songTime ?? ModConstants.getSongPosition();
    whichStrumNote = parentStrumline.getByColumn(noteData);

    // Moved the first susSample point to be much earlier so that we can also get the current mod values for how we should render he rest of this hold
    // (such as are we using spiral holds for example?)
    final clippingTimeOffset:Float = clipTimeThing(songTimmy, strumTime);
    extraHoldRootInfo(this.strumTime);
    susSample(this.strumTime + clippingTimeOffset, true, 0);

    grain = noteModData?.holdGrain ?? ModConstants.defaultPathGrain;

    // Long hold logic:
    var longHolds:Float = noteModData?.longHolds ?? 0;
    // longHolds = parentStrumline?.mods?.longHolds[noteData % (ExtraKeys.mania+1)] ?? 0;
    if (longHolds != 0)
    {
      var percentageTillCompletion_part:Float = 0;
      if (songTimmy >= strumTime) percentageTillCompletion_part = songTimmy - strumTime;
      if (percentageTillCompletion_part < 0) percentageTillCompletion_part = 0;
      var percentageTillCompletion:Float = percentageTillCompletion_part / fullSustainLength;
      percentageTillCompletion = FlxMath.bound(percentageTillCompletion, 0, 1); // clamp
      percentageTillCompletion = 1 - percentageTillCompletion;
      longHolds *= percentageTillCompletion;
    }
    longHolds += 1;

    final endPixelSize:Float = getCapPixelHeight() * endOffset;
    final scroll:Float = (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed;
    final endCapTime:Float = endPixelSize / (Constants.PIXELS_PER_MS * scroll);

    // bodyLength refers to the entire sustainLength MINUS the end cap.
    bodyLength = renderEnd ? fullSustainLength - endCapTime : fullSustainLength;
    if (bodyLength < 0) bodyLength = 0;
    final sussyLength:Float = bodyLength;

    holdResolution = Math.floor(sussyLength * longHolds / grain);

    if (holdResolution < 1) // To ensure UV's dont break (lol???)
    {
      holdResolution = 1;
    }
    // Match the atlas-hold builder's existing 256-segment ceiling. Without this,
    // very long holds can generate arbitrarily large per-frame mesh buffers.
    if (holdResolution > 256) holdResolution = 256;

    // Renders the holds to face the direction of travel.
    final spiralHolds:Bool = noteModData.usingSpiralHolds();

    final holdNoteJankX:Float = ModConstants.holdNoteJankX * -1;
    final holdNoteJankY:Float = ModConstants.holdNoteJankY * -1;

    var testCol:Array<Int> = clipColorBuffer;
    var vertices:Array<Float> = clipVertexBuffer;
    var uvtData:Array<Float> = clipUVBuffer;
    var noteIndices:Array<Int> = clipIndexBuffer;
    testCol.resize(0);
    vertices.resize(0);
    uvtData.resize(0);
    noteIndices.resize(0);

    // to keep the face normal facing towards the camera for culling.
    var dumbAlt:Bool = true;
    for (i in 0...Std.int(holdResolution * 2))
    {
      if (dumbAlt)
      {
        noteIndices.push(i + 0);
        noteIndices.push(i + 2);
        noteIndices.push(i + 1);
      }
      else
      {
        noteIndices.push(i + 0);
        noteIndices.push(i + 1);
        noteIndices.push(i + 2);
      }
      dumbAlt = !dumbAlt;
    }
    // add cap
    var highestNumSoFar_:Int = Std.int((holdResolution * 2) - 1 + 2);
    noteIndices.push(highestNumSoFar_ + 0 + 1);
    noteIndices.push(highestNumSoFar_ + 2 + 1);
    noteIndices.push(highestNumSoFar_ + 1 + 1);

    noteIndices.push(highestNumSoFar_ + 0 + 2);
    noteIndices.push(highestNumSoFar_ + 1 + 2);
    noteIndices.push(highestNumSoFar_ + 2 + 2);

    // Strumline stores the remaining duration once the player is holding the
    // note. Do not subtract elapsed time a second time in that case.
    final clipLength:Float = hitNote ? sustainLength : sustainLength - (songTimmy - strumTime);
    var clipHeight:Float = FlxMath.bound(sustainHeight(clipLength, (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed), 0, graphicHeight);
    if (clipHeight <= 0.05)
    {
      visible = false;
      return;
    }

    final holdWidth = graphicWidth;

    var scaleTest = fakeNote.scale.x;
    var widthScaled = holdWidth * scaleTest;
    var scaleChange = widthScaled - holdWidth;
    var holdLeftSide = 0 - (scaleChange / 2);
    var holdRightSide = widthScaled - (scaleChange / 2);

    // ===HOLD VERTICES==
    // V0.7.4a -> Updated UV textures to not be stupid anymore. (0 -> 1 -> 2 -> 3) since we can just use the repeating texture power of drawTriangles.

    var uvClip:Float = 0.0;
    if (hitNote && !missedNote && (sussyLength * longHolds) > 0)
    {
      // Fraction of the (possibly lengthened) hold that has been clipped, in UV units
      uvClip = (clippingTimeOffset / (sussyLength * longHolds)) * holdResolution;
      uvClip = Math.max(0, uvClip);
    }

    if (uvSetup)
    {
      uvtData[0 * 2] = (1 / 4) * (noteData % 4); // 0%/25%/50%/75% of the way through the image
      uvtData[0 * 2 + 1] = uvClip;
      uvtData[1 * 2] = uvtData[0 * 2] + (1 / 8); // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left)
      uvtData[1 * 2 + 1] = uvClip;
    }

    // grab left vert
    clipRotateOrigin.setTo(fakeNote.x + holdLeftSide, fakeNote.y);
    var rotateOrigin:Vector2 = clipRotateOrigin;
    // move rotateOrigin to be inbetween the left and right vert so it's centered
    rotateOrigin.x += ((fakeNote.x + holdRightSide) - (fakeNote.x + holdLeftSide)) / 2;
    var vert:Vector2 = applyPerspectiveAt(fakeNote.x + holdLeftSide, fakeNote.y, fakeNote.z, rotateOrigin);

    // Top left
    vertices[0 * 2] = vert.x; // Inline with left side
    vertices[0 * 2 + 1] = vert.y;

    testCol[0 * 2] = fakeNote.color;
    testCol[0 * 2 + 1] = fakeNote.color;
    testCol[1 * 2] = fakeNote.color;
    testCol[1 * 2 + 1] = fakeNote.color;

    this.color = fakeNote.color;
    this.alpha = fakeNote.alpha;
    this.z = fakeNote.z; // for z ordering

    if (useHSVShader && this.hsvShader != null)
    {
      this.hsvShader.stealthGlow = fakeNote.stealthGlow;
      this.hsvShader.stealthGlowBlue = fakeNote.stealthGlowBlue;
      this.hsvShader.stealthGlowGreen = fakeNote.stealthGlowGreen;
      this.hsvShader.stealthGlowRed = fakeNote.stealthGlowRed;
    }

    // Top right
    vert = applyPerspectiveAt(fakeNote.x + holdRightSide, fakeNote.y, fakeNote.z, rotateOrigin);
    vertices[1 * 2] = vert.x;
    vertices[1 * 2 + 1] = vert.y; // Inline with top left vertex

    var holdPieceStrumTime:Float = 0.0;

    var previousSampleX:Float = fakeNote.x;
    var previousSampleY:Float = fakeNote.y;

    var rightSideOffX:Float = 0;
    var rightSideOffY:Float = 0;

    // THE REST, HOWEVER...
    for (k in 0...holdResolution)
    {
      var i:Int = (k + 1) * 2;

      holdPieceStrumTime = this.strumTime + ((sussyLength / holdResolution) * (k + 1) * longHolds);
      var tm:Float = holdPieceStrumTime;
      if (spiralHolds && !spiralHoldOldMath)
      {
        // ever so slightly offset the time so that it never hits 0, 0 on the strum time so spiral hold can do its magic
        tm += (k + 1) * (grain * tinyOffsetForSpiral);
      }
      susSample(tm + clipTimeThing(songTimmy, holdPieceStrumTime), false, sussyLength / holdResolution);

      scaleTest = fakeNote.scale.x;
      widthScaled = holdWidth * scaleTest;
      scaleChange = widthScaled - holdWidth;
      holdLeftSide = 0 - (scaleChange / 2);
      holdRightSide = widthScaled - (scaleChange / 2);

      // grab left vert
      clipRotateOrigin.setTo(fakeNote.x + holdLeftSide, fakeNote.y);
      var rotateOrigin:Vector2 = clipRotateOrigin;
      // move rotateOrigin to be inbetween the left and right vert so it's centered
      rotateOrigin.x += ((fakeNote.x + holdRightSide) - (fakeNote.x + holdLeftSide)) / 2;

      var vert:Vector2 = applyPerspectiveAt(fakeNote.x + holdLeftSide, fakeNote.y, fakeNote.z, rotateOrigin);

      // Bottom left
      vertices[i * 2] = vert.x; // Inline with left side
      vertices[i * 2 + 1] = vert.y;

      if (spiralHolds && spiralHoldOldMath)
      {
        var calculateAngleDif:Float = 0;
        var a:Float = (fakeNote.y - previousSampleY) * -1; // height
        var b:Float = (fakeNote.x - previousSampleX); // length
        var angle:Float = Math.atan(b / a);
        angle *= (180 / Math.PI);
        calculateAngleDif = angle;
        tempVec2.setTo(vertices[i * 2], vertices[i * 2 + 1]);
        clipRotatePoint.setTo(fakeNote.x + holdRightSide, vertices[i * 2 + 1]);
        var thing:Vector2 = rotateAroundInPlace(tempVec2, clipRotatePoint, calculateAngleDif);
        rightSideOffX = thing.x;
        rightSideOffY = thing.y;
        previousSampleX = fakeNote.x;
        previousSampleY = fakeNote.y;
        if (k == 0) // to orient the root of the hold properly!
        {
          var scuffedDifferenceX:Float = fakeNote.x + holdRightSide - rightSideOffX;
          var scuffedDifferenceY:Float = vertices[i * 2 + 1] - rightSideOffY;
          vertices[(i + 1 - 2) * 2] -= scuffedDifferenceX;
          vertices[(i + 1 - 2) * 2 + 1] -= scuffedDifferenceY;
        }
        // Bottom right
        vertices[(i + 1) * 2] = rightSideOffX;
        vertices[(i + 1) * 2 + 1] = rightSideOffY;
      }
      else if (spiralHolds)
      {
        var affectRoot:Bool = (k == 0);
        var angle:Float = 0;
        var a:Float = (fakeNote.y - previousSampleY) * -1; // height
        var b:Float = (fakeNote.x - previousSampleX); // length
        if (!(a == 0 && b == 0)) // if we're in the same spot...
        {
          angle = Math.atan2(b, a);
          lastOrientAngle = angle;
        }
        else
        {
          angle = lastOrientAngle; // alternatively, instead of previous sample we could try sampling forward instead of where we *would* be without any clipping being applied
        }
        var calculateAngleDif:Float = angle * (180 / Math.PI);

        // rotate right point
        clipRotatePoint.setTo(fakeNote.x + holdRightSide, fakeNote.y);
        var thing:Vector2 = rotateAroundInPlace(rotateOrigin, clipRotatePoint, calculateAngleDif);
        thing = applyPerspectiveAt(thing.x, thing.y, fakeNote.z, rotateOrigin);
        rightSideOffX = thing.x;
        rightSideOffY = thing.y;

        // Bottom right
        vertices[(i + 1) * 2] = rightSideOffX;
        vertices[(i + 1) * 2 + 1] = rightSideOffY;

        // left
        clipRotatePoint.setTo(fakeNote.x + holdLeftSide, fakeNote.y);
        thing = rotateAroundInPlace(rotateOrigin, clipRotatePoint, calculateAngleDif);
        thing = applyPerspectiveAt(thing.x, thing.y, fakeNote.z, rotateOrigin);
        rightSideOffX = thing.x;
        rightSideOffY = thing.y;

        vertices[(i) * 2] = rightSideOffX;
        vertices[(i) * 2 + 1] = rightSideOffY;

        if (affectRoot)
        {
          baseAngle = calculateAngleDif;

          clipRotateRoot.setTo(vertices[(i - 2) * 2], vertices[(i - 2) * 2 + 1]);
          var rotateOrigin_rooter:Vector2 = clipRotateRoot;
          // move rotateOrigin to be inbetween the left and right vert so it's centered
          rotateOrigin_rooter.x += (vertices[(i - 2 + 1) * 2] - vertices[(i - 2) * 2]) / 2;

          clipRotatePoint.setTo(vertices[(i - 2) * 2], vertices[(i - 2) * 2 + 1]);
          thing = rotateAroundInPlace(rotateOrigin_rooter, clipRotatePoint, calculateAngleDif);

          vertices[(i - 2) * 2] = thing.x;
          vertices[(i - 2) * 2 + 1] = thing.y;

          clipRotatePoint.setTo(vertices[(i - 2 + 1) * 2], vertices[(i - 2 + 1) * 2 + 1]);
          thing = rotateAroundInPlace(rotateOrigin_rooter, clipRotatePoint, calculateAngleDif);

          vertices[(i - 2 + 1) * 2] = thing.x;
          vertices[(i - 2 + 1) * 2 + 1] = thing.y;
        }
        previousSampleX = fakeNote.x;
        previousSampleY = fakeNote.y;
      }
      else
      {
        // Bottom right
        var vert:Vector2 = applyPerspectiveAt(fakeNote.x + holdRightSide, fakeNote.y, fakeNote.z, rotateOrigin);
        vertices[(i + 1) * 2] = vert.x;
        vertices[(i + 1) * 2 + 1] = vert.y;
      }

      testCol[i * 2] = fakeNote.color;
      testCol[i * 2 + 1] = fakeNote.color;
      testCol[(i + 1) * 2] = fakeNote.color;
      testCol[(i + 1) * 2 + 1] = fakeNote.color;
    }

    if (uvSetup)
    {
      for (k in 0...holdResolution)
      {
        final i = (k + 1) * 2;

        // Bottom left
        uvtData[i * 2] = uvtData[0 * 2]; // 0%/25%/50%/75% of the way through the image
        final originalV:Float = 1 * (k + 1);
        uvtData[i * 2 + 1] = Math.max(originalV, uvClip);

        // Bottom right
        uvtData[(i + 1) * 2] = uvtData[1 * 2]; // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left)
        uvtData[(i + 1) * 2 + 1] = uvtData[i * 2 + 1]; // bottom bound
      }
    }

    // === END CAP VERTICES ===
    if (renderEnd)
    {
      final endvertsoftrail:Int = (holdResolution * 2);
      var highestNumSoFar:Int = endvertsoftrail + 2;

      // Top left
      vertices[highestNumSoFar * 2] = vertices[endvertsoftrail * 2]; // Inline with bottom left vertex of hold
      vertices[highestNumSoFar * 2 + 1] = vertices[endvertsoftrail * 2 + 1]; // Inline with bottom left vertex of hold
      testCol[highestNumSoFar * 2] = testCol[endvertsoftrail * 2];
      testCol[highestNumSoFar * 2 + 1] = testCol[endvertsoftrail * 2 + 1];

      // Top right
      highestNumSoFar += 1;
      vertices[highestNumSoFar * 2] = vertices[(endvertsoftrail + 1) * 2]; // Inline with bottom right vertex of hold
      vertices[highestNumSoFar * 2 + 1] = vertices[(endvertsoftrail + 1) * 2 + 1]; // Inline with bottom right vertex of hold
      testCol[highestNumSoFar * 2] = testCol[(endvertsoftrail + 1) * 2]; // Inline with bottom right vertex of hold
      testCol[highestNumSoFar * 2 + 1] = testCol[(endvertsoftrail + 1) * 2 + 1]; // Inline with bottom right vertex of hold

      // The bottom verts needs to be sampled from time!

      final sillyEndOffset:Float = endPixelSize / (Constants.PIXELS_PER_MS * scroll) * 1.75; // the magic number still lives
      holdPieceStrumTime = this.strumTime + (sussyLength * longHolds) + sillyEndOffset;
      var tm_end:Float = holdPieceStrumTime;
      if (spiralHolds && !spiralHoldOldMath)
      {
        tm_end += holdResolution * (grain * tinyOffsetForSpiral); // ever so slightly offset the time so that it never hits 0, 0 on the strum time so spiral hold can do its magic
      }
      susSample(tm_end + clipTimeThing(songTimmy, holdPieceStrumTime), false, sillyEndOffset);

      scaleTest = fakeNote.scale.x;
      widthScaled = holdWidth * scaleTest;
      scaleChange = widthScaled - holdWidth;
      holdLeftSide = 0 - (scaleChange / 2);
      holdRightSide = widthScaled - (scaleChange / 2);

      // Bottom left
      highestNumSoFar += 1;

      // grab left vert
      clipRotateOrigin.setTo(fakeNote.x + holdLeftSide, fakeNote.y);
      var rotateOrigin:Vector2 = clipRotateOrigin;
      // move rotateOrigin to be inbetween the left and right vert so it's centered
      rotateOrigin.x += ((fakeNote.x + holdRightSide) - (fakeNote.x + holdLeftSide)) / 2;

      vert = applyPerspectiveAt(fakeNote.x + holdLeftSide, fakeNote.y, fakeNote.z, rotateOrigin);
      vertices[highestNumSoFar * 2] = vert.x;
      vertices[highestNumSoFar * 2 + 1] = vert.y;
      testCol[highestNumSoFar * 2] = fakeNote.color;
      testCol[highestNumSoFar * 2 + 1] = fakeNote.color;

      // Bottom right
      highestNumSoFar += 1;
      vert = applyPerspectiveAt(fakeNote.x + holdRightSide, fakeNote.y, fakeNote.z, rotateOrigin);
      vertices[highestNumSoFar * 2] = vert.x;
      vertices[highestNumSoFar * 2 + 1] = vert.y;
      testCol[highestNumSoFar * 2] = fakeNote.color;
      testCol[highestNumSoFar * 2 + 1] = fakeNote.color;
      if (spiralHolds && !spiralHoldOldMath)
      {
        var a:Float = (fakeNote.y - previousSampleY) * -1; // height
        var b:Float = (fakeNote.x - previousSampleX); // length
        var angle:Float = Math.atan2(b, a);
        var calculateAngleDif:Float = angle * (180 / Math.PI);

        var ybeforerotate:Float = vertices[(highestNumSoFar - 1) * 2 + 1];

        // grab left vert
        rotateOrigin.setTo(vertices[(highestNumSoFar - 1) * 2], vertices[(highestNumSoFar - 1) * 2 + 1]);
        // move rotateOrigin to be inbetween the left and right vert so it's centered
        rotateOrigin.x += (vertices[highestNumSoFar * 2] - rotateOrigin.x) / 2;

        // rotate right point
        clipRotatePoint.setTo(vertices[highestNumSoFar * 2], vertices[highestNumSoFar * 2 + 1]);

        var thing = rotateAroundInPlace(rotateOrigin, clipRotatePoint, calculateAngleDif);

        vertices[highestNumSoFar * 2 + 1] = thing.y;
        vertices[highestNumSoFar * 2] = thing.x;

        clipRotatePoint.setTo(vertices[(highestNumSoFar - 1) * 2], ybeforerotate);
        var thing = rotateAroundInPlace(rotateOrigin, clipRotatePoint, calculateAngleDif);
        vertices[(highestNumSoFar - 1) * 2 + 1] = thing.y;
        vertices[(highestNumSoFar - 1) * 2] = thing.x;
      }
      else if (spiralHolds && spiralHoldOldMath)
      {
        var calculateAngleDif:Float = 0;
        var a:Float = (fakeNote.y - previousSampleY) * -1; // height
        var b:Float = (fakeNote.x - previousSampleX); // length
        var angle:Float = Math.atan(b / a);
        angle *= (180 / Math.PI);
        calculateAngleDif = angle;

        tempVec2.setTo(vertices[(highestNumSoFar - 1) * 2], vertices[(highestNumSoFar - 1) * 2 + 1]);
        clipRotatePoint.setTo(vertices[highestNumSoFar * 2], vertices[highestNumSoFar * 2 + 1]);
        var thing = rotateAroundInPlace(tempVec2, clipRotatePoint, calculateAngleDif);
        vertices[highestNumSoFar * 2 + 1] = thing.y;
        vertices[highestNumSoFar * 2] = thing.x;
      }

      if (uvSetup)
      {
        highestNumSoFar = (holdResolution * 2) + 2;

        var endClipAmount:Float = 0.0;
        if (hitNote && !missedNote && sillyEndOffset > 0)
        {
          // Time that has been clipped past the end of the body
          final timePastBody:Float = clipTimeThing(songTimmy, this.strumTime + (sussyLength * longHolds));
          endClipAmount = FlxMath.bound(timePastBody / sillyEndOffset, 0, 1);
        }

        var capTopV:Float = endClipAmount * bottomClip;

        // === END CAP UVs ===
         // Top left
        uvtData[highestNumSoFar * 2] = uvtData[2 * 2] + (1 / 8); // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left of hold)
        uvtData[highestNumSoFar * 2 + 1] = capTopV;

        // Top right
        uvtData[(
          highestNumSoFar
          + 1
        ) * 2] = uvtData[highestNumSoFar * 2] + (1 / 8); // 25%/50%/75%/100% of the way through the image (1/8th past the top left of cap)
        uvtData[(highestNumSoFar + 1) * 2 + 1] = capTopV;

        // Bottom left
        uvtData[(
          highestNumSoFar
          + 2
        ) * 2] = uvtData[highestNumSoFar * 2]; // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left of hold)
        uvtData[(highestNumSoFar + 2) * 2 + 1] = bottomClip; // bottom bound

        // Bottom right
        uvtData[(
          highestNumSoFar
          + 3
        ) * 2] = uvtData[(highestNumSoFar + 1) * 2]; // 25%/50%/75%/100% of the way through the image (1/8th past the top left of cap)
        uvtData[(highestNumSoFar + 3) * 2 + 1] = uvtData[(highestNumSoFar + 2) * 2 + 1]; // bottom bound
      }
    }

    for (k in 0...vertices.length)
    {
      if (k % 2 == 1)
      { // all y verts
        vertices[k] += holdNoteJankY;
      }
      else
      {
        vertices[k] += holdNoteJankX;

        // If for whatever reason we need to rotate based on angle (like cuz of a draw func for playfields?)
        if (this.angle != 0 && vertices.length % 2 == 0)
        {
          // assume +1 means we access the y vert
          tempVec2.setTo(vertices[k], vertices[k + 1]);
          clipRotateRoot.setTo(holdRootX, holdRootY); // TEMP FOR NOW
          rotateAroundInPlace(clipRotateRoot, tempVec2, this.angle);
          vertices[k] = tempVec2.x;
          vertices[k + 1] = tempVec2.y;
        }
      }
    }
    final capFirst:Int = renderEnd ? (holdResolution + 1) * 2 : -1;
    final capTop:Float = capFirst >= 0 ? uvtData[capFirst * 2 + 1] : 0;
    if (buildAtlasHold(vertices, testCol, holdResolution, capFirst, capTop, bottomClip))
    {
      waitTillModUpdate = false;
      return;
    }
    setVerts(vertices);
    setIndices(noteIndices);
    if (colors == null || colors.length != testCol.length)
    {
      colors = new DrawData<Int>(testCol.length, false, testCol);
    }
    else
    {
      for (k in 0...testCol.length) colors[k] = testCol[k];
    }

    if (uvSetup)
    {
      // V0.8.0a -> Can now modify hold UV's!
      for (k in 0...uvtData.length)
      {
        if (k % 2 == 1)
        { // all y verts
          uvtData[k] -= 0.5;
          uvtData[k] *= uvScale.y;
          uvtData[k] += 0.5;
          uvtData[k] += uvOffset.y;
        }
        else
        {
          uvtData[k] -= 0.5; // try to scale from center
          uvtData[k] *= uvScale.x;
          uvtData[k] += 0.5;
          uvtData[k] += uvOffset.x / 4;
        }
      }

      setUVTData(uvtData);
    }
    waitTillModUpdate = false;
  }

  function setVerts(vertices:Array<Float>):Void
  {
    this.vertices_array = vertices;
    setVertices(vertices);
  }

  public var uvScale:Vector2 = new Vector2(1.0, 1.0);
  public var uvOffset:Vector2 = new Vector2(0.0, 0.0);

  /**
   * Sets up new vertex and UV data to clip the trail.
   * If flipY is true, top and bottom bounds swap places.
   * @param songTime	The time to clip the note at, in milliseconds.
   */
  public function updateClipping_Vanilla(songTime:Float = 0):Void
  {
    final clipLength:Float = hitNote ? sustainLength : sustainLength - (songTime - strumTime);
    var clipHeight:Float = sustainHeight(clipLength, (parentStrumline?.scrollSpeed ?? 1.0) * multSpeed).clamp(0, graphicHeight);
    if (clipHeight <= 0.1)
    {
      visible = false;
      return;
    }
    else
    {
      visible = true;
    }

    var bottomHeight:Float = renderEnd ? getCapPixelHeight() * endOffset : 0;
    var partHeight:Float = clipHeight - bottomHeight;

    // ===HOLD VERTICES==
    // Top left
    vertices[0 * 2] = 0.0; // Inline with left side
    vertices[0 * 2 + 1] = flipY ? clipHeight : graphicHeight - clipHeight;

    // Top right
    vertices[1 * 2] = graphicWidth;
    vertices[1 * 2 + 1] = vertices[0 * 2 + 1]; // Inline with top left vertex

    // Bottom left
    vertices[2 * 2] = 0.0; // Inline with left side
    vertices[2 * 2 + 1] = if (partHeight > 0)
    {
      // flipY makes the sustain render upside down.
      flipY ? (renderEnd ? bottomHeight : 0.0) : vertices[1] + partHeight;
    }
    else
    {
      vertices[0 * 2 + 1]; // Inline with top left vertex (no partHeight available)
    }

    // Bottom right
    vertices[3 * 2] = graphicWidth;
    vertices[3 * 2 + 1] = vertices[2 * 2 + 1]; // Inline with bottom left vertex

    // ===HOLD UVs===

    // The UVs are a bit more complicated.
    // UV coordinates are normalized, so they range from 0 to 1.
    // We are expecting an image containing 8 horizontal segments, each representing a different colored hold note followed by its end cap.

    uvtData[0 * 2] = 1 / 4 * (noteData % 4); // 0%/25%/50%/75% of the way through the image
    uvtData[0 * 2 + 1] = (-partHeight) / getAnimationFrame(animation?.curAnim?.name).frame.height / zoom; // top bound
    // Top left

    // Top right
    uvtData[1 * 2] = uvtData[0 * 2] + 1 / 8; // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left)
    uvtData[1 * 2 + 1] = uvtData[0 * 2 + 1]; // top bound

    // Bottom left
    uvtData[2 * 2] = uvtData[0 * 2]; // 0%/25%/50%/75% of the way through the image
    uvtData[2 * 2 + 1] = 0.0; // bottom bound

    // Bottom right
    uvtData[3 * 2] = uvtData[1 * 2]; // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left)
    uvtData[3 * 2 + 1] = uvtData[2 * 2 + 1]; // bottom bound

    // === END CAP VERTICES ===
    // Top left
    vertices[4 * 2] = vertices[2 * 2]; // Inline with bottom left vertex of hold
    vertices[4 * 2 + 1] = vertices[2 * 2 + 1]; // Inline with bottom left vertex of hold

    // Top right
    vertices[5 * 2] = vertices[3 * 2]; // Inline with bottom right vertex of hold
    vertices[5 * 2 + 1] = vertices[3 * 2 + 1]; // Inline with bottom right vertex of hold

     // Bottom left
     vertices[6 * 2] = vertices[2 * 2]; // Inline with left side
     vertices[6 * 2 + 1] = flipY ? (getCapPixelHeight() * (-bottomClip + endOffset)) : (graphicHeight + getCapPixelHeight() * (bottomClip - endOffset));

    // Bottom right
    vertices[7 * 2] = vertices[3 * 2]; // Inline with right side
    vertices[7 * 2 + 1] = vertices[6 * 2 + 1]; // Inline with bottom of end cap

    // === END CAP UVs ===
    // Top left
    uvtData[4 * 2] = uvtData[2 * 2] + 1 / 8; // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left of hold)
    uvtData[4 * 2 + 1] = if (partHeight > 0)
    {
      0;
    }
    else
    {
      (bottomHeight - clipHeight) / zoom / getAnimationFrame(animation?.curAnim?.name).frame.height;
    };

     // Top right
    uvtData[5 * 2] = uvtData[4 * 2] + 1 / 8; // 25%/50%/75%/100% of the way through the image (1/8th past the top left of cap)
    uvtData[5 * 2 + 1] = uvtData[4 * 2 + 1]; // top bound

    // Bottom left
    uvtData[6 * 2] = uvtData[4 * 2]; // 12.5%/37.5%/62.5%/87.5% of the way through the image (1/8th past the top left of hold)
    uvtData[6 * 2 + 1] = bottomClip; // bottom bound

    // Bottom right
    uvtData[7 * 2] = uvtData[5 * 2]; // 25%/50%/75%/100% of the way through the image (1/8th past the top left of cap)
    uvtData[7 * 2 + 1] = uvtData[6 * 2 + 1]; // bottom bound

    // Vanilla clipping above uses the legacy packed 8-column UV layout. Atlas
    // skins store body and tail as separate frames, so tile those real frames
    // into the same straight mesh instead of sampling unrelated atlas regions.
    if (buildVanillaAtlasHold(vertices, clipHeight, partHeight, bottomHeight))
    {
      waitTillModUpdate = false;
      return;
    }
    waitTillModUpdate = false;
  }

  /**
   * If set to true, will refuse to draw() this sustain. Is always set to false after every modUpdate pass.
   * This is to help prevent holds from flickering for a frame when they get created.
   */
  public var waitTillModUpdate:Bool = false;

  @:access(flixel.FlxCamera)
  override public function draw():Void
  {
    if (getAnimationFrame(animation?.curAnim?.name) == null || !this.alive || this.alpha <= 0 || !this.visible || (waitTillModUpdate && usingHazModHolds)) return;

    if (tooLate && !inEditor)
		{
			if (alpha > 0.3)
				alpha = 0.3;
		}

    // Update tris if modchart system
    if (usingHazModHolds && parentStrumline != null && parentStrumline.doUpdateClipsInDraw)
    {
      updateClipping_mods(ModConstants.getSongPosition());

      // Stiching the verts of this sustain to the previous piece verts.
      if (this.previousPiece != null)
      {
        var v_prev:Array<Float> = this.previousPiece.vertices_array;
        var v:Array<Float> = this.vertices_array;

        v[3] = v_prev[v_prev.length - 1];
        v[2] = v_prev[v_prev.length - 2];
        v[1] = v_prev[v_prev.length - 3];
        v[0] = v_prev[v_prev.length - 4];

        this.setVerts(v);
      }

      // updateClipping_mods temporarily uses the unsorted sample position, but
      // this mesh stores playfield-space vertices. Restore its neutral draw origin.
      if (parentStrumline.mods != null)
      {
        this.x = ModConstants.holdNoteJankX;
        this.y = ModConstants.holdNoteJankY;
      }
    }

    if (alpha == 0 || vertices == null || vertices.length < 2 || visible == false) return;

    var minX:Float = vertices[0];
    var maxX:Float = vertices[0];
    var minY:Float = vertices[1];
    var maxY:Float = vertices[1];
    for (i in 1...Std.int(vertices.length / 2))
    {
      var vertexX:Float = vertices[i * 2];
      var vertexY:Float = vertices[i * 2 + 1];
      if (vertexX < minX) minX = vertexX;
      if (vertexX > maxX) maxX = vertexX;
      if (vertexY < minY) minY = vertexY;
      if (vertexY > maxY) maxY = vertexY;
    }

    var alphaMemory:Float = this.alpha;
    for (camera in cameras)
    {
      if (!camera.visible || !camera.exists) continue;

      getScreenPosition(_point, camera).subtractPoint(offset);

      if (!camera.containsRect(FlxRect.get(_point.x + minX, _point.y + minY, maxX - minX, maxY - minY)))
        continue;

      alpha = alphaMemory * camera.alpha; // Fix for drawTriangles not fading with camera
      alpha *= this.parentStrumline?.alpha ?? 1.0; // Fix for notes not respecting their parents alpha.
      camera.drawTriangles(graphic, vertices, indices, uvtData, colors, _point, blend, true, antialiasing, colorTransform, shader, cullMode);
    }
    this.alpha = alphaMemory;

    #if debug
    if (FlxG.debugger.drawDebug) drawDebug();
    #end
  }

  // this is used for note recycling
	// or was before I removed the option, now it's just kept for reasons
	var firstOffX = false;
	var shouldCenterOffsets:Bool = true;
	public function setupNoteData(chartNoteData:PreloadNotes):Void
	{
    resetSwapTween();
    spawned = false;
    hsvShader.hue = 1;
    hsvShader.saturation = 1;
    hsvShader.value = 1;
    hsvShader.hue2 = 0;
    hsvShader.saturation2 = 1;
    hsvShader.value2 = 1;
    stealthGlow = 0;
    stealthGlowRed = 1;
    stealthGlowGreen = 1;
    stealthGlowBlue = 1;
    hsvShader.stealthGlow = 0;
    hsvShader.stealthGlowRed = 1;
    hsvShader.stealthGlowGreen = 1;
    hsvShader.stealthGlowBlue = 1;

		var ns = chartNoteData.noteskin ?? "";
		var tx = chartNoteData.texture ?? "";

		wasGoodHit = hitByOpponent = tooLate = false; // Don't make an update call of this for the note group
    hasBeenHit = hasMissed = false;
		canBeHit = mayHit = true;

		if (ns.length > 0 && ns != texture) {
			texture = 'noteSkins/' + ns;
			useRGBShader = false;
		}

		if (tx.length > 0 && tx != texture) {
			texture = tx;
			shouldCenterOffsets = false;
		}

		if (ns.length < 1 && tx.length < 1 && texture != Paths.defaultSkin) {
			texture = Paths.defaultSkin;
			useRGBShader = (ClientPrefs.data.enableColorShader && PlayfieldManager.SONG != null && !PlayfieldManager.SONG.disableNoteRGB);
			shouldCenterOffsets = useRGBShader;
		}

		noteModData.clearNoteMods();
		angleAngularVelocityOffset = 0;
		angularVelocity = 0;
		spinVelocity = 0;
		spinAngle = 0;
		if(graphic != null) graphic.destroyOnNoUse = false;
		hitWindowMultiplier = 1.0;

		strumTime = chartNoteData.strumTime;
		noteData = chartNoteData.noteData;
		noteType = chartNoteData.noteType;
		animSuffix = chartNoteData.animSuffix;
		noAnimation = noMissAnimation = chartNoteData.noAnimation;
		mustPress = chartNoteData.mustPress;
		doOppStuff = chartNoteData.oppNote;
		gfNote = chartNoteData.gfNote;
		isSustainNote = true;
		isSustainEnd = chartNoteData.isSustainEnd;
		renderEnd = isSustainEnd;
		lowPriority = chartNoteData.lowPriority;
		multAlpha = chartNoteData.multAlpha;
		if (isSustainNote) {
			parentST = chartNoteData.parentST;
			parentSL = chartNoteData.parentSL;
			sustainLength = chartNoteData.sustainLength;
			fullSustainLength = chartNoteData.sustainLength;
		}

		hitHealth = chartNoteData.hitHealth;
		missHealth = chartNoteData.missHealth;
		hitCausesMiss = chartNoteData.hitCausesMiss ?? false;
		ignoreNote = chartNoteData.ignoreNote;
		blockHit = chartNoteData.blockHit;
		multSpeed = chartNoteData.multSpeed ?? 1;
    if (!Math.isFinite(multSpeed) || multSpeed <= 0) multSpeed = 1;
		noteDensity = chartNoteData.noteDensity;
		row = chartNoteData.row;

		if (ClientPrefs.data.enableColorShader && useRGBShader)
		{
			if (rgbShader == null) rgbShader = new RGBShaderReference(this, initializeGlobalRGBShader(noteData, this), syncNoteShader);
			updateRGBColors(
				chartNoteData.rgbShader?.r,
				chartNoteData.rgbShader?.g,
				chartNoteData.rgbShader?.b
			);
		}

		if(!inEditor) strumTime += ClientPrefs.data.noteOffset;

		if (noteType == 'Hurt Note' && !ClientPrefs.data.enableColorShader)
		{
			texture = 'HURTNOTE_assets';
			noteSplashData.texture = 'noteSplashes/HURTnoteSplashes';
		}

		if (PlayState.isPixelStage)
		{
			@:privateAccess reloadNote(texture);
			// Head centering is shared by the vanilla and modchart meshes.
		}

		if (!changeSize && !PlayState.isPixelStage)
		{
			changeSize = true;
			setGraphicSize(Std.int(width * ExtraKeys.scales[ExtraKeys.mania]));
			updateHitbox();
		}

		if (isSustainNote) {
			var animToPlay:String = '';
			animToPlay = ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[noteData] + (chartNoteData.isSustainEnd ? ' tail' : ' hold');
			if (!animation.exists(animToPlay))
				reloadNote(texture);
			copyAngle = false;
			if (!animation.exists(animToPlay))
			{
				animToPlay = ExtraKeys.colArray[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]] + (chartNoteData.isSustainEnd ? ' holdend' : ' hold');
			}
			animation.play(animToPlay);
			updateHitbox();

			if (!PlayState.isPixelStage)
				sustainScale = BaseNote.SUSTAIN_SIZE / frameHeight;

			setupHoldNoteGraphic();
			triggerRedraw();
		}
		else {
			var animToPlay:String = '';
			animToPlay = ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[noteData];
			if (animation.exists(animToPlay))
				animation.play(animToPlay);
			else
			{
				animToPlay = ExtraKeys.colArray[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]];
				animation.play(animToPlay + 'Scroll');
			}
			if (!copyAngle) copyAngle = true;
			offsetX = 0; //Just in case we recycle a sustain note to a regular note
			if (useRGBShader && shouldCenterOffsets)
			{
				centerOffsets();
				centerOrigin();
			}
		}
		angle = 0;

		clipRect = null;
		if (!mustPress)
		{
			visible = ClientPrefs.data.opponentStrums;
			alpha = ClientPrefs.data.middleScroll ? ClientPrefs.data.oppNoteAlpha : 1;
		}
		else
		{
			if (!visible) visible = true;
			if (alpha != 1) alpha = 1; //if (multAlpha != 1) multAlpha = 1;
		}
		flipY = parentStrumline?.isDownscroll ?? ClientPrefs.data.downScroll;

    syncNoteShader();
	}

  override public function kill():Void
  {
    final shouldRecycle:Bool = alive;
    final owner:Null<SustainGroup> = poolOwner;
    resetSwapTween();
    super.kill();

    // A later segment may already own this lane's recycled cover.
    if (cover != null && cover.sustainNote == this && cover.animation.curAnim?.name != 'end') cover.playEnd();
    strumTime = 0;
    noteData = 0;
    sustainLength = 0;
    fullSustainLength = 0;
    noteData = -1;

    hitNote = false;
    missedNote = false;
    hasBeenHit = false;
    hasMissed = false;
    mayHit = false;

    if (cover != null)
    {
      if (cover.sustainNote == this) cover.sustainNote = null;
      this.cover = null;
    }

    if (shouldRecycle && owner != null) owner.push(this);
  }

  override public function revive():Void
  {
    resetSwapTween();
    super.revive();

    strumTime = 0;
    noteData = 0;
    sustainLength = 0;
    fullSustainLength = 0;
    noteData = -1;

    hitNote = false;
    missedNote = false;
    handledMiss = false;
    hasBeenHit = false;
    hasMissed = false;
    mayHit = false;
  }

  public override function destroy():Void
  {
    resetSwapTween();
    poolOwner = null;
    if (fakeNote != null)
    {
      fakeNote.destroy();
      fakeNote = null;
    }

    previousPiece = null;
    whichStrumNote = null;
    parentStrumline = null;
    noteData = -1;
    noteModData = null;
    hsvShader = null;

    // Clear triangle data
    vertices = null;
    indices = null;
    uvtData = null;
    colors = null;
    vertices_array = null;
    super.destroy();
  }

  var superCoolColor = null;
	var arr:Array<Int> = [255, 255, 255];
	var rainbowTime = 0.0;
	public function updateRGBColors(?r:FlxColor, ?g:FlxColor, ?b:FlxColor)
	{
		if (!useRGBShader) return;

		if (rgbShader == null) rgbShader = new RGBShaderReference(this, initializeGlobalRGBShader(noteData, this), syncNoteShader);
		else switch(ClientPrefs.data.noteColorStyle)
		{
			case 'Rainbow':
			rainbowTime = (ClientPrefs.data.rainbowTime != 0 ? ClientPrefs.data.rainbowTime * 1000 : MegaManager.conductor.currentStepTime);
			superCoolColor = new FlxColor(0xFFFF0000);
			superCoolColor.hue = (strumTime / rainbowTime * 360) % 360;
			rgbShader.r = superCoolColor;
			rgbShader.g = FlxColor.WHITE;
			rgbShader.b = superCoolColor.getDarkened(0.7);

			case 'Quant-Based':
			CoolUtil.checkNoteQuant(cast this, (!isSustainNote ? strumTime : parentST), rgbShader);

			case 'Char-Based':
			if (PlayState.instance != null)
			{
				arr = CoolUtil.getHealthColors(doOppStuff ? PlayState.instance.dad : PlayState.instance.boyfriend);
				if (gfNote) arr = CoolUtil.getHealthColors(PlayState.instance.gf);
				if (noteData > -1)
				{
					rgbShader.r = FlxColor.fromRGB(arr[0], arr[1], arr[2]);
					rgbShader.g = FlxColor.WHITE;
					rgbShader.b = rgbShader.r;
					rgbShader.b = rgbShader.b.getDarkened(0.7);
				}
			}
			else defaultRGB();

			default:
				defaultRGB();

		}
		if (noteType == 'Hurt Note' && rgbShader != null)
		{
			// note colors
			rgbShader.r = 0xFF101010;
			rgbShader.g = 0xFFFF0000;
			rgbShader.b = 0xFF990022;

			// splash data and colors
			noteSplashData.r = 0xFFFF0000;
			noteSplashData.g = 0xFF101010;
			noteSplashData.texture = 'noteSplashes/noteSplashes-electric';
		}
		else if (rgbShader != null)
		{
			noteSplashData.r = -1;
			noteSplashData.g = -1;
			noteSplashData.b = -1;
		}
		rgbShader.r = r ?? rgbShader.r;
		rgbShader.g = g ?? rgbShader.g;
		rgbShader.b = b ?? rgbShader.b;
    syncNoteShader();
	}

  function syncNoteShader():Void
  {
    if (hsvShader == null) return;

    if (rgbShader != null)
    {
      final paletteEnabled:Bool = ClientPrefs.data.enableColorShader
        && (PlayfieldManager.SONG == null || !PlayfieldManager.SONG.disableNoteRGB)
        && useRGBShader && rgbShader.enabled;
      hsvShader.setRGBPalette(
        rgbShader.r,
        rgbShader.g,
        rgbShader.b,
        paletteEnabled ? rgbShader.mult : 0
      );
    }
    else
      hsvShader.setRGBPalette(FlxColor.RED, FlxColor.GREEN, FlxColor.BLUE, 0);

    shader = hsvShader;
  }

  public function desaturate():Void
  {
    this.hsvShader.saturation = 0.2;
  }

  public function setHue(hue:Float):Void
  {
    this.hsvShader.hue = hue;
  }

  var useHSVShader:Bool = true;
}
