package citro.c2d;

/**
 * Renderer statistics for citro on Wii U.
 */
class CitroProcessor {

	public static var bufferUsage(get, null):Float;
	static function get_bufferUsage():Float
		return 0.0;

	public static var drawTime(get, null):Float;
	static function get_drawTime():Float
		return g2x.G2.deltaTime;

	public static var processingTime(get, null):Float;
	static function get_processingTime():Float
		return 0.0;
}
