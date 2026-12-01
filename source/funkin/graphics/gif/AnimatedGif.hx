package funkin.graphics.gif;

import flash.display.Sprite;
import flash.display.BitmapData;
import flash.display.Bitmap;
import funkin.graphics.gif.images.GifDecoder;
import funkin.graphics.gif.images.GifFrameInfo;
import funkin.graphics.gif.images.GifInfo;
import flash.utils.Timer;
import haxe.io.Bytes;

class AnimatedGif extends Sprite
{
  private var bmaps:Array<Bitmap>;
  private var frames:Array<GifFrameInfo>;
  var pos:Int = 0;
  public final canvasWidth:Int;
  public final canvasHeight:Int;
  public var frameIndex(get, never):Int;

  public var playing(default, null):Bool;

  private var timer:Timer;

  ////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////

  public function new(data:Bytes)
  {
    super();

    final gifInfo:GifInfo = GifDecoder.decode(data);
    bmaps = new Array<Bitmap>();
    frames = gifInfo.frameList;
    canvasWidth = gifInfo.logicalScreenWidth;
    canvasHeight = gifInfo.logicalScreenHeight;
    if (frames.length == 0 || canvasWidth <= 0 || canvasHeight <= 0) throw 'GIF has no drawable frames.';

    for (gifFrameInfo in frames)
    {
      var bitmapData = new BitmapData(gifFrameInfo.imageWidth, gifFrameInfo.imageHeight);
      var rgbaImageData = gifFrameInfo.getRgbaImageData();
      var index = 0;
      if (gifFrameInfo.interlaceFlag)
      {
        var startingLine = 0;
        var lineIncrement = 8;
        var line = 0;
        for (pass in 0...4)
        {
          switch (pass)
          {
            case 0:
              {
                startingLine = 0;
                lineIncrement = 8;
              }
            case 1:
              {
                startingLine = 4;
                lineIncrement = 8;
              }
            case 2:
              {
                startingLine = 2;
                lineIncrement = 4;
              }
            case 3:
              {
                startingLine = 1;
                lineIncrement = 2;
              }
          }
          line = startingLine;
          while (line < gifFrameInfo.imageHeight)
          {
            for (xIndex in 0...gifFrameInfo.imageWidth)
            {
              var rgba = rgbaImageData[index];
              bitmapData.setPixel32(xIndex, line, rgba);
              index++;
            }
            line += lineIncrement;
          }
        }
      }
      else
      {
        for (i in 0...rgbaImageData.length)
        {
          var rgba = rgbaImageData[i];
          bitmapData.setPixel32(Std.int(i % gifFrameInfo.imageWidth), Std.int(i / gifFrameInfo.imageWidth), rgba);
        }
      }

      var bitmap = new Bitmap(bitmapData);
      bitmap.x = gifFrameInfo.imageLeftPosition;
      bitmap.y = gifFrameInfo.imageTopPosition;
      this.addChild(bitmap);
      bitmap.visible = false;
      bmaps.push(bitmap);
      gifFrameInfo.clearBinaryData();
    }
    bmaps[0].visible = true;
    pos = -1;
    playing = false;
    timer = null;
  }

  function get_frameIndex():Int
  {
    return pos;
  }

  public function renderTo(target:BitmapData):Void
  {
    if (target == null) throw 'GIF render target cannot be null.';

    target.fillRect(target.rect, 0x00000000);
    var matrix = new flash.geom.Matrix();
    matrix.scale(target.width / canvasWidth, target.height / canvasHeight);
    target.draw(this, matrix, null, null, null, true);
  }

  public function destroy():Void
  {
    stop();
    for (bitmap in bmaps)
    {
      removeChild(bitmap);
      if (bitmap.bitmapData != null) bitmap.bitmapData.dispose();
    }

    bmaps = [];
    frames = [];
  }

  public function play():AnimatedGif
  {
    if (playing) return this;
    playing = true;
    timer = new Timer(0, 1);
    timer.addEventListener(flash.events.TimerEvent.TIMER, timerTick);
    timer.delay = nextFrame();
    timer.start();
    return this;
  }

  public function stop():AnimatedGif
  {
    if (!playing) return this;
    playing = false;
    timer.stop();
    timer.removeEventListener(flash.events.TimerEvent.TIMER, timerTick);
    timer = null;
    return this;
  }

  private function nextFrame():Int
  {
    if (pos >= 0) bmaps[pos].visible = (frames[pos].disposalMethod == 1);
    pos = (pos + 1) % bmaps.length;
    if (pos == 0) for (i in 1...bmaps.length) bmaps[i].visible = false;
    bmaps[pos].visible = true;
    return frames[pos].delayTime > 10 ? frames[pos].delayTime * 10 : 100;
  }

  private function timerTick(_)
  {
    timer.stop();
    timer.delay = nextFrame();
    timer.start();
  }
}
