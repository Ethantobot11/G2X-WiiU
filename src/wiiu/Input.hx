package wiiu;

/**
   Native Wii U input: the GamePad (VPAD) and Wii Remote / Classic / Pro
   Controllers (KPAD).

   All struct handling happens in C++ so Haxe only sees ints and floats.
**/
@:headerCode('
#include <vpad/input.h>
#include <padscore/kpad.h>
#include <padscore/wpad.h>

static VPADStatus g2x_vpad_status;
static VPADReadError g2x_vpad_error;
static VPADTouchData g2x_tp_calibrated;
static KPADStatus g2x_kpad_status[4][16];
static int32_t g2x_kpad_count[4];

static void g2x_input_init()
{
	VPADInit();
	WPADInit();
	KPADInit();
}

static void g2x_input_update()
{
	g2x_vpad_error = VPAD_READ_SUCCESS;
	g2x_vpad_status = {};
	VPADRead(VPAD_CHAN_0, &g2x_vpad_status, 1, &g2x_vpad_error);
	// tpNormal is raw panel data (uncalibrated); this converts it to
	// GamePad screen coordinates.
	g2x_tp_calibrated = {};
	VPADGetTPCalibratedPoint(VPAD_CHAN_0, &g2x_tp_calibrated, &g2x_vpad_status.tpNormal);
	for (int ch = 0; ch < 4; ch++)
		g2x_kpad_count[ch] = (int32_t)KPADRead((WPADChan)ch, g2x_kpad_status[ch], 16);
}

static void g2x_input_shutdown()
{
	KPADShutdown();
	WPADShutdown();
}

static KPADStatus *g2x_kpad_latest(int ch)
{
	if (ch < 0 || ch > 3) return 0;
	for (int i = 0; i < g2x_kpad_count[ch]; i++)
		if (g2x_kpad_status[ch][i].error == 0)
			return &g2x_kpad_status[ch][i];
	return 0;
}

static uint32_t g2x_vpad_hold()     { return g2x_vpad_status.hold; }
static uint32_t g2x_vpad_trigger()  { return g2x_vpad_status.trigger; }
static uint32_t g2x_vpad_release()  { return g2x_vpad_status.release; }
static float    g2x_vpad_left_x()   { return g2x_vpad_status.leftStick.x; }
static float    g2x_vpad_left_y()   { return g2x_vpad_status.leftStick.y; }
static float    g2x_vpad_right_x()  { return g2x_vpad_status.rightStick.x; }
static float    g2x_vpad_right_y()  { return g2x_vpad_status.rightStick.y; }
static int      g2x_vpad_touched()  { return g2x_tp_calibrated.touched != 0; }
static int      g2x_vpad_touch_x()  { return g2x_tp_calibrated.x; }
static int      g2x_vpad_touch_y()  { return g2x_tp_calibrated.y; }
static int      g2x_vpad_raw_x()    { return g2x_vpad_status.tpNormal.x; }
static int      g2x_vpad_raw_y()    { return g2x_vpad_status.tpNormal.y; }
static int      g2x_vpad_battery()  { return g2x_vpad_status.battery; }

static uint32_t g2x_kpad_hold(int ch)    { KPADStatus *s = g2x_kpad_latest(ch); return s ? s->hold : 0; }
static uint32_t g2x_kpad_trigger(int ch) { KPADStatus *s = g2x_kpad_latest(ch); return s ? s->trigger : 0; }
static uint32_t g2x_kpad_release(int ch) { KPADStatus *s = g2x_kpad_latest(ch); return s ? s->release : 0; }
static int      g2x_kpad_connected(int ch) { return g2x_kpad_latest(ch) != 0; }
static int      g2x_kpad_format(int ch)  { KPADStatus *s = g2x_kpad_latest(ch); return s ? s->format : -1; }
static int      g2x_kpad_ext(int ch)     { KPADStatus *s = g2x_kpad_latest(ch); return s ? s->extensionType : 0; }

static float g2x_kpad_stick_x(int ch)
{
	KPADStatus *s = g2x_kpad_latest(ch);
	if (!s) return 0;
	if (s->extensionType == WPAD_EXT_NUNCHUK) return s->nunchuk.stick.x;
	if (s->extensionType == WPAD_EXT_CLASSIC) return s->classic.leftStick.x;
	if (s->extensionType == WPAD_EXT_PRO_CONTROLLER) return s->pro.leftStick.x;
	return 0;
}

static float g2x_kpad_stick_y(int ch)
{
	KPADStatus *s = g2x_kpad_latest(ch);
	if (!s) return 0;
	if (s->extensionType == WPAD_EXT_NUNCHUK) return s->nunchuk.stick.y;
	if (s->extensionType == WPAD_EXT_CLASSIC) return s->classic.leftStick.y;
	if (s->extensionType == WPAD_EXT_PRO_CONTROLLER) return s->pro.leftStick.y;
	return 0;
}

static float g2x_kpad_pro_right_x(int ch)
{
	KPADStatus *s = g2x_kpad_latest(ch);
	if (!s) return 0;
	if (s->extensionType == WPAD_EXT_CLASSIC) return s->classic.rightStick.x;
	if (s->extensionType == WPAD_EXT_PRO_CONTROLLER) return s->pro.rightStick.x;
	return 0;
}

static float g2x_kpad_pro_right_y(int ch)
{
	KPADStatus *s = g2x_kpad_latest(ch);
	if (!s) return 0;
	if (s->extensionType == WPAD_EXT_CLASSIC) return s->classic.rightStick.y;
	if (s->extensionType == WPAD_EXT_PRO_CONTROLLER) return s->pro.rightStick.y;
	return 0;
}
')
class Input {
	// GamePad buttons (VPADButtons)
	public static inline var GP_A:Int = 0x8000;
	public static inline var GP_B:Int = 0x4000;
	public static inline var GP_X:Int = 0x2000;
	public static inline var GP_Y:Int = 0x1000;
	public static inline var GP_LEFT:Int = 0x0800;
	public static inline var GP_RIGHT:Int = 0x0400;
	public static inline var GP_UP:Int = 0x0200;
	public static inline var GP_DOWN:Int = 0x0100;
	public static inline var GP_ZL:Int = 0x0080;
	public static inline var GP_ZR:Int = 0x0040;
	public static inline var GP_L:Int = 0x0020;
	public static inline var GP_R:Int = 0x0010;
	public static inline var GP_PLUS:Int = 0x0008;
	public static inline var GP_MINUS:Int = 0x0004;
	public static inline var GP_HOME:Int = 0x0002;
	public static inline var GP_SYNC:Int = 0x0001;
	public static inline var GP_STICK_R:Int = 0x00020000;
	public static inline var GP_STICK_L:Int = 0x00040000;
	public static inline var GP_TV:Int = 0x00010000;

	public static function init():Void
		untyped __cpp__('g2x_input_init()');

	public static function update():Void
		untyped __cpp__('g2x_input_update()');

	public static function shutdown():Void
		untyped __cpp__('g2x_input_shutdown()');

	// ---- GamePad ----
	public static function gamepadHold():Int return untyped __cpp__('(int)g2x_vpad_hold()');
	public static function gamepadPressed():Int return untyped __cpp__('(int)g2x_vpad_trigger()');
	public static function gamepadReleased():Int return untyped __cpp__('(int)g2x_vpad_release()');
	public static function leftStickX():Float return untyped __cpp__('g2x_vpad_left_x()');
	public static function leftStickY():Float return untyped __cpp__('g2x_vpad_left_y()');
	public static function rightStickX():Float return untyped __cpp__('g2x_vpad_right_x()');
	public static function rightStickY():Float return untyped __cpp__('g2x_vpad_right_y()');
	public static function touchPressed():Bool return untyped __cpp__('g2x_vpad_touched()') != 0;
	public static function touchX():Int return untyped __cpp__('g2x_vpad_touch_x()');
	public static function touchY():Int return untyped __cpp__('g2x_vpad_touch_y()');
	public static function rawTouchX():Int return untyped __cpp__('g2x_vpad_raw_x()');
	public static function rawTouchY():Int return untyped __cpp__('g2x_vpad_raw_y()');
	public static function gamepadBattery():Int return untyped __cpp__('g2x_vpad_battery()');

	// ---- Wii Remote / Classic / Pro (channel 0-3) ----
	public static function remoteHold(ch:Int = 0):Int return untyped __cpp__('(int)g2x_kpad_hold({0})', ch);
	public static function remotePressed(ch:Int = 0):Int return untyped __cpp__('(int)g2x_kpad_trigger({0})', ch);
	public static function remoteReleased(ch:Int = 0):Int return untyped __cpp__('(int)g2x_kpad_release({0})', ch);
	public static function remoteConnected(ch:Int = 0):Bool return untyped __cpp__('g2x_kpad_connected({0})', ch) != 0;
	public static function remoteFormat(ch:Int = 0):Int return untyped __cpp__('g2x_kpad_format({0})', ch);
	public static function remoteExtension(ch:Int = 0):Int return untyped __cpp__('g2x_kpad_ext({0})', ch);
	public static function remoteStickX(ch:Int = 0):Float return untyped __cpp__('g2x_kpad_stick_x({0})', ch);
	public static function remoteStickY(ch:Int = 0):Float return untyped __cpp__('g2x_kpad_stick_y({0})', ch);
	public static function remoteRightStickX(ch:Int = 0):Float return untyped __cpp__('g2x_kpad_pro_right_x({0})', ch);
	public static function remoteRightStickY(ch:Int = 0):Float return untyped __cpp__('g2x_kpad_pro_right_y({0})', ch);
}
