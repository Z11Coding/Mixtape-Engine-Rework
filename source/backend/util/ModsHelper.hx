package backend.util;

import flixel.graphics.FlxGraphic;
import flixel.util.FlxSort;
import haxe.io.Path;
import openfl.display.BitmapData;
import openfl.filters.BitmapFilter;

using backend.util.ArrayTools;

class ModsHelper {
	public static function getModsWithPlayersRegistry():Array<String> {
		#if MODS_ALLOWED
		return Mods.parseList().enabled.filter(s ->Paths.exists(Paths.mods(s)+'/registry/players'));
		#else
		return [];
		#end
	}
	public inline static function loadabsoluteGraphic(path:String):FlxGraphic {
		if(!FunkinMemory.isTextureCached(path)) {
			Paths.cacheBitmap(path,null,BitmapData.fromFile(path));
		}
		return FunkinMemory.getCachedGraphic(path);
	}
	public inline static function getSoundChannel(sound:FlxSound):Null<lime.media.AudioSource>
	{
		if (sound == null) return null;

		@:privateAccess
		return sound._source;
	}
	public inline static function setFiltersOnCam(camera:FlxCamera,value:Array<BitmapFilter>){
		camera.filters = value;
		camera.filtersEnabled = (value.length>0);
	}
	#if sys
	public inline static function collectVideos():String{
		var dirsToList = new Array<String>();
		dirsToList.push('assets/videos/commercials/');
		if(Paths.exists('mods/videos/commercials'))dirsToList.push('mods/videos/commercials/');
		Mods.loadTopMod();
		var modsToSearch = Mods.getGlobalMods();
		modsToSearch.pushUnique(Mods.currentModDirectory);
		modsToSearch = modsToSearch.filter(s -> Paths.exists('mods/$s/videos/commercials')).map(s -> 'mods/$s/videos/commercials');

		dirsToList = dirsToList.concat(modsToSearch);
		var commercialsToSelect = new Array<String>();
		for(potencialComercials in dirsToList){
		  for (file in Paths.readDirectory(potencialComercials).filter(s -> s.endsWith(".mp4"))) {
			commercialsToSelect.push(potencialComercials + '/'+file);
		  }
		}
		return FlxG.random.getObject(commercialsToSelect);
	  }
	#end
}
