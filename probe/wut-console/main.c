/*
 * G2X Wii U console probe - pure wut, no hxcpp, no SDL.
 *
 * Prints its progress on the TV with WHBLogConsole so we can see exactly
 * how far the native side gets. Press HOME to exit (ProcUI handles it).
 */
#include <stdio.h>
#include <string.h>

#include <whb/proc.h>
#include <whb/gfx.h>
#include <whb/log.h>
#include <whb/log_console.h>

int main(int argc, char **argv)
{
   WHBProcInit();
   WHBGfxInit();
   WHBLogConsoleInit();

   WHBLogPrint("G2X wut console probe");
   WHBLogPrint("WHBProcInit  OK");
   WHBLogPrint("WHBGfxInit   OK");
   WHBLogPrint("ConsoleInit  OK");
   WHBLogPrint("Press HOME to exit.");
   WHBLogConsoleDraw();

   int frames = 0;
   while (WHBProcIsRunning())
   {
      if (frames % 120 == 0)
      {
         WHBLogPrintf("running... frame %d", frames);
         WHBLogConsoleDraw();
      }
      frames++;
   }

   WHBLogPrint("WHBProcIsRunning = false, shutting down");
   WHBLogConsoleDraw();

   WHBLogConsoleFree();
   WHBGfxShutdown();
   WHBProcShutdown();
   return 0;
}
