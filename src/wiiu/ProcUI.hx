package wiiu;

/**
   ProcUI is the Wii U application lifecycle API: it tells you when the app
   is in the foreground, when the HOME menu wants the foreground back, and
   when the app must exit.
**/
@:headerCode('
#include <proc_ui/procui.h>
#include <coreinit/foreground.h>

static void g2x_save_callback(void)
{
	OSSavesDone_ReadyToRelease();
}
')
class ProcUI {
	public static inline var STATUS_IN_FOREGROUND:Int = 0;
	public static inline var STATUS_IN_BACKGROUND:Int = 1;
	public static inline var STATUS_RELEASE_FOREGROUND:Int = 2;
	public static inline var STATUS_EXITING:Int = 3;

	public static function init():Void
		untyped __cpp__('ProcUIInit(g2x_save_callback)');

	public static function isRunning():Bool
		return untyped __cpp__('ProcUIIsRunning()') != 0;

	public static function processMessages(block:Bool):Int
		return untyped __cpp__('(int)ProcUIProcessMessages({0})', block);

	public static function drawDoneRelease():Void
		untyped __cpp__('ProcUIDrawDoneRelease()');

	public static function inForeground():Bool
		return untyped __cpp__('ProcUIInForeground()') != 0;

	public static function inShutdown():Bool
		return untyped __cpp__('ProcUIInShutdown()') != 0;

	public static function shutdown():Void
		untyped __cpp__('ProcUIShutdown()');
}
