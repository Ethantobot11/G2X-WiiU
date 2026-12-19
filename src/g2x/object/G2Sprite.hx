package g2x.object;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDL_Texture;
import sdl.SDLUtil;
import g2x.G2;
import g2x.G2Color;
import g2x.math.G2Math;

/**
   A textured or solid rectangle - the Wii U port of `citro.object.CitroSprite`.
**/
@:headerInclude("sdl/SDLUtil.h")
class G2Sprite extends G2Object {
	public var texture(get, never):Pointer<SDL_Texture>;

	var mTexture:Pointer<SDL_Texture>;

	public var srcX:Float = 0;
	public var srcY:Float = 0;
	public var srcWidth:Float = 0;
	public var srcHeight:Float = 0;
	public var useSrcRect:Bool = false;

	public var frame(default, set):Int = 0;
	public var totalFrames(default, null):Int = 0;
	public var sheetWidth:Float = 0;
	public var sheetHeight:Float = 0;

	public var flipX:Bool = false;
	public var flipY:Bool = false;

	var frameWidth:Float = 0;
	var frameHeight:Float = 0;

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
		mTexture = null;
	}

	function get_texture():Pointer<SDL_Texture> return mTexture;

	/** Turns this sprite into a plain colored rectangle. */
	public function makeGraphic(w:Float, h:Float, ?col:G2Color = 0xFFFFFFFF):G2Sprite {
		width = w;
		height = h;
		color = col;
		mTexture = null;
		return this;
	}

	public function setSourceRect(x:Float, y:Float, w:Float, h:Float):Bool {
		srcX = x;
		srcY = y;
		srcWidth = w;
		srcHeight = h;
		useSrcRect = true;
		width = w;
		height = h;
		return true;
	}

	public function loadGraphic(file:String, ?fw:Float = 0, ?fh:Float = 0):Bool {
		mTexture = G2.caches.getTexture(file);
		if (mTexture == null) {
			trace("G2Sprite: failed to load " + file);
			return false;
		}

		SDLUtil.queryTexture(mTexture);
		sheetWidth = SDLUtil.textureWidth();
		sheetHeight = SDLUtil.textureHeight();

		if (fw > 0 && fh > 0) {
			frameWidth = fw;
			frameHeight = fh;
			width = fw;
			height = fh;
			final perRow = Std.int(sheetWidth / fw);
			final perCol = Std.int(sheetHeight / fh);
			totalFrames = perRow * perCol;
		} else {
			frameWidth = sheetWidth;
			frameHeight = sheetHeight;
			totalFrames = 1;
			width = sheetWidth;
			height = sheetHeight;
		}

		setFrame(0);
		return true;
	}

	public function loadGraphicFromSprite(other:G2Sprite):Bool {
		if (other == null) return false;
		mTexture = other.mTexture;
		width = other.width;
		height = other.height;
		sheetWidth = other.sheetWidth;
		sheetHeight = other.sheetHeight;
		frameWidth = other.frameWidth;
		frameHeight = other.frameHeight;
		totalFrames = other.totalFrames;
		frame = other.frame;
		srcX = other.srcX;
		srcY = other.srcY;
		srcWidth = other.srcWidth;
		srcHeight = other.srcHeight;
		useSrcRect = other.useSrcRect;
		flipX = other.flipX;
		flipY = other.flipY;
		return true;
	}

	public function setFrame(frameIndex:Int):Void {
		if (totalFrames <= 0 || frameIndex < 0 || frameIndex >= totalFrames) return;
		frame = frameIndex;
	}

	function set_frame(value:Int):Int {
		if (frameWidth > 0 && frameHeight > 0 && totalFrames > 0) {
			final perRow = Std.int(sheetWidth / frameWidth);
			if (perRow > 0) {
				srcX = (value % perRow) * frameWidth;
				srcY = Std.int(value / perRow) * frameHeight;
				srcWidth = frameWidth;
				srcHeight = frameHeight;
			}
		}
		return value;
	}

	/** Draws this sprite at the given position without changing x/y. */
	public function drawRaw(drawX:Float, drawY:Float):Void {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return;
		final flip = (flipX ? 1 : 0) | (flipY ? 2 : 0);
		final dw = width * Math.abs(scale.x);
		final dh = height * Math.abs(scale.y);

		if (mTexture == null) {
			G2.drawRect(drawX, drawY, dw, dh, color, alpha, angle);
			return;
		}

		final a = Std.int(G2Math.clamp(alpha * (color.alpha / 255.0), 0, 1) * 255);
		SDL.setTextureColorMod(mTexture, color.red, color.green, color.blue);
		SDL.setTextureAlphaMod(mTexture, a);

		if (useSrcRect)
			G2.drawTexturePart(mTexture, Std.int(srcX), Std.int(srcY), Std.int(srcWidth), Std.int(srcHeight),
				drawX, drawY, dw, dh, angle, flip);
		else
			G2.drawTexturePart(mTexture, 0, 0, Std.int(sheetWidth), Std.int(sheetHeight),
				drawX, drawY, dw, dh, angle, flip);
	}

	override function update():Bool {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return false;
		super.update();
		drawRaw(x, y);
		return true;
	}

	override function destroy():Void {
		super.destroy();
	}
}
