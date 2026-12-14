package funkin.modding.psych.scripting.states;

import flixel.FlxG;
import flixel.util.FlxColor;
import funkin.Conductor;
import funkin.assets.Assets;
import funkin.assets.Paths;
import funkin.modding.psych.scripting.FunkinLua;
import funkin.play.PlayState;
import funkin.play.PlayStatePlaylist;
import funkin.video.VideoSprite;
import flixel.util.FlxTimer;
import llua.Lua;
import llua.Lua.Lua_helper;
import llua.State;
import funkin.play.character.BaseCharacter.CharacterType;

class PlayStateFunctions
{
  public static function implement(funk:FunkinLua)
  {
    var lua:State = funk.lua;
    var game = PlayState.instance;
    var chart = game.currentChart;
    // Song/Week shit
    funk.set('curBpm', Conductor.instance.bpm);
    funk.set('bpm', chart?.getStartingBPM() ?? Conductor.instance.bpm);
    funk.set('scrollSpeed', chart?.scrollSpeed ?? 1);
    funk.set('crochet', Conductor.instance.currentBeatTime);
    funk.set('stepCrochet', Conductor.instance.currentStepTime);
    funk.set('songLength', FlxG.sound.music?.length ?? 0);
    funk.set('songName', chart?.songName ?? game.currentSong.id);
    // funk.set('songPath', Paths.formatToSongPath(PlayfieldManager.SONG.song));
    // funk.set('loadedSongName', Song.loadedSongName);
    // funk.set('loadedSongPath', Paths.formatToSongPath(Song.loadedSongName));
    // funk.set('chartPath', Song.chartPath);
    funk.set('startedCountdown', false);
    funk.set('curStage', PlayState.instance.currentStageId);
    funk.set('isStoryMode', PlayStatePlaylist.isStoryMode);

    funk.set('difficulty', PlayState.instance.currentDifficulty.toLowerCase());
    funk.set('difficultyName', PlayState.instance.currentDifficulty);
    // funk.set('difficultyPath', Difficulty.getFilePath());
    // funk.set('difficultyNameTranslation', Difficulty.getString(true));

    // funk.set('weekRaw', PlayState.storyWeek);
    // funk.set('week', WeekData.weeksList[PlayState.storyWeek]);
    funk.set('seenCutscene', game.isInCutscene);
    funk.set('hasVocals', (game.vocals != null));

    if (game != null) @:privateAccess
    {
      funk.set('curSection', Conductor.instance.currentMeasure);
      funk.set('curBeat', Conductor.instance.currentBeat);
      funk.set('curStep', Conductor.instance.currentStep);
      funk.set('curDecBeat', Conductor.instance.beatLengthMs);
      funk.set('curDecStep', Conductor.instance.stepLengthMs);

      /*funk.set('score', game.comboManager?.songScore);
        funk.set('misses', game.comboManager?.songMisses);
        funk.set('hits', game.comboManager?.songHits);
        funk.set('combo', game.comboManager?.combo);
       */
      funk.set('deaths', PlayState.instance.deathCounter);
      /*

        funk.set('rating', game.comboManager?.ratingPercent);
        funk.set('ratingName', game.comboManager?.ratingName);
        funk.set('ratingFC', game.comboManager?.ratingFC);
        funk.set('totalPlayed', game.comboManager?.totalPlayed);
        funk.set('totalNotesHit', game.comboManager?.totalNotesHit);

        // Backwards compat
        funk.set('songScore', game.comboManager?.songScore);
          funk.set('songMisses', game.comboManager?.songMisses);
          funk.set('ratingPercent', game.comboManager?.ratingPercent); */

      funk.set('inGameOver', game.isPlayerDying);
      // funk.set('mustHitSection', curSection != null ? (curSection.mustHitSection == true) : false);
      // funk.set('altAnim', curSection != null ? (curSection.altAnim == true) : false);
      // funk.set('gfSection', curSection != null ? (curSection.gfSection == true) : false);

      // funk.set('healthGainMult', game.healthGain);
      // funk.set('healthLossMult', game.healthLoss);

      #if FLX_PITCH
      funk.set('playbackRate', game.playbackRate);
      #else
      funk.set('playbackRate', 1);
      #end

      // funk.set('guitarHeroSustains', game.guitarHeroSustains);
      // funk.set('instakillOnMiss', game.instakillOnMiss);
      funk.set('botPlay', game.isBotPlayMode);
      funk.set('practice', game.isPracticeMode);

      // Default character data
      /*funk.set('defaultBoyfriendX', game.BF_X);
        funk.set('defaultBoyfriendY', game.BF_Y);
        funk.set('defaultOpponentX', game.DAD_X);
        funk.set('defaultOpponentY', game.DAD_Y);
        funk.set('defaultGirlfriendX', game.GF_X);
        funk.set('defaultGirlfriendY', game.GF_Y); */

      funk.set('boyfriendName', game.currentStage?.getBoyfriend() != null ? game.currentStage?.getBoyfriend()?.characterId : chart?.characters?.player);
      funk.set('dadName', game.currentStage?.getDad() != null ? game.currentStage?.getDad()?.characterId : chart?.characters?.opponent);
      funk.set('gfName', game.currentStage?.getGirlfriend() != null ? game.currentStage?.getGirlfriend()?.characterId : chart?.characters?.girlfriend);

      // Noteskin/Splash
      /*funk.set('noteSkin', ClientPrefs.data.noteSkin);
        funk.set('noteSkinPostfix', Note.getNoteSkinPostfix());
        funk.set('splashSkin', ClientPrefs.data.splashSkin);
        funk.set('splashSkinPostfix', NoteSplash.getSplashSkinPostfix());
        funk.set('splashAlpha', ClientPrefs.data.splashAlpha); */
    }

    // stupid bietch ass functions
    /*Lua_helper.add_callback(lua, "addScore", function(value:Int = 0)
      {
        game.comboManager.songScore += value;
        game.comboManager.RecalculateRating();
      });
      Lua_helper.add_callback(lua, "addMisses", function(value:Int = 0)
      {
        game.comboManager.songMisses += value;
        game.comboManager.RecalculateRating();
      });
      Lua_helper.add_callback(lua, "addHits", function(value:Int = 0)
      {
        game.comboManager.songHits += value;
        game.comboManager.RecalculateRating();
      });
      Lua_helper.add_callback(lua, "setScore", function(value:Int = 0)
      {
        game.comboManager.songScore = value;
        game.comboManager.RecalculateRating();
      });
      Lua_helper.add_callback(lua, "setMisses", function(value:Int = 0)
      {
        game.comboManager.songMisses = value;
        game.comboManager.RecalculateRating();
      });
      Lua_helper.add_callback(lua, "setHits", function(value:Int = 0)
      {
        game.comboManager.songHits = value;
        game.comboManager.RecalculateRating();
    });*/
    Lua_helper.add_callback(lua, "setHealth", function(value:Float = 1) game.health = value);
    Lua_helper.add_callback(lua, "addHealth", function(value:Float = 0) game.health += value);
    Lua_helper.add_callback(lua, "damage", function(value:Float = 0, ?lethal:Bool = true, ?causeOfDeath:String = null)
    {
      // Calculate potential new health value
      var newHealth = game.health - value;

      // Check if damage would be lethal
      if (lethal && newHealth <= 0)
      {
        // Set cause of death if provided
        if (causeOfDeath != null && causeOfDeath.trim() != "")
        {
          funkin.data.COD.setCOD(null, causeOfDeath);
        }
        else
        {
          funkin.data.COD.setCOD(null, 'Took lethal damage. (${funk.scriptName})');
        }

        // Apply damage and trigger death
        game.health = newHealth;
        // game.doDeathCheck(true);
      }
      else if (!lethal)
      {
        // Non-lethal damage: don't let health go below a small positive value
        game.health = Math.max(newHealth, 0.001);
      }
      else
      {
        // Normal damage that could be lethal but health won't drop to 0 or below
        game.health = newHealth;
      }
    });
    Lua_helper.add_callback(lua, "getHealth", function() return game.health);

    Lua_helper.add_callback(lua, "addCharacterToList", function(name:String, type:String)
    {
      var charType:CharacterType = OTHER;
      switch (type.toLowerCase())
      {
        case 'dad':
          charType = DAD;
        case 'gf' | 'girlfriend':
          charType = GF;
        default:
          charType = BF;
      }
      game.currentStage.preloadCharacter(name, charType);
    });

    // others
    Lua_helper.add_callback(lua, "triggerEvent", function(name:String, ?value1:String = '', ?value2:String = '')
    {
      game.triggerEvent(name, value1, value2, Conductor.instance.songPosition);
      // trace('Triggered event: ' + name + ', ' + value1 + ', ' + value2);
      return true;
    });

    Lua_helper.add_callback(lua, "startCountdown", function()
    {
      game.startCountdown();
      return true;
    });
    Lua_helper.add_callback(lua, "endSong", function()
    {
      game.endSong();
      return true;
    });
    Lua_helper.add_callback(lua, "restartSong", function(?skipTransition:Bool = false)
    {
      game.needsReset = true;
      return true;
    });
    /*Lua_helper.add_callback(lua, "exitSong", function(?skipTransition:Bool = false)
        {
          if (skipTransition)
          {
            FlxTransitionableState.skipNextTransIn = true;
            FlxTransitionableState.skipNextTransOut = true;
          }

          if (PlayState.isStoryMode) MusicBeatState.switchState(new StoryMenuState());
          else
            FreeplayManager.openFreeplay();
          return true;
      });
      Lua_helper.add_callback(lua, "getCharacterX", function(type:String)
        {
          switch (type.toLowerCase())
          {
            case 'dad' | 'opponent':
              return game.dadGroup.x;
            case 'gf' | 'girlfriend':
              return game.gfGroup.x;
            default:
              return game.boyfriendGroup.x;
          }
        });
        Lua_helper.add_callback(lua, "setCharacterX", function(type:String, value:Float)
        {
          switch (type.toLowerCase())
          {
            case 'dad' | 'opponent':
              game.dadGroup.x = value;
            case 'gf' | 'girlfriend':
              game.gfGroup.x = value;
            default:
              game.boyfriendGroup.x = value;
          }
        });
        Lua_helper.add_callback(lua, "getCharacterY", function(type:String)
        {
          switch (type.toLowerCase())
          {
            case 'dad' | 'opponent':
              return game.dadGroup.y;
            case 'gf' | 'girlfriend':
              return game.gfGroup.y;
            default:
              return game.boyfriendGroup.y;
          }
        });
        Lua_helper.add_callback(lua, "setCharacterY", function(type:String, value:Float)
        {
          switch (type.toLowerCase())
          {
            case 'dad' | 'opponent':
              game.dadGroup.y = value;
            case 'gf' | 'girlfriend':
              game.gfGroup.y = value;
            default:
              game.boyfriendGroup.y = value;
          }
        });
        Lua_helper.add_callback(lua, "cameraSetTarget", function(target:String)
          {
            switch (target.trim().toLowerCase())
            {
              case 'gf', 'girlfriend':
                game.moveCameraToGirlfriend();
              case 'dad', 'opponent':
                game.moveCamera(true);
              default:
                game.moveCamera(false);
            }
    });*/

    Lua_helper.add_callback(lua, "setCameraFollowPoint", function(x:Float, y:Float) game.cameraFollowPoint.setPosition(x, y));
    Lua_helper.add_callback(lua, "addCameraFollowPoint", function(?x:Float = 0, ?y:Float = 0)
    {
      game.cameraFollowPoint.x += x;
      game.cameraFollowPoint.y += y;
    });
    Lua_helper.add_callback(lua, "getCameraFollowX", () -> game.cameraFollowPoint.x);
    Lua_helper.add_callback(lua, "getCameraFollowY", () -> game.cameraFollowPoint.y);

    /*Lua_helper.add_callback(lua, "setRatingPercent", function(value:Float)
      {
        game.comboManager.ratingPercent = value;
        game.setOnScripts('rating', game.comboManager.ratingPercent);
      });
      Lua_helper.add_callback(lua, "setRatingName", function(value:String)
      {
        game.comboManager.ratingName = value;
        game.setOnScripts('ratingName', game.comboManager.ratingName);
      });
      Lua_helper.add_callback(lua, "setRatingFC", function(value:String)
      {
        game.comboManager.ratingFC = value;
        game.setOnScripts('ratingFC', game.comboManager.ratingFC);
    });*/

    Lua_helper.add_callback(lua, "characterDance", function(character:String)
    {
      switch (character.toLowerCase())
      {
        case 'dad':
          game.currentStage?.getDad()?.dance(true);
        case 'gf' | 'girlfriend':
          if (game.currentStage?.getGirlfriend() != null) game.currentStage?.getGirlfriend()?.dance(true);
        default:
          game.currentStage?.getBoyfriend()?.dance(true);
      }
    });

    // Lua_helper.add_callback(lua, "updateScoreText", function() game.updateScoreText());

    Lua_helper.add_callback(lua, "setHealthBarColors", function(left:String, right:String)
    {
      var left_color:Null<FlxColor> = null;
      var right_color:Null<FlxColor> = null;
      if (left != null && left != '') left_color = FlxColor.fromString(left);
      if (right != null && right != '') right_color = FlxColor.fromString(right);
      // game.healthBar.set_color(left_color, right_color);
    });
    Lua_helper.add_callback(lua, "setTimeBarColors", function(left:String, right:String)
    {
      var left_color:Null<FlxColor> = null;
      var right_color:Null<FlxColor> = null;
      if (left != null && left != '') left_color = FlxColor.fromString(left);
      if (right != null && right != '') right_color = FlxColor.fromString(right);
      // game.timeBar.setColors(left_color, right_color);
    });

    Lua_helper.add_callback(lua, "startDialogue", function(dialogueFile:String, ?music:String = null)
    {
      PlayState.instance.startConversation(dialogueFile);
      // if (music != null) FlxG.sound.play(Paths.music(music), 1, true);
      return true;
    });

    Lua_helper.add_callback(
      lua,
      "startVideo",
      function(videoFile:String, ?canSkip:Bool = true, ?forMidSong:Bool = false, ?shouldLoop:Bool = false, ?playOnLoad:Bool = true)
      {
        #if VIDEOS_ALLOWED
        var videoPath = Paths.video(videoFile);
        if (!videoPath.exists())
        {
          FunkinLua.luaTrace('startVideo: Video file not found: $videoFile', false, false, FlxColor.RED);
          return false;
        }

        var video = new VideoSprite(Assets.getPath(videoPath), forMidSong, canSkip, shouldLoop);
        game.isInCutscene = !forMidSong;
        if (!forMidSong)
        {
          video.finishCallback = function()
          {
            game.isInCutscene = false;
            if (game.isSongEnd) game.endSong(true);
            else if (game.isInCountdown) game.startCountdown();
          };
        }
        game.add(video);
        if (playOnLoad) video.play();
        return true;
        #else
        PlayState.instance.isInCutscene = true;
        new FlxTimer().start(0.1, function(tmr:FlxTimer)
        {
          PlayState.instance.isInCutscene = false;
          if (game.isSongEnd) game.endSong();
          else
            game.startCountdown();
        });
        return true;
        #end
      }
    );
  }
}
