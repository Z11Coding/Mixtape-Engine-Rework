package states.editors.content;

import flash.net.FileFilter;
import flixel.FlxBasic;
import haxe.Exception;
import haxe.io.Path;
import lime.ui.*;
import openfl.events.Event;
import openfl.events.IOErrorEvent;
import openfl.net.FileReference;
#if sys
import sys.io.File;
#end

//Currently only supports OPEN and SAVE, might change that in the future, who knows
class FileDialogHandler extends FlxBasic
{
	var _fileRef:FileReferenceCustom;
	var _dialogMode:FileDialogType = OPEN;
	public function new()
	{
		_fileRef = new FileReferenceCustom();
		_fileRef.addEventListener(Event.CANCEL, onCancelFn);
		_fileRef.addEventListener(IOErrorEvent.IO_ERROR, onErrorFn);

		super();
	}

	// callbacks
	public var onComplete:Void->Void;
	public var onCancel:Void->Void;
	public var onError:Void->Void;

	/** Path returned by the most recently completed file/folder operation. */
	public var path:Null<String>;
	/** Text contents returned by the most recently opened file. */
	public var data:Null<String>;

	var _currentEvent:openfl.events.Event->Void;

	public function save(?fileName:String = '', ?dataToSave:Dynamic = '', ?onComplete:Void->Void, ?onCancel:Void->Void, ?onError:Void->Void)
	{
		if(!completed)
		{
			throw new Exception('You must finish previous operation before starting a new one.');
		}

		this._dialogMode = SAVE;
		_startUp(onComplete, onCancel, onError);

		removeEvents();
		_currentEvent = onSaveComplete;
		_fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		_fileRef.save(dataToSave, fileName);
	}

	public function open(?defaultName:String = null, ?title:String = null, ?filter:Array<FileFilter> = null, ?onComplete:Void->Void, ?onCancel:Void->Void, ?onError:Void->Void)
	{
		if(!completed)
		{
			throw new Exception('You must finish previous operation before starting a new one.');
		}

		this._dialogMode = OPEN;
		_startUp(onComplete, onCancel, onError);
		if(filter == null) filter = [new FileFilter('JSON', 'json')];
		#if mac
		filter = [];
		#end

		removeEvents();
		_currentEvent = onFileSelected;
		_fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		_fileRef.browseEx(OPEN, defaultName, title, filter);
	}

	public function openDirectory(?title:String = null, ?onComplete:Void->Void, ?onCancel:Void->Void, ?onError:Void->Void)
	{
		if(!completed)
		{
			throw new Exception('You must finish previous operation before starting a new one.');
		}

		this._dialogMode = OPEN_DIRECTORY;
		_startUp(onComplete, onCancel, onError);

		removeEvents();
		_currentEvent = onLoadDirectoryComplete;
		_fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		lime.ui.FileDialog.openDirectory(
			lime.app.Application.current.window,
			title,
			function(paths:Array<String>):Void
			{
				if (paths == null || paths.length == 0)
				{
					completed = true;
					if (onCancel != null) onCancel();
					return;
				}

				path = paths[0];
				data = null;
				completed = true;

				if (onComplete != null)
					onComplete();
			}
		);
	}

	/** Opens a text file and asynchronously returns its path and contents. */
	public static function openText(title:String, filters:Array<FileFilter>, onComplete:Dynamic->Void, ?onCancel:Void->Void, ?onError:Void->Void):FileDialogHandler
	{
		var handler = new FileDialogHandler();
		handler.open(null, title, filters, function()
		{
			try { if (onComplete != null) onComplete({path: handler.path, data: handler.data}); }
			catch (e:Dynamic) trace('File dialog callback failed: ' + e);
			handler.destroy();
		}, function()
		{
			if (onCancel != null) onCancel();
			handler.destroy();
		}, function()
		{
			if (onError != null) onError();
			handler.destroy();
		});
		return handler;
	}

	/** Opens a file picker and returns only the chosen path, without loading the file. */
	public static function openPath(title:String, filters:Array<FileFilter>, onComplete:String->Void, ?onCancel:Void->Void, ?onError:Void->Void):FileDialogHandler
	{
		var handler = new FileDialogHandler();
		handler._dialogMode = OPEN;
		handler._startUp(function()
		{
			@:privateAccess handler.path = handler._fileRef.__path;
			try { if (onComplete != null) onComplete(handler.path); }
			catch (e:Dynamic) trace('File picker callback failed: ' + e);
			handler.destroy();
		}, function()
		{
			if (onCancel != null) onCancel();
			handler.destroy();
		}, function()
		{
			if (onError != null) onError();
			handler.destroy();
		});
		handler.removeEvents();
		handler._currentEvent = function(_)
		{
			handler.completed = true;
			handler.removeEvents();
			if (handler.onComplete != null) handler.onComplete();
		};
		handler._fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, handler._currentEvent);
		if (filters == null) filters = [];
		#if mac
		filters = [];
		#end
		handler._fileRef.browseEx(OPEN, null, title, filters);
		return handler;
	}

	/** Opens a directory picker and asynchronously returns the selected path. */
	public static function openFolder(title:String, onComplete:String->Void, ?onCancel:Void->Void, ?onError:Void->Void):FileDialogHandler
	{
		var handler = new FileDialogHandler();
		handler.openDirectory(title, function()
		{
			try { if (onComplete != null) onComplete(handler.path); }
			catch (e:Dynamic) trace('Folder dialog callback failed: ' + e);
			handler.destroy();
		}, function()
		{
			if (onCancel != null) onCancel();
			handler.destroy();
		}, function()
		{
			if (onError != null) onError();
			handler.destroy();
		});
		return handler;
	}

	/** Saves text or byte data through the native save dialog. */
	public static function saveData(defaultName:String, dataToSave:Dynamic, onComplete:String->Void, ?onCancel:Void->Void, ?onError:Void->Void):FileDialogHandler
	{
		var handler = new FileDialogHandler();
		handler.save(defaultName, dataToSave, function()
		{
			try { if (onComplete != null) onComplete(handler.path); }
			catch (e:Dynamic) trace('Save dialog callback failed: ' + e);
			handler.destroy();
		}, function()
		{
			if (onCancel != null) onCancel();
			handler.destroy();
		}, function()
		{
			if (onError != null) onError();
			handler.destroy();
		});
		return handler;
	}

	public var completed:Bool = true;
	function onSaveComplete(_)
	{
		@:privateAccess
		this.path = _fileRef._trackSavedPath;
		this.completed = true;
		trace('Saved file to: $path');

		removeEvents();
		this.completed = true;
		if(onComplete != null) onComplete();
	}

	function onLoadComplete(_):Void
	{
		@:privateAccess
		this.path = _fileRef.__path;

		this.data = _fileRef.data.toString();
		this.completed = true;

		trace('Loaded file from: $path');

		removeEvents();

		if (onComplete != null)
			onComplete();
	}

	function onLoadDirectoryComplete(_)
	{
		@:privateAccess
		this.path = _fileRef.__path;
		this.completed = true;
		trace('Loaded directory: $path');

		removeEvents();
		this.completed = true;
		if(onComplete != null)
			onComplete();
	}

	function onCancelFn(_)
	{
		removeEvents();
		completed = true;

		if (onCancel != null)
			onCancel();
	}

	function onErrorFn(_)
	{
		removeEvents();
		this.completed = true;
		if(onError != null) onError();
	}

	function _startUp(onComplete:Void->Void, onCancel:Void->Void, onError:Void->Void)
	{
		this.onComplete = onComplete;
		this.onCancel = onCancel;
		this.onError = onError;
		this.completed = false;

		this.data = null;
		this.path = null;
	}

	override function destroy()
	{
		removeEvents();
		_fileRef = null;
		_currentEvent = null;
		onComplete = null;
		onCancel = null;
		onError = null;
		data = null;
		path = null;
		completed = true;
		super.destroy();
	}

	function removeEvents()
	{
		if (_currentEvent == null) return;

		_fileRef.removeEventListener(Event.SELECT, _currentEvent);
		_fileRef.removeEventListener(Event.COMPLETE, _currentEvent);

		_currentEvent = null;
	}

	function onFileSelected(_):Void
	{
		removeEvents();

		_currentEvent = onLoadComplete;
		_fileRef.addEventListener(Event.COMPLETE, _currentEvent);
		_fileRef.load();
	}
}

//Only way I could find to keep the path after saving a file
class FileReferenceCustom extends FileReference
{
	@:allow(states.editors.content.FileDialogHandler)
	var _trackSavedPath:String;
	override function saveFileDialog_onSelect(path:String):Void
	{
		_trackSavedPath = path;
		super.saveFileDialog_onSelect(path);
	}

	public function browseEx(browseType:FileDialogType = OPEN, ?defaultName:String, ?title:String = null, ?typeFilter:Array<FileFilter> = null):Bool
	{
		__data = null;
		__path = null;

		#if desktop
		var limeFilters:Array<lime.ui.FileDialogFilter> = null;

		if (typeFilter != null)
		{
			limeFilters = [];

			for (type in typeFilter)
			{
				limeFilters.push(new lime.ui.FileDialogFilter(
					type.description,
					StringTools.replace(type.extension, "*.", "")
				));
			}
		}

		lime.ui.FileDialog.openFile(
			lime.app.Application.current.window,
			title,
			function(paths:Array<String>, activeFilter:lime.ui.FileDialogFilter):Void
			{
				if (paths != null && paths.length > 0)
					openFileDialog_onSelect(paths[0]);
				else
					openFileDialog_onCancel();
			},
			limeFilters,
			defaultName,
			false
		);

		return true;
		#else
		return super.browse(typeFilter);
		#end

		return false;
	}
}
