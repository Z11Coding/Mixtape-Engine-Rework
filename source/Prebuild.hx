package source; // Yeah, I know...

import sys.io.File;

using tools.AnsiUtil;

/**
 * A script which executes before the game is built.
 */
class Prebuild
{
  static inline final BUILD_TIME_FILE:String = '.build_time';

  static function main():Void
  {
    var start:Float = Sys.time();
    // Sys.println(' INFO '.bold().bg_blue() + " Performing pre-build tasks...");

    saveBuildTime();
    patchHxvlcFramebuffer();

    var end:Float = Sys.time();
    var duration:Float = end - start;
    // Sys.println(' INFO '.bold().bg_blue() + ' Finished pre-build tasks in $duration seconds.');
  }

  // hxvlc 2.3.5 can be selected ahead of the project-local compatibility
  // class on Lime's generated classpath. Patch only the incompatible call.
  static function patchHxvlcFramebuffer():Void
  {
    var proc = new sys.io.Process("haxelib", ["libpath", "hxvlc"]);
    var output = proc.stdout.readAll().toString();
    var status = proc.exitCode();
    proc.close();
    if (status != 0) return;

    var lines = output.split("\n");
    if (lines.length == 0) return;
    var root = StringTools.trim(lines[0]);
    var path = haxe.io.Path.join([root, "source", "hxvlc", "openfl", "Texture.hx"]);
    if (!sys.FileSystem.exists(path)) return;

    var content = File.getContent(path);
    var oldCall = "__getFramebuffer(false, 0, 0);";
    var newCall = "__getGLFramebuffer(false, 0, 0);";
    if (content.indexOf(oldCall) >= 0)
    {
      File.saveContent(path, StringTools.replace(content, oldCall, newCall));
      Sys.println(" INFO  Patched hxvlc framebuffer compatibility: " + path);
    }
  }

  static function saveBuildTime():Void
  {
    // PostBuild.hx reads this file and computes the total build duration.
    var fo:sys.io.FileOutput = File.write(BUILD_TIME_FILE);
    var now:Float = Sys.time();
    fo.writeDouble(now);
    fo.close();
  }
}
