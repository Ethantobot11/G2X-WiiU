package g2x;

import g2x.G2;
import g2x.G2Color;
import g2x.G2;

using StringTools;

enum abstract Align(Int) {
	/**
	 * Sets the text's alignment to the left screen.
	 */
	var LEFT;

	/**
	 * Sets the text's alignment to the center screen.
	 */
	var CENTER;

	/**
	 * Sets the text's alignment to the right screen.
	 */
	var RIGHT;
}

enum abstract BorderStyle(Int) {
	/**
	 * Do not display any border to it.
	 */
	var NONE;

	/**
	 * Displays an outline around the text.
	 */
	var OUTLINE;

	/**
	 * Displays a shadow behind the text.
	 */
	var SHADOW;
}

/**
 * Bitmap text for citro on Wii U, rendered with the G2 built-in font.
 */
class G2Text extends G2Object {
	public var text:String = "";

	public var alignment:Align = LEFT;

	public var borderColor:G2Color = 0xFF000000;

	public var borderSize:Float = 1;

	public var borderStyle:BorderStyle = NONE;

	public function new(x:Float = 0, y:Float = 0, Text:String = "") {
		super();
		this.x = x;
		this.y = y;
		this.text = Text;
		updateDimensions();
	}

	function textWidth(value:String):Float
		return G2.textWidth(value, scale == null ? 1 : scale.x);

	function textHeight(value:String):Float {
		var lines = 1;
		if (value != null)
			for (i in 0...value.length)
				if (value.charCodeAt(i) == 10) lines++;
		return lines * 8 * (scale == null ? 1 : scale.y);
	}

	public function updateDimensions():Void {
		width = textWidth(text);
		height = textHeight(text);
	}

	static var OFFSETS:Array<Array<Float>> = [
		[-1.0, -1.0], [1.0, -1.0], [-1.0, 1.0], [1.0, 1.0],
		[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]
	];

	override function update():Bool {
		if (text == null || text.length == 0) return false;
		super.update();

		final sx = scale == null ? 1 : scale.x;
		final sy = scale == null ? 1 : scale.y;
		final tw = textWidth(text);

		// Align inside the text's own box: the box is what screenCenter and
		// friends position. (Centering on the screen here double-offsets.)
		var newX = x;
		switch (alignment) {
			case CENTER: newX += (width - tw) / 2;
			case RIGHT: newX += width - tw;
			default:
		}

		if (borderStyle != NONE && borderSize > 0) {
			final count = borderStyle == OUTLINE ? 8 : 1;
			for (i in 0...count) {
				final ox = OFFSETS[i][0] * borderSize;
				final oy = OFFSETS[i][1] * borderSize;
				G2.drawText(text, newX + ox, y + oy, cast borderColor, alpha, sx, sy);
			}
		}

		G2.drawText(text, newX, y, cast color, alpha, sx, sy);
		return true;
	}

	/**
	 * Kept for compatibility. Only the built-in G2 font exists on Wii U for
	 * now, so a custom font file cannot be loaded.
	 */
	public function loadFont(path:String):Bool {
		trace("G2Text.loadFont: custom fonts are not supported on Wii U yet (" + path + ")");
		return false;
	}

	inline public function setBorderStyle(color:G2Color = 0xFF000000, size:Float = 1, style:BorderStyle = OUTLINE):G2Text {
		borderColor = color;
		borderSize = size;
		borderStyle = style;
		return this;
	}

	override function destroy() {
		super.destroy();
	}
}
