package hxvlc.openfl;

#if (openfl && (cpp || html5))
import lime.utils.UInt8Array;
#if html5
import js.html.VideoElement;
#end
import openfl.display3D.Context3D;
import openfl.display3D.textures.TextureBase;

/**
 * Compatibility implementation for hxvlc's render texture.
 * This file is placed in the late source-haxelib-patches classpath to shadow hxvlc 2.3.5.
 *
 * hxvlc 2.3.5 calls __getFramebuffer on the OpenFL fork, but the pinned
 * FunkinCrew OpenFL revision exposes __getGLFramebuffer instead.
 * This project-local type keeps the hxvlc API while using that method.
 */
@:access(openfl.display3D.Context3D)
@:access(openfl.display3D.textures.TextureBase)
@:nullSafety(Off)
class Texture extends TextureBase
{
	@:noCompletion
	private var __frameSize:Int = 0;

	public function new(context:Context3D, width:Int, height:Int):Void
	{
		super(context);

		__width = width;
		__height = height;

		#if (lime_opengl || lime_opengles || lime_webgl)
		__textureTarget = __context.gl.TEXTURE_2D;
		#end

		__frameSize = width * height * 4;

		#if (lime_opengl || lime_opengles || lime_webgl)
		__context.__bindGLTexture2D(__textureID);
		__context.gl.texImage2D(
			__textureTarget,
			0,
			__internalFormat,
			__width,
			__height,
			0,
			__format,
			__context.gl.UNSIGNED_BYTE,
			new UInt8Array(__frameSize)
		);
		__context.__bindGLTexture2D(null);

		// Use the framebuffer API present in this project's OpenFL fork.
		__getGLFramebuffer(false, 0, 0);
		#elseif lime_bgfx
		__textureID = __context.bgfx.createTexture2D(
			__width,
			__height,
			false,
			1,
			__internalFormat,
			__context.bgfx.TEXTURE_RT,
			null
		);
		#end
	}

	#if cpp
	public function uploadFromTypedArray(data:UInt8Array):Void
	{
		if (data == null || data.length != __frameSize)
			return;

		#if (lime_opengl || lime_opengles)
		__context.__bindGLTexture2D(__textureID);
		__context.gl.texSubImage2D(
			__textureTarget,
			0,
			0,
			0,
			__width,
			__height,
			__format,
			__context.gl.UNSIGNED_BYTE,
			data
		);
		__context.__bindGLTexture2D(null);
		#elseif lime_bgfx
		__context.bgfx.updateTexture2D(
			__textureID,
			0,
			0,
			0,
			0,
			__width,
			__height,
			__context.bgfx.copy(data)
		);
		#end
	}
	#end

	#if html5
	public function uploadFromVideoElement(video:VideoElement):Void
	{
		if (video.readyState < 2 || video.videoWidth != __width || video.videoHeight != __height)
			return;

		__context.__bindGLTexture2D(__textureID);
		js.Syntax.code(
			"{0}.texSubImage2D({1}, 0, 0, 0, {2}, {3}, {4})",
			__context.gl,
			__textureTarget,
			__format,
			__context.gl.UNSIGNED_BYTE,
			video
		);
		__context.__bindGLTexture2D(null);
	}
	#end
}
#end
