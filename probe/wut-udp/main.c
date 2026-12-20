/*
 * G2X Wii U UDP console probe - pure wut, no hxcpp, no SDL.
 *
 * Every step is broadcast on UDP 4405 (255.255.255.255) so the PC sees
 * exactly how far the native side gets even if the screen stays black.
 * Run tools/udp-log.ps1 on the PC before launching this.
 *
 * Note: the wut console uses OSScreen, which must NOT be mixed with
 * WHBGfxInit/GX2 - that combination hangs in WHBLogConsoleInit.
 *
 * The pthread tests replicate the primitives hxcpp's static constructors
 * use (TLS keys and recursive mutexes), in a pure wut app.
 */
#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>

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

   pthread_key_t key;
   int rc = pthread_key_create(&key, NULL);
   WHBLogPrintf("ProbeU: pthread_key_create -> %d", rc);

   pthread_mutexattr_t mta;
   rc = pthread_mutexattr_init(&mta);
   WHBLogPrintf("ProbeU: pthread_mutexattr_init -> %d", rc);
   rc = pthread_mutexattr_settype(&mta, PTHREAD_MUTEX_RECURSIVE);
   WHBLogPrintf("ProbeU: pthread_mutexattr_settype -> %d", rc);
   pthread_mutex_t *m = (pthread_mutex_t *)malloc(sizeof(pthread_mutex_t));
   rc = pthread_mutex_init(m, &mta);
   WHBLogPrintf("ProbeU: pthread_mutex_init -> %d", rc);
   rc = pthread_mutex_lock(m);
   WHBLogPrintf("ProbeU: pthread_mutex_lock -> %d", rc);
   rc = pthread_mutex_unlock(m);
   WHBLogPrintf("ProbeU: pthread_mutex_unlock -> %d", rc);

   void *p = malloc(8 * 1024 * 1024);
   WHBLogPrintf("ProbeU: malloc 8MB -> %p", p);

   pthread_cond_t *c = (pthread_cond_t *)malloc(sizeof(pthread_cond_t));
   rc = pthread_cond_init(c, NULL);
   WHBLogPrintf("ProbeU: pthread_cond_init -> %d", rc);
   rc = pthread_cond_signal(c);
   WHBLogPrintf("ProbeU: pthread_cond_signal -> %d", rc);
   struct timespec ts;
   clock_gettime(CLOCK_REALTIME, &ts);
   ts.tv_sec += 1;
   pthread_mutex_lock(m);
   rc = pthread_cond_timedwait(c, m, &ts);
   WHBLogPrintf("ProbeU: pthread_cond_timedwait -> %d", rc);
   pthread_mutex_unlock(m);

   WHBLogConsoleDraw();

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
