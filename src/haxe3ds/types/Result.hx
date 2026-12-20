package haxe3ds.types;

/**
   Result code, compatible with the 3DS `Result` abstract (Int based).
**/
enum abstract Result(Int) from Int to Int {
	public static inline var SUCCESS:Result = 0;

	public function isSuccess():Bool return this >= 0;
	public function isFail():Bool return this < 0;
	public function level():Int return (this >>> 27) & 0x1F;
	public function summary():Int return (this >>> 21) & 0x3F;
	public function module():Int return (this >>> 10) & 0xFF;
	public function description():Int return this & 0x3FF;

	public function toString():String
		return this == 0 ? "Success" : "Result code: 0x" + StringTools.hex(this, 8);
}
