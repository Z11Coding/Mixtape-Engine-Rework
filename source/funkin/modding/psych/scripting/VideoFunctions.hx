package funkin.modding.psych.scripting;

import flixel.util.FlxColor;
import funkin.assets.Assets;
import funkin.assets.Paths;
import funkin.play.GameOverSubState;
import funkin.play.PlayState;
import funkin.video.SyncedVideoSprite;
import funkin.video.VideoSprite;
import llua.Lua.Lua_helper;
import funkin.ui.MusicBeatState;

class VideoFunctions
{
  public static function implement(funk:FunkinLua)
  {
    var lua = funk.lua;
    Lua_helper.add_callback(lua, "setGameOverVideo", function(name:String = null)
    {
      if (name == null)
      {
        trace('No argument for game over video!');
        return;
      }

      FlxG.log.warn('setGameOverVideo is not supported by the current game-over state.');
    });

    Lua_helper.add_callback(
      lua,
      'makeVideoSprite',
      function(tag:String, videoFile:String, ?x:Float = 0, ?y:Float = 0, ?camera:String = 'game', ?shouldLoop:Bool = false, ?playOnLoad:Bool = true, ?isCutscene:Bool = false, ?addBehind:String = 'none')
      {
        if (MusicBeatState.getVariables().exists(tag + '_video') || MusicBeatState.getVariables().exists(tag))
        {
          // PlayState.instance.addTextToDebug('makeVideoSprite: This tag is not available! Use a different tag.', FlxColor.RED);
          return;
        }

        var videoPath = Paths.videos(videoFile);
        if (!videoPath.exists())
        {
          FunkinLua.luaTrace('makeVideoSprite: Video file "$videoFile" not found.', false, false, FlxColor.RED);
          return;
        }

        #if VIDEOS_ALLOWED
        var video:VideoSprite = new VideoSprite(Assets.getPath(videoPath), !isCutscene, false, shouldLoop);
        PlayState.instance.isInCutscene = isCutscene;
        if (!isCutscene) video.videoSprite.bitmap.rate = PlayState.instance.playbackRate;

        if (isCutscene)
        {
          video.finishCallback = function()
          {
            PlayState.instance.isInCutscene = false;
            if (PlayState.instance.isSongEnd) PlayState.instance.endSong(true);
            else if (PlayState.instance.isInCountdown) PlayState.instance.startCountdown();
          };
        }

        var targetCamera = LuaUtils.cameraFromString(camera);
        if (targetCamera != null) video.cameras = [targetCamera];
        video.x = x;
        video.y = y;

        if (GameOverSubState.instance != null) GameOverSubState.instance.add(video);
        else
        {
          if (addBehind != null && addBehind.toLowerCase() != 'none') FlxG.log.warn('makeVideoSprite: addBehind is not supported by the current stage API.');
          PlayState.instance.add(video);
        }

        if (playOnLoad) video.play();

        MusicBeatState.getVariables().set(tag + '_video', video);
        MusicBeatState.getVariables().set(tag, video);
        #else
        FlxG.log.warn('Video playback is not enabled on this platform.');
        #end
      }
    );

    Lua_helper.add_callback(
      lua,
      'makeSyncedVideoSprite',
      function(tag:String, videoFile:String, ?x:Float = 0, ?y:Float = 0, ?syncOffset:Float = 0, ?canSkip:Bool = false, ?shouldLoop:Bool = false, ?addBehind:String = 'none')
      {
        if (MusicBeatState.getVariables().exists(tag + '_synced_video') || MusicBeatState.getVariables().exists(tag))
        {
          // PlayState.instance.addTextToDebug('makeSyncedVideoSprite: This tag is not available! Use a different tag.', FlxColor.RED);
          return;
        }

        #if VIDEOS_ALLOWED
        var videoPath = Paths.video(videoFile);
        if (!videoPath.exists())
        {
          FunkinLua.luaTrace('makeSyncedVideoSprite: Video file "$videoFile" not found.', false, false, FlxColor.RED);
          return;
        }

        var video = new SyncedVideoSprite(Assets.getPath(videoPath), false, canSkip, shouldLoop, syncOffset, true);
        video.x = x;
        video.y = y;
        if (
          addBehind != null
          && addBehind.toLowerCase() != 'none'
        ) FlxG.log.warn('makeSyncedVideoSprite: addBehind is not supported by the current stage API.');
        PlayState.instance.add(video);

        MusicBeatState.getVariables().set(tag + '_synced_video', video);
        MusicBeatState.getVariables().set(tag, video);
        #else
        FlxG.log.warn('Video playback is not enabled on this platform.');
        #end
      }
    );

    Lua_helper.add_callback(
      lua,
      'queueSyncedVideoSprite',
      function(tag:String, videoFile:String, startTime:Float, ?x:Float = 0, ?y:Float = 0, ?syncOffset:Float = 0, ?canSkip:Bool = false, ?shouldLoop:Bool = false, ?addBehind:String = 'none')
      {
        if (MusicBeatState.getVariables().exists(tag + '_synced_video') || MusicBeatState.getVariables().exists(tag))
        {
          // PlayState.instance.addTextToDebug('queueSyncedVideoSprite: This tag is not available! Use a different tag.', FlxColor.RED);
          return;
        }

        #if VIDEOS_ALLOWED
        var videoPath = Paths.video(videoFile);
        if (!videoPath.exists())
        {
          FunkinLua.luaTrace('queueSyncedVideoSprite: Video file "$videoFile" not found.', false, false, FlxColor.RED);
          return;
        }

        var video = new SyncedVideoSprite(Assets.getPath(videoPath), false, canSkip, shouldLoop, syncOffset, false);
        video.queueStart(startTime);
        video.x = x;
        video.y = y;
        if (
          addBehind != null
          && addBehind.toLowerCase() != 'none'
        ) FlxG.log.warn('queueSyncedVideoSprite: addBehind is not supported by the current stage API.');
        PlayState.instance.add(video);

        MusicBeatState.getVariables().set(tag + '_synced_video', video);
        MusicBeatState.getVariables().set(tag, video);
        #else
        FlxG.log.warn('Video playback is not enabled on this platform.');
        #end
      }
    );

    /*Lua_helper.add_callback(lua, 'pauseSyncedVideo', function(tag:String)
      {
        var video = MusicBeatState.getVariables().get(tag + '_synced_video');
        if (Std.isOfType(video, SyncedVideoSprite)) cast(video, SyncedVideoSprite).pause();
      });

      Lua_helper.add_callback(lua, 'resumeSyncedVideo', function(tag:String)
      {
        var video = MusicBeatState.getVariables().get(tag + '_synced_video');
        if (Std.isOfType(video, SyncedVideoSprite)) cast(video, SyncedVideoSprite).resume();
      });

      Lua_helper.add_callback(lua, 'stopSyncedVideo', function(tag:String)
      {
        var video = MusicBeatState.getVariables().get(tag + '_synced_video');
        if (Std.isOfType(video, SyncedVideoSprite)) cast(video, SyncedVideoSprite).stop();
    });*/
  }
}
