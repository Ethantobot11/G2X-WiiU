package citro.object;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDLUtil;
import sdl.SDL_Texture;
import g2x.G2;
import citro.CitroG;
import citro.backend.CitroColor;

/**
 * A textured or solid rectangle for citro on Wii U (SDL2/GX2 backend).
 */
class CitroSprite extends CitroObject {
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

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
		texture = null;
	}

	inline public function makeGraphic(Width:Float, Height:Float, Col:CitroColor = 0xFFFFFFFF):CitroSprite {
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
		texture = CitroG.caches.getTexture(file);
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
			CitroG.caches.setMeta(file + "_frames", totalFrames);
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

	public function loadGraphicFromSprite(Sprite:CitroSprite):Bool {
		if (Sprite == null) return false;

		texture = Sprite.texture;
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

		if (texture == null) {
			G2.drawRect(drawX, drawY, dw, dh, cast color, alpha, angle);
			return;
		}

		final a = Std.int(Math.max(0, Math.min(1, alpha * (((color >> 24) & 0xFF) / 255.0))) * 255);
		SDL.setTextureColorMod(texture, (color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF);
		SDL.setTextureAlphaMod(texture, a);

		if (useSrcRect)
			G2.drawTexturePart(texture, Std.int(srcX), Std.int(srcY), Std.int(srcWidth), Std.int(srcHeight),
				drawX, drawY, dw, dh, angle, flip);
		else
			G2.drawTexturePart(texture, 0, 0, Std.int(sheetWidth), Std.int(sheetHeight),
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
