package funkin.ui.options;

import flixel.FlxCamera;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.group.FlxSpriteGroup.FlxTypedSpriteGroup;
import flixel.math.FlxPoint;
import funkin.ui.AtlasText.AtlasFont;
import funkin.ui.Page;
import funkin.graphics.FunkinCamera;
import funkin.graphics.FunkinSprite;
import funkin.ui.TextMenuList.TextMenuItem;
import funkin.ui.options.items.CheckboxPreferenceItem;
import funkin.ui.options.items.NumberPreferenceItem;
import funkin.ui.options.items.EnumPreferenceItem;
import funkin.ui.debug.FunkinDebugDisplay.DebugDisplayMode;
#if FEATURE_TOUCH_CONTROLS
import funkin.touch.ui.FunkinBackButton;
import funkin.touch.input.ControlsHandler;
import funkin.touch.ui.FunkinHitbox.FunkinHitboxControlSchemes;
import funkin.util.TouchUtil;
import funkin.util.SwipeUtil;
#end
import funkin.util.HapticUtil;
import lime.ui.WindowVSyncMode;

class GameplayModifiersSubmenu extends Page<OptionsState.OptionsMenuPageName>
{
  var items:TextMenuList;
  var preferenceItems:FlxTypedSpriteGroup<FlxSprite>;
  var preferenceDesc:Array<String> = [];
  var itemDesc:FlxText;
  var itemDescBox:FunkinSprite;
  var menuCamera:FlxCamera;
  var hudCamera:FlxCamera;
  var camFollow:FlxObject;

  public function new()
  {
    super();

    menuCamera = new FunkinCamera('prefMenu');
    FlxG.cameras.add(menuCamera, false);
    menuCamera.bgColor = 0x0;

    hudCamera = new FlxCamera();
    FlxG.cameras.add(hudCamera, false);
    hudCamera.bgColor = 0x0;

    camera = menuCamera;

    add(items = new TextMenuList());
    add(preferenceItems = new FlxTypedSpriteGroup<FlxSprite>());

    add(itemDescBox = new FunkinSprite());
    itemDescBox.cameras = [hudCamera];

    add(itemDesc = new FlxText(0, 0, 1180, null, 32));
    itemDesc.cameras = [hudCamera];

    createPrefItems();
    createPrefDescription();

    camFollow = new FlxObject(FlxG.width / 2, 0, 140, 70);

    menuCamera.follow(camFollow, null, 0.085);
    var margin = 160;
    menuCamera.deadzone.set(0, margin, menuCamera.width, menuCamera.height - margin * 2);
    menuCamera.minScrollY = 0;

    items.onChange.add(function(selected)
    {
      itemDesc.text = preferenceDesc[items.selectedIndex];
    });

    #if FEATURE_TOUCH_CONTROLS
    var backButton:FunkinBackButton = new FunkinBackButton(FlxG.width - 230, FlxG.height - 200, exit, 1.0);
    add(backButton);
    #end
  }

  /**
   * Create the description for preferences.
   */
  function createPrefDescription():Void
  {
    itemDescBox.makeSolidColor(1, 1, FlxColor.BLACK);
    itemDescBox.alpha = 0.6;
    itemDesc.setFormat(funkin.assets.Paths.font('ui/fonts/VCR OSD Mono'), 32, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
    itemDesc.borderSize = 3;

    // Update the text.
    itemDesc.text = preferenceDesc[items.selectedIndex];
    itemDesc.screenCenter();
    itemDesc.y += 270;

    // Create the box around the text.
    itemDescBox.setPosition(itemDesc.x - 10, itemDesc.y - 10);
    itemDescBox.setGraphicSize(Std.int(itemDesc.width + 20), Std.int(itemDesc.height + 25));
    itemDescBox.updateHitbox();
  }

  /**
   * Create the menu items for each of the preferences.
   */
  function createPrefItems():Void
  {
    createPrefItemNumber('Scroll Speed', 'The manual scroll speed to apply to every song.', function(value:Float):Void
    {
      Preferences.scrollspeed = value;
    }, function(s:Float)
    {
      return '${s}X';
    }, Preferences.scrollspeed, 0.1, 3, 0.1, 1);
    createPrefItemEnum(
      'Scroll Type',
      'The method of applying the manual scroll to apply to the scroll speed.\nConstant: sets the scroll speed, and disables all speed changes if there are any\nMultiplicative: multiplies the scroll factor by the set scroll speed. (This includes scroll speed change events!)',
      [
        "Constant" => 'constant',
        "Multiplicative" => 'multiplicative'
      ],
      (key:String, value:String) ->
      {
        Preferences.scrolltype = value;
      },
      Preferences.scrolltype
    );
    createPrefItemNumber('Playback Rate', 'The speed multiplier for songs.', function(value:Float):Void
    {
      Preferences.songspeed = value;
    }, function(s:Float)
    {
      return '${s}X';
    }, Preferences.songspeed, 0.1, 3, 0.1, 1);
    createPrefItemNumber('Health Gain', 'Multiply the amount of health gain per hit.', function(value:Float):Void
    {
      Preferences.healthgain = value;
    }, function(s:Float)
    {
      return '${s}X';
    }, Preferences.healthgain, 1, 5, 0.1, 1);
    createPrefItemNumber('Health Loss', 'Multiply the amount of health lost per miss.', function(value:Float):Void
    {
      Preferences.healthloss = value;
    }, function(s:Float)
    {
      return '${s}X';
    }, Preferences.healthloss, 1, 5, 0.1, 1);
    createPrefItemEnum('Chart Modifier', 'Applies a modifier to the chart.', [
      "Random" => 'random',
      "RandomBasic" => 'randombasic',
      "RandomComplex" => 'randomcomplex',
      "Flip" => 'flip',
      "Pain" => 'pain',
      "ManiaConverter" => 'maniaconverter',
      "Stairs" => 'stairs',
      "Wave" => 'wave',
      "Trills" => 'trills',
      "Amalgam" => 'amalgam',
    ], (key:String, value:String) ->
      {
        Preferences.scrolltype = value;
      }, Preferences.scrolltype);

    createPrefItemCheckbox("InstaKill", "If enabled, if you miss or hit a hurt note, you instantly die.", function(value:Bool):Void
    {
      Preferences.instakill = value;
    }, Preferences.instakill, false);
    createPrefItemEnum('Accuracy Mode', 'Limits you to achieve as best or better rating, or else it resets the song.', [
      "Off" => 'off',
      "Rank" => 'rank',
      "Accuracy" => 'accuracy',
      "Judgement" => 'judgement',
      "All" => 'all',
    ], (key:String, value:String) ->
      {
        Preferences.accuracyMode = value;
      }, Preferences.accuracyMode);
    createPrefItemCheckbox("Practice Mode", "If enabled, you can no longer die, but your score and rank are no longer saved.", function(value:Bool):Void
    {
      Preferences.practice = value;
    }, Preferences.practice, false);
    createPrefItemCheckbox("Botplay Mode", "If enabled, the chart autoplays itself.", function(value:Bool):Void
    {
      Preferences.botplay = value;
    }, Preferences.botplay, false);
    createPrefItemCheckbox("Showcase Mode", "If enabled, enables botplay without the visual difference.", function(value:Bool):Void
    {
      Preferences.showcase = value;
    }, Preferences.showcase, false);
    createPrefItemCheckbox("GF Mode", "If enabled, makes you tap left and right to the beat, just like Girlfriend!", function(value:Bool):Void
    {
      Preferences.gfMode = value;
    }, Preferences.gfMode, false);
    createPrefItemCheckbox("Opponent Mode", "If enabled, makes you play the opponent's side instead!", function(value:Bool):Void
    {
      Preferences.opponentplay = value;
    }, Preferences.opponentplay, false);
    createPrefItemCheckbox("Bothplay Mode", "If enabled, makes you play both your and your opponent's sides!", function(value:Bool):Void
    {
      Preferences.bothMode = value;
    }, Preferences.bothMode, false);
    createPrefItemCheckbox("Mix-Up Mode", "If enabled, makes the game play similar to RoFNF!", function(value:Bool):Void
    {
      Preferences.mixMode = value;
    }, Preferences.mixMode, false);
  }

  var addedDiffSel:Bool = false;

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    if (Preferences.mixMode && !addedDiffSel)
    {
      addedDiffSel = true;
      insertPrefItemNumber(14, "Mix-Up Mode Difficulty", "If enabled, makes the game play similar to RoFNF!", function(value:Float):Void
      {
        Preferences.oppDifficulty = Std.int(value);
      }, function(v:Float):String
      {
        return switch (v)
        {
          case 0:
            'Baby Mode';
          case 1:
            'Easier';
          case 2:
            'Normal';
          case 3:
            'Harder';
          case 4:
            'Hardest';
          case 5:
            'Average FNF Player';
          case 6:
            'Dont';
          default:
            'Average FNF Player';
        }
      }, Preferences.oppDifficulty, 5, 0, 6, 1);
    }
    else if (!Preferences.mixMode && addedDiffSel)
    {
      addedDiffSel = false;
      items.removeItem("Mix-Up Mode Difficulty");
    }

    // Positions the camera to the selected item.
    if (items != null) camFollow.y = items.selectedItem.y;

    // Indent the selected item.
    items.forEach(function(daItem:TextMenuItem)
    {
      var thyOffset:Int = 0;
      // Initializing thy text width (if thou text present)
      var thyTextWidth:Int = 0;
      switch (Type.typeof(daItem))
      {
        case TClass(CheckboxPreferenceItem):
          thyTextWidth = 0;
          thyOffset = 0;
        case TClass(EnumPreferenceItem):
          thyTextWidth = cast(daItem, EnumPreferenceItem<Dynamic>).lefthandText.getWidth();
          thyOffset = 0 + thyTextWidth - 75;
        case TClass(NumberPreferenceItem):
          thyTextWidth = cast(daItem, NumberPreferenceItem).lefthandText.getWidth();
          thyOffset = 0 + thyTextWidth - 75;
        default:
          // Huh?
      }

      if (items.selectedItem == daItem)
      {
        thyOffset += 150;
      }
      else
      {
        thyOffset += 120;
      }

      daItem.x = thyOffset + funkin.ui.FullScreenScaleMode.gameNotchSize.x;
    });
  }

  // - Preference item creation methods -
  // Should be moved into a separate PreferenceItems class but you can't access PreferencesMenu.items and PreferencesMenu.preferenceItems from outside.

  /**
   * Creates a pref item that works with booleans
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   */
  function createPrefItemCheckbox(prefName:String, prefDesc:String, onChange:Bool->Void, defaultValue:Bool, available:Bool = true):Void
  {
    var checkbox:CheckboxPreferenceItem = new CheckboxPreferenceItem(
      funkin.ui.FullScreenScaleMode.gameNotchSize.x,
      120 * (items.length - 1 + 1),
      defaultValue,
      available
    );

    items.createItem(0, (120 * items.length) + 30, prefName, AtlasFont.BOLD, function()
    {
      var value = !checkbox.currentValue;
      onChange(value);
      checkbox.currentValue = value;
    }, false, available);

    preferenceItems.add(checkbox);
    preferenceDesc.push(prefDesc);
  }

  /**
   * Insert a pref item that works with booleans
   * @param insertPos The position in the menu you want to put this setting. Useful for dynamic settings that don't need to be there if it's dependant on another option being on
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   */
  function insertPrefItemCheckbox(insertPos:Int, prefName:String, prefDesc:String, onChange:Bool->Void, defaultValue:Bool, available:Bool = true):Void
  {
    var checkbox:CheckboxPreferenceItem = new CheckboxPreferenceItem(
      funkin.ui.FullScreenScaleMode.gameNotchSize.x,
      120 * (items.length - 1 + 1),
      defaultValue,
      available
    );

    items.createItem(0, (120 * items.length) + 30, prefName, AtlasFont.BOLD, function()
    {
      var value = !checkbox.currentValue;
      onChange(value);
      checkbox.currentValue = value;
    }, false, available);

    preferenceItems.insert(insertPos, checkbox);
    preferenceDesc.insert(insertPos, prefDesc);
  }

  /**
   * Creates a pref item that works with general numbers
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param valueFormatter Will get called every time the game needs to display the float value; use this to change how the displayed value looks
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   * @param min Minimum value (example: 0)
   * @param max Maximum value (example: 10)
   * @param step The value to increment/decrement by (default = 0.1)
   * @param precision Rounds decimals up to a `precision` amount of digits (ex: 4 -> 0.1234, 2 -> 0.12)
   */
  function createPrefItemNumber(prefName:String,
    prefDesc:String,
    onChange:Float->Void,
    ?valueFormatter:Float->String,
    defaultValue:Float,
    min:Float,
    max:Float,
    step:Float = 0.1,
    precision:Int):Void
  {
    var item = new NumberPreferenceItem(
      funkin.ui.FullScreenScaleMode.gameNotchSize.x,
      (120 * items.length) + 30,
      prefName,
      defaultValue,
      min,
      max,
      step,
      precision,
      onChange,
      valueFormatter
    );
    items.addItem(prefName, item);
    preferenceItems.add(item.lefthandText);
    preferenceDesc.push(prefDesc);
  }

  /**
   * Insert a pref item that works with general numbers
   * @param insertPos The position in the menu you want to put this setting. Useful for dynamic settings that don't need to be there if it's dependant on another option being on
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param valueFormatter Will get called every time the game needs to display the float value; use this to change how the displayed value looks
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   * @param min Minimum value (example: 0)
   * @param max Maximum value (example: 10)
   * @param step The value to increment/decrement by (default = 0.1)
   * @param precision Rounds decimals up to a `precision` amount of digits (ex: 4 -> 0.1234, 2 -> 0.12)
   */
  function insertPrefItemNumber(insertPos:Int,
    prefName:String,
    prefDesc:String,
    onChange:Float->Void,
    ?valueFormatter:Float->String,
    defaultValue:Float,
    min:Float,
    max:Float,
    step:Float = 0.1,
    precision:Int):Void
  {
    var item = new NumberPreferenceItem(
      funkin.ui.FullScreenScaleMode.gameNotchSize.x,
      (120 * items.length) + 30,
      prefName,
      defaultValue,
      min,
      max,
      step,
      precision,
      onChange,
      valueFormatter
    );
    items.addItem(prefName, item);
    preferenceItems.insert(insertPos, item.lefthandText);
    preferenceDesc.insert(insertPos, prefDesc);
  }

  /**
   * Creates a pref item that works with number percentages
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   * @param min Minimum value (default = 0)
   * @param max Maximum value (default = 100)
   */
  function createPrefItemPercentage(prefName:String, prefDesc:String, onChange:Int->Void, defaultValue:Int, min:Int = 0, max:Int = 100):Void
  {
    var newCallback = function(value:Float)
    {
      onChange(Std.int(value));
    };
    var formatter = function(value:Float)
    {
      return '${value}%';
    };
    var item = new NumberPreferenceItem(
      funkin.ui.FullScreenScaleMode.gameNotchSize.x,
      (120 * items.length) + 30,
      prefName,
      defaultValue,
      min,
      max,
      10,
      0,
      newCallback,
      formatter
    );
    items.addItem(prefName, item);
    preferenceItems.add(item.lefthandText);
    preferenceDesc.push(prefDesc);
  }

  /**
   * Creates a pref item that works with number percentages
   * @param insertPos The position in the menu you want to put this setting. Useful for dynamic settings that don't need to be there if it's dependant on another option being on
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   * @param min Minimum value (default = 0)
   * @param max Maximum value (default = 100)
   */
  function insertPrefItemPercentage(insertPos:Int, prefName:String, prefDesc:String, onChange:Int->Void, defaultValue:Int, min:Int = 0, max:Int = 100):Void
  {
    var newCallback = function(value:Float)
    {
      onChange(Std.int(value));
    };
    var formatter = function(value:Float)
    {
      return '${value}%';
    };
    var item = new NumberPreferenceItem(
      funkin.ui.FullScreenScaleMode.gameNotchSize.x,
      (120 * items.length) + 30,
      prefName,
      defaultValue,
      min,
      max,
      10,
      0,
      newCallback,
      formatter
    );
    items.addItem(prefName, item);
    preferenceItems.insert(insertPos, item.lefthandText);
    preferenceDesc.insert(insertPos, prefDesc);
  }

  /**
   * Creates a pref item that works with enums
   * @param values Maps enum values to display strings _(ex: `NoteHitSoundType.PingPong => "Ping pong"`)_
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   */
  function createPrefItemEnum<T>(prefName:String, prefDesc:String, values:Map<String, T>, onChange:String->T->Void, defaultKey:String):Void
  {
    var item = new EnumPreferenceItem<T>(funkin.ui.FullScreenScaleMode.gameNotchSize.x, (120 * items.length) + 30, prefName, values, defaultKey, onChange);
    items.addItem(prefName, item);
    preferenceItems.add(item.lefthandText);
    preferenceDesc.push(prefDesc);
  }

  /**
   * Creates a pref item that works with enums
   * @param insertPos The position in the menu you want to put this setting. Useful for dynamic settings that don't need to be there if it's dependant on another option being on
   * @param values Maps enum values to display strings _(ex: `NoteHitSoundType.PingPong => "Ping pong"`)_
   * @param onChange Gets called every time the player changes the value; use this to apply the value
   * @param defaultValue The value that is loaded in when the pref item is created (usually your Preferences.settingVariable)
   */
  function insertPrefItemEnum<T>(insertPos:Int, prefName:String, prefDesc:String, values:Map<String, T>, onChange:String->T->Void, defaultKey:String):Void
  {
    var item = new EnumPreferenceItem<T>(funkin.ui.FullScreenScaleMode.gameNotchSize.x, (120 * items.length) + 30, prefName, values, defaultKey, onChange);
    items.addItem(prefName, item);
    preferenceItems.insert(insertPos, item.lefthandText);
    preferenceDesc.insert(insertPos, prefDesc);
  }

  override function exit():Void
  {
    camFollow.setPosition(640, 30);
    menuCamera.snapToTarget();
    super.exit();
  }
}
