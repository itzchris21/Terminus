/*
 * Wrapper for krw.m that patches vm_statistics64 sizing for older SDKs.
 *
 * iOS 27 expanded vm_statistics64 from 152 to 416 bytes. Older macOS SDKs
 * define the smaller struct. Clang modules prevent header-guard tricks, so
 * this wrapper includes system headers normally, then redefines the typedef
 * and count macros before pulling in the real krw.m.
 */

/* Pull in all system headers that krw.m uses — their module-cached
   definitions are now fixed in this translation unit. */
#import <CommonCrypto/CommonDigest.h>
#import <errno.h>
#import <fcntl.h>
#import <limits.h>
#import <mach/mach.h>
#import <mach/mach_host.h>
#import <mach/mach_time.h>
#import <sys/socket.h>
#import <sys/mman.h>
#import <sys/sysctl.h>
#import <sys/time.h>
#import <stdlib.h>
#import <string.h>
#import <unistd.h>

/* --- iOS 27 compat overrides ------------------------------------------- */

/* Replace the 152-byte typedef with a 416-byte buffer.
   Terminus uses host_statistics64() as a read/write oracle and casts the
   result to integer_t*, so the internal field names are irrelevant. */
typedef struct {
    integer_t _words[104]; /* 104 * 4 = 416 = 0x1a0 */
} krw_vm_statistics64_padded_t;

#define vm_statistics64_data_t krw_vm_statistics64_padded_t

#undef HOST_VM_INFO64_COUNT
#define HOST_VM_INFO64_COUNT ((mach_msg_type_number_t)0x68)

#undef HOST_EXTMOD_INFO64_COUNT
#define HOST_EXTMOD_INFO64_COUNT ((mach_msg_type_number_t)0x0c)

/* --- Pull in the real implementation ----------------------------------- */

#include "../sources/krw/krw.m"
