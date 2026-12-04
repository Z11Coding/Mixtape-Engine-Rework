package funkin.ui.psychui;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.input.keyboard.FlxKey;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.PlayerSettings;
import funkin.input.Controls.Device;
import funkin.util.InputUtil;
import funkin.ui.psychui.PsychUIKeybind.KeybindCaptureSubstate;

class PsychUIKeybindButton extends FlxSpriteGroup
{
  public static final CLICK_EVENT = "keybind_click";
  public static final CHANGE_EVENT = "keybind_change";

  public var bg:FlxSprite;
  public var text:FlxText;
  public var variable:String;
  public var isWaitingForInput:Bool = false;
  public var onKeybindChange:String->Void;

  public function new(x:Float, y:Float, name:String, variable:String)
  {
    super(x, y);

    this.variable = variable;

    bg = new FlxSprite().makeGraphic(120, 20, FlxColor.WHITE);
    bg.color = FlxColor.BLACK;
    bg.alpha = 0.6;
    add(bg);

    text = new FlxText(2, 2, bg.width - 4, name + ': ' + getCurrentKeybind());
    text.color = FlxColor.WHITE;
    text.alignment = CENTER;
    add(text);

    updateDisplay();
  }

  function getCurrentKeybind():String
  {
    var controls = PlayerSettings.player1.controls;
    var keybind = controls.getInputsFor(controls.getControlFromName(variable), Keys);
    if (keybind.length > 0)
    {
      return keybind[0] == FlxKey.NONE ? 'NONE' : InputUtil.format(keybind[0], Keys);
    }
    return 'NONE';
  }

  function updateDisplay()
  {
    var currentKey = getCurrentKeybind();
    if (isWaitingForInput)
    {
      text.text = text.text.split(':')[0] + ': --';
      bg.color = FlxColor.YELLOW;
    }
    else
    {
      text.text = text.text.split(':')[0] + ': ' + currentKey;
      bg.color = FlxColor.BLACK;
    }
  }

  override function update(elapsed:Float)
  {
    super.update(elapsed);

    if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(bg, camera))
    {
      if (!isWaitingForInput)
      {
        startWaitingForInput();
      }
    }

    if (isWaitingForInput)
    {
      // Check for escape to cancel
      if (FlxG.keys.justPressed.ESCAPE)
      {
        cancelWaitingForInput();
        return;
      }

      // Check for any key input
      var newKey:FlxKey = FlxKey.NONE;

      // Check for keyboard input
      for (key in FlxG.keys.getIsDown())
      {
        if (key.ID != FlxKey.ESCAPE)
        {
          newKey = key.ID;
          break;
        }
      }

      if (newKey != FlxKey.NONE)
      {
        setKeybind(newKey);
        isWaitingForInput = false;
        updateDisplay();

        if (onKeybindChange != null) onKeybindChange(newKey.toString());
        PsychUIEventHandler.event(CHANGE_EVENT, this);
      }
    }
  }

  function startWaitingForInput()
  {
    isWaitingForInput = true;
    updateDisplay();

    // Create an invisible blocking substate to prevent other inputs
    FlxG.state.openSubState(new KeybindCaptureSubstate());

    PsychUIEventHandler.event(CLICK_EVENT, this);
  }

  function cancelWaitingForInput()
  {
    isWaitingForInput = false;
    updateDisplay();

    // Close the blocking substate
    if (FlxG.state.subState != null)
    {
      FlxG.state.closeSubState();
    }
  }

  function setKeybind(key:FlxKey)
  {
    var controls = PlayerSettings.player1.controls;
    var control = controls.getControlFromName(variable);
    var keybind = controls.getInputsFor(control, Keys);
    var previousKey = keybind.length > 0 ? keybind[0] : FlxKey.NONE;
    controls.replaceBinding(control, Keys, key, previousKey);
    PlayerSettings.player1.saveControls();
  }
}
