package objects;

import flixel.sound.FlxSound;
import funkin.vis.dsp.SpectralAnalyzer;

//Yoinked from NovaFlare Engine
//This'll be fun to find excuses to use this
class AudioDisplay extends FlxSpriteGroup
{
    var analyzer:SpectralAnalyzer;

    public var snd:FlxSound;
    var _height:Int;
    var line:Int;

    public var colorLeft:FlxColor = FlxColor.BLACK;
    public var colorRight:FlxColor = FlxColor.WHITE;

    public function new(snd:FlxSound = null, X:Float = 0, Y:Float = 0, Width:Int, Height:Int, line:Int, gap:Int, Color:FlxColor)
    {
      super(X, Y);

      this.snd = snd;
      this.line = line;

      for (i in 0...line)
      {
        var newLine = new FlxSprite().makeGraphic(Std.int(Width / line - gap), 1, Color);
        newLine.x = (Width / line) * i;
        add(newLine);
      }
      _height = Height;

      @:privateAccess
      if (snd != null)
      {
        try
        {
          analyzer = createAnalyzer(snd);
        }
        catch (e:Dynamic)
        {
          analyzer = null;
          trace('Failed to create SpectralAnalyzer: $e');
        }
      }
    }

    function createAnalyzer(snd:Null<FlxSound>):Null<SpectralAnalyzer>
    {
      if (snd == null) return null;

      // they moved it and now i need this BS just to get it working D:
      @:privateAccess
      var audioSource:Null<lime.media.AudioSource> = snd._source;

      if (audioSource == null || audioSource.buffer == null)
      {
        trace('Cannot create SpectralAnalyzer: sound has no loaded audio source.');
        return null;
      }

      var result = new SpectralAnalyzer(
        audioSource,
        Std.int(line * 1 + Math.abs(0.05 * (4 - ClientPrefs.data.audioDisplayQuality))),
        1,
        5
      );

      result.fftN = 256 * ClientPrefs.data.audioDisplayQuality;

      return result;
    }

    public var stopUpdate:Bool = false;
    var saveTime:Float = 0;
    var getValues:Array<funkin.vis.dsp.Bar>;

    override function update(elapsed:Float)
    {
      if (stopUpdate) return;

      if (saveTime < ClientPrefs.data.audioDisplayUpdate) {
        saveTime += (elapsed * 1000);

        updateLine(elapsed);
        return;
      } else {
        saveTime = 0;
      }

      if (analyzer != null)
        getValues = analyzer.getLevels();
      updateLine(elapsed);

      super.update(elapsed);
    }

    function addAnalyzer(snd:FlxSound)
    {
      if (snd == null || analyzer != null) return;

      try
      {
        analyzer = createAnalyzer(snd);
      }
      catch (e:Dynamic)
      {
        analyzer = null;
        trace('Failed to create SpectralAnalyzer: $e');
      }
    }

    function updateLine(elapsed:Float) {
        if (getValues == null) return;

        var colorArr = FlxColor.gradient(colorLeft, colorRight, members.length);
        for (i in 0...members.length)
        {
          if (flipY) {
            var animFrame:Int = Math.round(-getValues[i].value * _height);

            animFrame = Math.round(animFrame * FlxG.sound.volume);

            members[i].scale.y = FlxMath.lerp(animFrame, members[i].scale.y, Math.exp(-elapsed * 16));
            if (members[i].scale.y > _height / 40) members[i].scale.y = _height / 40;
            members[i].y = this.y -members[i].scale.y / 2;
          } else {
            var animFrame:Int = Math.round(getValues[i].value * _height);

            animFrame = Math.round(animFrame * FlxG.sound.volume);

            members[i].scale.y = FlxMath.lerp(animFrame, members[i].scale.y, Math.exp(-elapsed * 16));
            if (members[i].scale.y < _height / 40) members[i].scale.y = _height / 40;
            members[i].y = this.y -members[i].scale.y / 2;
          }
          members[i].color = colorArr[i];
        }
    }

    public function changeAnalyzer(snd:FlxSound)
    {
      analyzer?.dispose();
      analyzer = null;
      getValues = null;

      if (snd != null)
      {
        @:privateAccess
        final audioSource = snd._source;

        if (audioSource != null && audioSource.buffer != null)
        {
          analyzer = new SpectralAnalyzer(
            audioSource,
            Std.int(line * 1 + Math.abs(0.05 * (4 - ClientPrefs.data.audioDisplayQuality))),
            1,
            5
          );

          analyzer.fftN = 256 * ClientPrefs.data.audioDisplayQuality;
        }
      }

      stopUpdate = false;
    }

    public function clearUpdate() {
      for (i in 0...members.length)
      {
        members[i].scale.y = _height / 40;
        members[i].y = this.y -members[i].scale.y / 2;
      }
    }

    // Because APPARENTLY IT DOESN'T PROPERLY DO THIS ALREADY?????
    override function destroy():Void
    {
      analyzer?.dispose();
      analyzer = null;

      super.destroy();
    }
}
