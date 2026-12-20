/**
   G2X Wii U hxcpp UDP probe - no SDL, no G2X framework.

   hxcpp's main() broadcasts a marker on UDP 4405 before and after each
   runtime stage (and hx::Boot() logs its own steps). Run
   tools/udp-log.ps1 on the PC, then launch this:

     main: enter            -> the C++ entry is running
     Boot: stdlibs ... done -> see hx::Boot progress
     main: hx::Boot done    -> hxcpp runtime booted
     main: __boot_all done  -> static initializers ran
     main: __hxcpp_main done-> the Haxe main() returned
     main: exit             -> clean shutdown

   The last line received is the last stage reached.
**/
class Main {
	static function main():Void {
		// Nothing here: the native markers in hxcpp's main() do the reporting.
	}
}
