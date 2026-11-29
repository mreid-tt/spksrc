#define _GNU_SOURCE

#include <sys/syscall.h>
#include <unistd.h>

#ifndef SYS_memfd_create
# if defined(__x86_64__)
#  define SYS_memfd_create 319
# elif defined(__aarch64__)
#  define SYS_memfd_create 279
# elif defined(__arm__)
#  define SYS_memfd_create 385
# elif defined(__i386__)
#  define SYS_memfd_create 356
# else
#  error "SYS_memfd_create is not defined for this architecture"
# endif
#endif

int memfd_create(const char *name, unsigned int flags)
{
    return syscall(SYS_memfd_create, name, flags);
}
