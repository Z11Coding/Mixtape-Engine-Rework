package funkin.data;

import funkin.play.notes.NoteSprite;

class COD
{
  public static var deathVar:String;
  public static var missDeath:String;
  public static var missDeath2:String;
  public static var missDeath3:String;
  public static var missDeath4:String;
  public static var noHealth:String;
  public static var rDeath:String;
  public static var ukTxt:String;
  public static var COD:String;
  public static var scriptCOD:String;
  public static var custom:String;

  public static function initCOD():Void
  {
    deathVar = "Cause of death: ";
    noHealth = "Ran out of health.";
    missDeath = "Missed a note at 0 health.";
    missDeath2 = "Missed a note.";
    missDeath3 = "Out of Lives.";
    missDeath4 = "Missed a note at 0 health and no lives.";
    rDeath = "Pressed R.";
    ukTxt = "Unknown.";
    scriptCOD = "???";
    COD = "???";
    custom = "???";
  }

  public static function setPresetCOD(?note:NoteSprite, ?reason:String) // Backwards Compat
  {
    if (scriptCOD != "???") COD = scriptCOD;
    else if (note != null && note.cod != "???") COD = note.cod;
    else
    {
      switch (reason)
      {
        case "miss0":
          COD = missDeath;
        case "miss":
          COD = missDeath2;
        case "missL":
          COD = missDeath3;
        case "missL0":
          COD = missDeath4;
        case "noHealth":
          COD = noHealth;
        case "r":
          COD = rDeath;
        case "badNote":
          COD = "Hit a Hurt Note.";
        case "custom":
          COD = custom;
        default:
          COD = ukTxt;
      }
    }
  }

  public static function setCOD(?o:Dynamic, ?reason:String) // Backwards Compat
  {
    COD = reason == null ? ukTxt : reason;
  }

  public static function getCOD():String return deathVar + "\n[pause:0.5]" + COD;

  public static function getCODNoPause():String return deathVar + "\n" + COD;

  public static function getCODNoVar():String return COD;

  public static function resetCOD():Void
  {
    COD = "???";
  }
}
