package citro.c2d;

import citro.backend.CitroColor;
import g2x.G2;

/**
 * Primitive drawing helpers for citro on Wii U, implemented with G2.
 */
class CitroObjectDraw {

	public static function drawTriangle(arrayX:Array<Float>, arrayY:Array<Float>, arrayC:Array<CitroColor>):Bool {
		if (arrayX.length < 3 || arrayY.length < 3) return false;

		final color:CitroColor = arrayC.length > 0 ? arrayC[0] : 0xFFFFFFFF;
		final x0 = arrayX[0], y0 = arrayY[0];
		final x1 = arrayX[1], y1 = arrayY[1];
		final x2 = arrayX[2], y2 = arrayY[2];

		// Filled triangle via horizontal scanlines.
		final minY = Std.int(Math.min(y0, Math.min(y1, y2)));
		final maxY = Std.int(Math.max(y0, Math.max(y1, y2)));
		for (py in minY...(maxY + 1)) {
			var xs = [];
			if ((py >= y0 && py <= y1) || (py >= y1 && py <= y0))
				xs.push(x0 + (x1 - x0) * (py - y0) / (y1 - y0));
			if ((py >= y1 && py <= y2) || (py >= y2 && py <= y1))
				xs.push(x1 + (x2 - x1) * (py - y1) / (y2 - y1));
			if ((py >= y2 && py <= y0) || (py >= y0 && py <= y2))
				xs.push(x2 + (x0 - x2) * (py - y2) / (y0 - y2));
			if (xs.length >= 2) {
				xs.sort((a, b) -> a < b ? -1 : 1);
				G2.drawRect(xs[0], py, xs[xs.length - 1] - xs[0], 1, cast color);
			}
		}
		return true;
	}

	public static function drawLine(arrayX:Array<Float>, arrayY:Array<Float>, arrayC:Array<CitroColor>, thickness:Float = 4):Bool {
		if (arrayX.length < 2 || arrayY.length < 2) return false;
		final color:CitroColor = arrayC.length > 0 ? arrayC[0] : 0xFFFFFFFF;
		G2.drawLine(arrayX[0], arrayY[0], arrayX[1], arrayY[1], cast color);
		if (thickness > 1) {
			final half = thickness / 2;
			G2.drawLine(arrayX[0], arrayY[0] + half, arrayX[1], arrayY[1] + half, cast color);
			G2.drawLine(arrayX[0] + half, arrayY[0], arrayX[1] + half, arrayY[1], cast color);
		}
		return true;
	}

	public static function drawRect(x:Float, y:Float, w:Float, h:Float, color:Array<CitroColor>):Bool {
		if (color.length == 0) return false;
		G2.drawRect(x, y, w, h, cast color[0]);
		return true;
	}

	public static function drawCircle(x:Float, y:Float, radius:Float, color:Array<CitroColor>):Bool {
		if (color.length == 0) return false;
		final col:CitroColor = color[0];
		for (dy in -Std.int(radius)...Std.int(radius) + 1) {
			final span = Math.sqrt(radius * radius - dy * dy);
			G2.drawRect(x - span, y + dy, span * 2, 1, cast col);
		}
		return true;
	}

	public static function drawEllipse(x:Float, y:Float, w:Float, h:Float, color:Array<CitroColor>):Bool {
		if (color.length == 0 || w <= 0 || h <= 0) return false;
		final col:CitroColor = color[0];
		final rx = w / 2, ry = h / 2;
		final cx = x + rx, cy = y + ry;
		for (dy in -Std.int(ry)...Std.int(ry) + 1) {
			final span = rx * Math.sqrt(1 - (dy * dy) / (ry * ry));
			G2.drawRect(cx - span, cy + dy, span * 2, 1, cast col);
		}
		return true;
	}
}
