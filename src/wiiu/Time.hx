package wiiu;

import cpp.UInt64;

/** Native timing from coreinit. */
@:headerCode('
#include <coreinit/time.h>
#include <coreinit/thread.h>
')
class Time {
	/** Ticks (system time) since the Wii U clock epoch. */
	public static function now():UInt64
		return untyped __cpp__('OSGetTime()');

	/** Milliseconds since the Wii U clock epoch, with sub-millisecond precision. */
	public static function millis():Float
		return untyped __cpp__('(double)OSTicksToMilliseconds(OSGetTime())');

	/** Seconds since the Wii U clock epoch. */
	public static function seconds():Float
		return untyped __cpp__('(double)OSTicksToSeconds(OSGetTime())');

	/** Unix timestamp (seconds), the Wii U epoch is 2000-01-01. */
	public static function unixTime():Float
		return untyped __cpp__('(double)OSTicksToSeconds(OSGetTime()) + 946684800.0');

	/** Sleep for the given number of seconds. */
	public static function sleep(seconds:Float):Void
		untyped __cpp__('OSSleepTicks(OSSecondsToTicks({0}))', seconds);
}
