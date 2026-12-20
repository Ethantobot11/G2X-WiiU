package g2x.object;

import g2x.G2;
import g2x.G2Color;
import g2x.math.G2Math;

enum abstract G2Align(Int) {
	var LEFT;
	var CENTER;
	var RIGHT;
}

/**
   Bitmap text object using the built-in 8x8 font.
**/
class G2Text extends G2Object {
	public var text:String = "";
	public var alignment:G2Align = LEFT;
	public var textScale:Float = 1;

	public function new(x:Float = 0, y:Float = 0, text:String = "") {
		super();
		this.x = x;
		this.y = y;
		this.text = text;
		updateDimensions();
	}

	inline public function setText(value:String):G2Text {
		text = value;
		updateDimensions();
		return this;
	}

	public function updateDimensions():Void {
		width = G2.textWidth(text, textScale);
		var lines = 1;
		if (text != null)
			for (i in 0...text.length)
				if (text.charCodeAt(i) == 10) lines++;
		height = lines * 8 * textScale;
	}

	override function update():Bool {
		if (text == null || text.length == 0 || !super.update()) return false;
		var drawX = x;
		switch (alignment) {
			case CENTER: drawX += (G2.width - width) / 2;
			case RIGHT: drawX += G2.width - width;
			default:
		}
		G2.drawText(text, drawX, y, color, alpha, textScale * scale.x, textScale * scale.y);
		return true;
	}
}
