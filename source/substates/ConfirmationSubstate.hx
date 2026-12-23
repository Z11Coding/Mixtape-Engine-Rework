package substates;

import backend.Paths;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.addons.ui.FlxUI;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;

class ConfirmationSubstate extends FlxSubState
{
    var message:String;
    var onYes:Void->Void;
    var onNo:Void->Void;

    var bg:FlxSprite;
    var dialogBox:FlxSprite;
    var messageText:FlxText;
    var yesButton:FlxButton;
    var noButton:FlxButton;

    public function new(message:String, onYes:Void->Void, ?onNo:Void->Void)
    {
        super();
        this.message = message;
        this.onYes = onYes;
        this.onNo = onNo != null ? onNo : function() {};
    }

    override function create()
    {
        super.create();

        // Semi-transparent background
        bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        bg.alpha = 0.6;
        add(bg);

        // Dialog box
        dialogBox = new FlxSprite().makeGraphic(400, 200, FlxColor.GRAY);
        dialogBox.screenCenter();
        add(dialogBox);

        // Message text
        messageText = new FlxText(dialogBox.x + 20, dialogBox.y + 20, dialogBox.width - 40, message);
        messageText.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, CENTER);
        add(messageText);

        // Yes button
        yesButton = new FlxButton(dialogBox.x + 80, dialogBox.y + dialogBox.height - 60, "Yes", clickYes);
        yesButton.setGraphicSize(80, 30);
        yesButton.updateHitbox();
        if (yesButton.label != null) {
            yesButton.label.fieldWidth = 80;
            yesButton.label.updateHitbox();
        }
        add(yesButton);

        // No button
        noButton = new FlxButton(dialogBox.x + 240, dialogBox.y + dialogBox.height - 60, "No", clickNo);
        noButton.setGraphicSize(80, 30);
        noButton.updateHitbox();
        if (noButton.label != null) {
            noButton.label.fieldWidth = 80;
            noButton.label.updateHitbox();
        }
        add(noButton);

        cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];
    }

    function clickYes()
    {
        FlxG.sound.play(Paths.sound('confirmMenu'));
        onYes();
        close();
    }

    function clickNo()
    {
        FlxG.sound.play(Paths.sound('cancelMenu'));
        onNo();
        close();
    }

    override function update(elapsed:Float)
    {
        super.update(elapsed);

        // ESC to cancel
        if (FlxG.keys.justPressed.ESCAPE)
        {
            clickNo();
        }

        // Enter to confirm
        if (FlxG.keys.justPressed.ENTER)
        {
            clickYes();
        }
    }
}
