/*
 * G2X Wii U UDP console probe - pure wut, no hxcpp, no SDL.
 *
 * Every step is broadcast on UDP 4405 (255.255.255.255) so the PC sees
 * exactly how far the native side gets even if the screen stays black.
 * Run tools/udp-log.ps1 on the PC before launching this.
 *
 * Note: the wut console uses OSScreen, which must NOT be mixed with
 * WHBGfxInit/GX2 - that combination hangs in WHBLogConsoleInit.
 */
#include <whb/log.h>
#include <whb/log_udp.h>
#include <whb/proc.h>
#include <whb/log_console.h>

int main(int argc, char **argv)
{
   WHBLogUdpInit();
   WHBLogPrint("ProbeU: main entered");
   WHBProcInit();
   WHBLogPrint("ProbeU: WHBProcInit done");
   WHBLogConsoleInit();
   WHBLogPrint("ProbeU: WHBLogConsoleInit done");
   WHBLogConsoleDraw();
   WHBLogPrint("ProbeU: first draw done");

   while (WHBProcIsRunning())
   {
      WHBLogConsoleDraw();
   }

   WHBLogPrint("ProbeU: WHBProcIsRunning = false");
   WHBLogConsoleFree();
   WHBProcShutdown();
   WHBLogPrint("ProbeU: clean exit");
   return 0;
}
