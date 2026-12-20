/**
   G2X Wii U hxcpp console probe - no SDL, no G2X framework.

   The hxcpp main() initializes wut's on-screen console before hx::Boot and
   prints a marker after every runtime stage. Whatever stays on the TV is the
   last stage that was reached:

     main: enter            -> the C++ entry is running
     main: hx::Boot done    -> hxcpp runtime booted
     main: __boot_all done  -> static initializers ran
     main: __hxcpp_main done-> the Haxe main() returned
     main: exit             -> clean shutdown
**/
class Main {
	static function main():Void {
		// Nothing here: the native markers in hxcpp's main() do the reporting.
	}
}
