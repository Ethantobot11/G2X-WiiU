package g2x;

/**
   Named buttons for the Wii U GamePad.
   Values match the native VPAD button masks.
**/
enum abstract G2Button(Int) from Int to Int {
	var A = 0x8000;
	var B = 0x4000;
	var X = 0x2000;
	var Y = 0x1000;
	var LEFT = 0x0800;
	var RIGHT = 0x0400;
	var UP = 0x0200;
	var DOWN = 0x0100;
	var ZL = 0x0080;
	var ZR = 0x0040;
	var L = 0x0020;
	var R = 0x0010;
	var PLUS = 0x0008;
	var MINUS = 0x0004;
	var HOME = 0x0002;
	var SYNC = 0x0001;
	var STICK_R = 0x00020000;
	var STICK_L = 0x00040000;
	var TV = 0x00010000;
}
