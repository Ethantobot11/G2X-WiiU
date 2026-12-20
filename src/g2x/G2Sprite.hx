package g2x;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDLUtil;
import sdl.SDL_Texture;
import g2x.G2;
import g2x.G2;
import g2x.G2Color;

/**
 * A textured or solid rectangle for citro on Wii U (SDL2/GX2 backend).
 */
class G2Sprite extends G2Object {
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

	public var texture(default, null):Pointer<SDL_Texture>;
	public var graphicPath(default, null):String = null;

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
		texture = null;
	}

	inline public function makeGraphic(Width:Float, Height:Float, Col:G2Color = 0xFFFFFFFF):G2Sprite {
		width = Width;
		height = Height;
		color = Col;
		texture = null;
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

	public function loadGraphic(file:String, ?frameWidth:Float = 0, ?frameHeight:Float = 0):Bool {
		graphicPath = file;
		texture = G2.caches.getTexture(file);
		if (texture == null) {
			trace("ERROR: Failed to load graphic: " + file);
			return false;
		}

		SDLUtil.queryTexture(texture);
		sheetWidth = SDLUtil.textureWidth();
		sheetHeight = SDLUtil.textureHeight();

		if (frameWidth > 0 && frameHeight > 0) {
			width = frameWidth;
			height = frameHeight;
			final framesPerRow = Std.int(sheetWidth / frameWidth);
			final framesPerCol = Std.int(sheetHeight / frameHeight);
			totalFrames = framesPerRow * framesPerCol;
			G2.caches.setMeta(file + "_frames", totalFrames);
		} else {
			width = sheetWidth;
			height = sheetHeight;
			totalFrames = 1;
		}

		setFrame(0);
		return true;
	}

	public function setFrame(frameIndex:Int):Void {
		if (frameIndex < 0 || frameIndex >= totalFrames) {
			return;
		}
		frame = frameIndex;
	}

	function set_frame(value:Int):Int {
		return value;
	}

	public function loadGraphicFromSprite(Sprite:G2Sprite):Bool {
		if (Sprite == null) return false;

		texture = Sprite.texture;
		graphicPath = Sprite.graphicPath;
		width = Sprite.width;
		height = Sprite.height;
		sheetWidth = Sprite.sheetWidth;
		sheetHeight = Sprite.sheetHeight;
		frame = Sprite.frame;
		totalFrames = Sprite.totalFrames;
		srcX = Sprite.srcX;
		srcY = Sprite.srcY;
		srcWidth = Sprite.srcWidth;
		srcHeight = Sprite.srcHeight;
		useSrcRect = Sprite.useSrcRect;
		flipX = Sprite.flipX;
		flipY = Sprite.flipY;
		return true;
	}

	/**
	 * Draws the sprite at the given position without touching x/y.
	 */
	public function drawRaw(drawX:Float, drawY:Float):Void {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return;

		final dw = width * Math.abs(scale.x);
		final dh = height * Math.abs(scale.y);
		final flip = (flipX ? 1 : 0) | (flipY ? 2 : 0);
		final tex = graphicPath != null ? G2.caches.getTexture(graphicPath, G2.onBottom()) : texture;

		if (tex == null) {
			G2.drawRect(drawX, drawY, dw, dh, cast color, alpha, angle);
			return;
		}

		final a = Std.int(Math.max(0, Math.min(1, alpha * (((color >> 24) & 0xFF) / 255.0))) * 255);
		SDL.setTextureColorMod(tex, (color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF);
		SDL.setTextureAlphaMod(tex, a);

		if (useSrcRect)
			G2.drawTexturePart(tex, Std.int(srcX), Std.int(srcY), Std.int(srcWidth), Std.int(srcHeight),
				drawX, drawY, dw, dh, angle, flip);
		else
			G2.drawTexturePart(tex, 0, 0, Std.int(sheetWidth), Std.int(sheetHeight),
				drawX, drawY, dw, dh, angle, flip);
	}

	override function update():Bool {
		if (isDestroyed || !visible || alpha <= 0) return false;
		if (scale == null) return false;
		super.update();
		drawRaw(x, y);
		return true;
	}

	override function destroy() {
		texture = null;
		super.destroy();
	}
}
