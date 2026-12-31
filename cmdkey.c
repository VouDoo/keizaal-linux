// Minimal cmdkey.exe: Wine has none, and the Keizaal launcher needs it to see
// whether Mod Organizer 2 is signed in to Nexus Mods. It never prints the key.
// Supports only: cmdkey /list:NAME and cmdkey /delete:NAME
//
// Build (needs clang, lld and wine):
//   clang --target=x86_64-windows-gnu -O1 -ffreestanding -fno-stack-protector \
//     -mno-stack-arg-probe -nostdlib -isystem /usr/include/wine/windows \
//     -isystem /usr/include/wine/msvcrt -fuse-ld=lld -Wl,--entry,start \
//     -Wl,--subsystem,console cmdkey.c -o cmdkey.exe \
//     -L/usr/lib/wine/x86_64-windows -lkernel32 -ladvapi32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <wincred.h>

static void print(const char *text) {
  DWORD written;
  WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), text, lstrlenA(text), &written, NULL);
}

// Returns the text after "option" in the command line, without quotes or spaces
static BOOL read_option(const char *option, char *name, int size) {
  const char *p = GetCommandLineA();
  int length = lstrlenA(option), i = 0;
  while (*p && CompareStringA(LOCALE_INVARIANT, NORM_IGNORECASE, p, length, option, length) != CSTR_EQUAL) p++;
  if (!*p) return FALSE;
  for (p += length; *p && *p != '"' && *p != ' ' && i < size - 1; p++) name[i++] = *p;
  name[i] = 0;
  return i > 0;
}

void start(void) {
  char name[256];
  if (read_option("/list:", name, sizeof(name))) {
    CREDENTIALA *credential;
    print("\r\nCurrently stored credentials for ");
    print(name);
    print(":\r\n\r\n");
    if (CredReadA(name, CRED_TYPE_GENERIC, 0, &credential)) {
      CredFree(credential);
      print("    Target: ");
      print(name);
      print("\r\n    Type: Generic\r\n");
    } else {
      print("* NONE *\r\n");
    }
    ExitProcess(0);
  }
  if (read_option("/delete:", name, sizeof(name)))
    ExitProcess(CredDeleteA(name, CRED_TYPE_GENERIC, 0) ? 0 : 1);
  print("Unsupported option\r\n");
  ExitProcess(1);
}
