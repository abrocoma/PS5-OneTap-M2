/* setvram - set the GPU VRAM size m2loader uses for the USB-less M.2 start.
 * Writes /data/ps5-linux/vram.txt on the PS5 internal storage, the same file and
 * format as the VRAM setting in PS5 Linux Flasher. The size is fixed at build
 * time (-DVRAM_MB=...), because elfldr can't pass arguments. */
#include <errno.h>
#include <fcntl.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#if VRAM_MB < 256 || VRAM_MB > 12288
#error "VRAM_MB must be 256-12288"
#endif

#define DIR "/data/ps5-linux"
#define FILE_NEW DIR "/vram.txt.new"
#define FILE_OUT DIR "/vram.txt"

int sceKernelSendNotificationRequest(int, void *, size_t, int);

static int say(int ret, const char *fmt, ...) {
  struct { char head[45]; char message[3075]; } req = {0};
  va_list ap;
  va_start(ap, fmt);
  vsnprintf(req.message, sizeof(req.message), fmt, ap);
  va_end(ap);
  puts(req.message);
  sceKernelSendNotificationRequest(0, &req, sizeof(req), 0);
  return ret;
}

int main(void) {
  struct stat st;
  if (stat(DIR, &st) != 0)
    return say(1, "VRAM not set: run M.2 Setup in Linux Flasher first.");

  char line[32];
  int n = snprintf(line, sizeof(line), "0x%llx\n", VRAM_MB * 1024ULL * 1024ULL);
  /* write a new file and rename it, so a failure never leaves half a value */
  int fd = open(FILE_NEW, O_WRONLY | O_CREAT | O_TRUNC, 0644);
  if (fd < 0)
    return say(1, "VRAM not set: can't write to " DIR " (error %d).", errno);
  int ok = write(fd, line, (size_t)n) == n && fsync(fd) == 0;
  ok = close(fd) == 0 && ok;
  if (!ok || rename(FILE_NEW, FILE_OUT) != 0) {
    int e = errno;
    unlink(FILE_NEW);
    return say(1, "VRAM not set: write failed (error %d).", e);
  }
  return say(0, "Linux VRAM: %d MB", VRAM_MB);
}
