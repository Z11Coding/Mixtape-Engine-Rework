package funkin.modding.psych.scripting;

import haxe.macro.Expr;

class ScriptValidator
{
  public static macro function validateScripts():Expr
  {
    // Script parsing happens in the runtime loaders, not in the compile-time macro context.
    return macro null;
  }
}
