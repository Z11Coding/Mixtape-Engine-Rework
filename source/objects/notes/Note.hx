package objects.notes;

import backend.animation.PsychAnimationController;
import backend.modchartSystem.NoteData;
import flixel.tweens.FlxTween;
import objects.funkin.graphics.ZSpriteProjected;
import objects.notes.NoteTypesConfig;
import objects.notes.SustainSplash;
import shaders.RGBPalette.RGBShaderReference;
import shaders.RGBPalette;

typedef NoteSplashData = {
	disabled:Bool,
	texture:String,
	useGlobalShader:Bool, //breaks r/g/b/a but makes it copy default colors for your custom note
	useRGBShader:Bool,
	antialiasing:Bool,
	r:FlxColor,
	g:FlxColor,
	b:FlxColor,
	a:Float
}

/**
 * The note object used as a data structure to spawn and manage notes during gameplay.
 *
 * If you want to make a custom note type, you should search for: "function set_noteType"
**/

class Note extends BaseNote
{
	public static var hardAlpha:Float = 1; // For hard mode
	public var spawned:Bool = false;
	public var poolOwner:Null<NoteGroup> = null;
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

	public var rgbShader:RGBShaderReference;

	public var texture(default, set):String = null;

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
		if (!pixelNote && (texture != value || Paths.noteSkinAnimationMania.get(value) != ExtraKeys.mania))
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

	public function toJson(){
		return Json.stringify({
			type:"Note",
			strumTime:strumTime,
			noteData:noteData,
			noteType:noteType,
			mustPress:mustPress
		});
	}
	public override function toString(){
		return Std.string({
			type:"Note",
			strumTime:strumTime,
			noteData:noteData,
			noteType:noteType,
			mustPress:mustPress
		});
	}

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

	//Base Game Stuff
	/**
   * The hold note sprite for this note.
   */
  public var sustainNote:SustainNote;

	 /**
   * Set to `true` after handling additional logic for missing notes.
   */
	 public var handledMiss:Bool = false;

	public function new(?newStrumTime:Float, ?newNoteData:Int, ?parentStrum:Strumline)
	{
		super();
		this.parentStrumline = parentStrum;
		this.hsvShader = new HSVNotesShader();

    noteModData = new NoteData();

		//animation = new PsychAnimationController(this);

		vwooshing = false;
		this.applyAngularVelocityOffset = true;

		pixelNote = PlayState.isPixelStage;

		if (!Math.isNaN(newNoteData) && pixelNote) noteData = newNoteData;
		if (!Math.isNaN(newStrumTime)) strumTime = newStrumTime;

		if(prevNote != null)
			prevNote.nextNote = this;

		if (prevNote == null)
			prevNote = this;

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
	}

	public static function initializeGlobalRGBShader(noteData:Int = 0, ?note:Note = null)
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
	public var parentStrumline:Strumline;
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

		BaseNote.defaultWidth = 157;
		BaseNote.defaultHeight = 154;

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

          if(isSustainNote) {
            offsetX += _lastNoteOffX;
            _lastNoteOffX = (width - 7) * ((PlayState.daPixelZoom * ExtraKeys.pixelScales[ExtraKeys.mania]) / 2);
            offsetX -= _lastNoteOffX;
          }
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

  function loadNoteAnims() {
    final mapping = ExtraKeys.keysShit.get(ExtraKeys.mania);
    final letters:Array<String> = mapping.get('letters');
    final colors:Array<Int> = mapping.get('colArray');
    if (_animFrames != frames || _animMania != ExtraKeys.mania || !animation.exists(letters[letters.length - 1]))
    {
      for (i in 0...letters.length)
      {
        // Every recycled alias belongs to its own lane, not the sprite's old lane.
        if (!attemptToAddAnimationByPrefix(letters[i], letters[i] + '0'))
          attemptToAddAnimationByPrefix(letters[i], ExtraKeys.colArray[colors[i]] + '0');
      }
      _animFrames = frames;
      _animMania = ExtraKeys.mania;
    }
    setGraphicSize(Std.int(width * ExtraKeys.scales[ExtraKeys.mania]));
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
				animation.add(animName + ' tail', [colorIndex + ExtraKeys.pixelNotesDivisionValue[graphic.width == 126 ? 1 : 0]]);
			}
		}
	}

  function attemptToAddAnimationByPrefix(name:String, prefix:String, framerate:Float = 24, doLoop:Bool = true):Bool
  {
    var animFrames = [];
    @:privateAccess animation.findByPrefix(animFrames, prefix);
    if (animFrames.length == 0) return false;
    animation.addByPrefix(name, prefix, framerate, doLoop);
    return true;
  }

	override function update(elapsed:Float)
	{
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
		if (isSustainNote)
		{
			flipY = strum.downScroll;
			scale.set(ExtraKeys.scales[ExtraKeys.mania], animation != null && animation.curAnim != null && animation.curAnim.name.endsWith('tail') ? 1 : MegaManager.conductor.stepLengthMs * 0.0105 * (songSpeed * multSpeed) * sustainScale);

			if (PlayState.isPixelStage)
			{
				scale.y *= PlayState.daPixelZoom * 1.20;
				scale.x *= PlayState.daPixelZoom;
			}
			updateHitbox();
		}

		distance = backend.funkin.util.GRhythmUtil.getNoteY(strumTime, songSpeed * multSpeed, strum.downScroll, parentStrumline?.conductorInUse);

		if (copyAngle)
			angle = strum.direction - 90 + strum.angle + offsetAngle;

		if(copyAlpha)
			alpha = strum.alpha * multAlpha;

		if(copyX)
			x = strum.x + offsetX + Math.cos(strum.direction * Math.PI / 180) * distance;

		if(copyY)
		{
			y = strum.y + offsetY + (!isSustainNote || strum.downScroll ? 0 : 55) + Math.sin(strum.direction * Math.PI / 180) * distance;
			if(strum.downScroll && isSustainNote)
			{
				if(PlayState.isPixelStage)
				{
					y -= PlayState.daPixelZoom * 9.5;
				}
				y -= (frameHeight * scale.y) - (BaseNote.swagWidth / 2);
			}
		}

		if(copyScaleX)
		{
			scale.x = strum.scale.x;
			if (isSustainNote) updateHitbox();
		}
		if(copyScaleY && !isSustainNote)
		{
			scale.y = strum.scale.y;
		}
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

	public override function destroy()
	{
		// This function should ONLY get called as you leave PlayState entirely.
		resetSwapTween();
		poolOwner = null;
		super.destroy();
		_lastValidChecked = '';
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
			CoolUtil.checkNoteQuant(this, (!isSustainNote ? strumTime : parentST), rgbShader);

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

		#if ARCHIPELAGO_ALLOWED
		if (this is archipelago.APNote)
		{
			shader = null;
			return;
		}
		#end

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

  override function draw()
	{
		if (this.alpha <= 0 || !this.visible || !this.alive)
    {
      return;
    }

		if (tooLate && !inEditor)
		{
			if (alpha > 0.3)
				alpha = 0.3;
		}

		var strumExtraModData = noteModData?.whichStrumNote?.strumExtraModData ?? null;
    fieldProjection3D = parentStrumline?.getFieldProjection3D();
    projectionEnabled = (strumExtraModData?.threeD ?? false) || (fieldProjection3D?.enabled ?? false);
    sharedProjectionPlanes = noteModData?.whichStrumNote?.laneProjectionPlanes;
    var skewCenterX:Float = (strumExtraModData?.playfieldX ?? FlxG.width / 2);
    var skewCenterY:Float = (strumExtraModData?.playfieldY ?? FlxG.height / 2);
    var skewCenterZ:Float = (strumExtraModData?.playfieldZ ?? 0);
    if (playfieldSkewCenterX != skewCenterX || playfieldSkewCenterY != skewCenterY || playfieldSkewCenterZ != skewCenterZ) invalidateMesh();
    playfieldSkewCenterX = skewCenterX;
    playfieldSkewCenterY = skewCenterY;
    playfieldSkewCenterZ = skewCenterZ;

		super.draw();
	}

	// this is used for note recycling
	// or was before I removed the option, now it's just kept for reasons
	public var targetScale:Float = 0.7;
	var firstOffX = false;
	var shouldCenterOffsets:Bool = true;
	public function setupNoteData(chartNoteData:PreloadNotes, ?oldNote:Note):Void
	{
		resetSwapTween();
		spawned = false;
		hsvShader.hue = 1;
		hsvShader.saturation = 1;
		hsvShader.value = 1;
		hsvShader.hue2 = 0;
		hsvShader.saturation2 = 1;
		hsvShader.value2 = 1;

		var ns = chartNoteData.noteskin ?? "";
		var tx = chartNoteData.texture ?? "";

		wasGoodHit = hitByOpponent = tooLate = false; // Don't make an update call of this for the note group
    hasBeenHit = hasMissed = false;
    missed = false;
    handledMiss = false;
    prevNote = oldNote ?? this;
    nextNote = null;
    rating = 'unknown';
    ratingMod = 0;
    ratingDisabled = false;
    copyX = copyY = copyAlpha = true;
    offsetY = offsetAngle = 0;
    extraData.clear();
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
		if (!pixelNote && Paths.noteSkinAnimationMania.get(texture) != ExtraKeys.mania) this.texture = texture;

		stealthGlow = 0.0;
    stealthGlowBlue = 1.0;
    stealthGlowGreen = 1.0;
    stealthGlowRed = 1.0;
		updateStealthGlow();

		noteModData.clearNoteMods();
		angleAngularVelocityOffset = 0;
		angularVelocity = 0;
		spinVelocity = 0;
		spinAngle = 0;
		if (graphic != null)
			graphic.destroyOnNoUse = false;
		hitWindowMultiplier = 1.0;

		strumTime = chartNoteData.strumTime;
		noteData = chartNoteData.noteData;
		noteType = chartNoteData.noteType;
		animSuffix = chartNoteData.animSuffix;
		noAnimation = noMissAnimation = chartNoteData.noAnimation;
		mustPress = chartNoteData.mustPress;
		doOppStuff = chartNoteData.oppNote;
		gfNote = chartNoteData.gfNote;
		isSustainNote = false;
		isSustainEnd = chartNoteData.isSustainEnd;
		lowPriority = chartNoteData.lowPriority;
		multAlpha = chartNoteData.multAlpha;
		if (isSustainNote) {
			parentST = chartNoteData.parentST;
			parentSL = chartNoteData.parentSL;
		}

		hitHealth = chartNoteData.hitHealth;
		missHealth = chartNoteData.missHealth;
		hitCausesMiss = chartNoteData.hitCausesMiss ?? false;
		ignoreNote = chartNoteData.ignoreNote;
		blockHit = chartNoteData.blockHit;
		multSpeed = chartNoteData.multSpeed;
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
			if (isSustainNote && !firstOffX)
			{
				firstOffX = true;
				offsetX += 30;
			}
		}

		if (!changeSize && !PlayState.isPixelStage)
		{
			changeSize = true;
			setGraphicSize(Std.int(width * ExtraKeys.scales[ExtraKeys.mania]));
			updateHitbox();
		}

		if (isSustainNote) {
			offsetX += width / 2;
			copyAngle = false;
			var animToPlay:String = '';
			animToPlay = ExtraKeys.keysShit.get(ExtraKeys.mania).get('letters')[noteData] + (chartNoteData.isSustainEnd ? ' tail' : ' hold');
			if (!animation.exists(animToPlay))
			{
				animToPlay = ExtraKeys.colArray[ExtraKeys.keysShit.get(ExtraKeys.mania).get('colArray')[noteData]] + (chartNoteData.isSustainEnd ? ' holdend' : ' hold');
			}
			animation.play(animToPlay);
			updateHitbox();
			offsetX -= width / 2;

			if (!PlayState.isPixelStage)
				sustainScale = BaseNote.SUSTAIN_SIZE / frameHeight;

			updateHitbox();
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
			// Extended layouts can select a different-sized head from the atlas.
			// Refresh its bounds before centering and before the ribbon uses them.
			updateHitbox();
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
		if (flipY) flipY = false;

		syncNoteShader();

		targetScale = this.scale.x;

		this.active = false;
	}

	 // call this to reset stealthGlow back to default values
  public function resetStealthGlow(skipUpdate:Bool = false):Void
  {
    this.stealthGlow = 0.0;
    this.stealthGlowBlue = 1.0;
    this.stealthGlowGreen = 1.0;
    this.stealthGlowRed = 1.0;
    if (!skipUpdate) updateStealthGlow();
  }

  // call this to update the stealthglow on the hsv shader
  public function updateStealthGlow():Void
  {
    this.hsvShader.stealthGlow = stealthGlow;
    this.hsvShader.stealthGlowBlue = stealthGlowBlue;
    this.hsvShader.stealthGlowGreen = stealthGlowGreen;
    this.hsvShader.stealthGlowRed = stealthGlowRed;
		syncNoteShader();
  }

	override public function kill():Void
  {
    final shouldRecycle:Bool = alive;
    final owner:Null<NoteGroup> = poolOwner;
    resetSwapTween();
    super.kill();
    vwooshing = false;
    if (shouldRecycle && owner != null) owner.push(this);
  }
}
