#ifndef COMPAT_VM_STATISTICS_H
#define COMPAT_VM_STATISTICS_H

/*
 * iOS 27 expanded vm_statistics64 and related structs beyond what
 * older macOS SDKs provide. Rather than fighting Clang modules,
 * this header overrides the size macros and provides a padded buffer
 * type. Include AFTER system headers.
 */

#include <mach/mach.h>

/* Padded buffer matching iOS 27's 416-byte vm_statistics64 */
typedef struct {
    integer_t _words[104]; /* 104 * 4 = 416 = 0x1a0 */
} krw_vm_statistics64_padded_t;

/* Replace vm_statistics64_data_t with our padded version */
#define vm_statistics64_data_t krw_vm_statistics64_padded_t

/* Override counts to match iOS 27 kernel */
#undef HOST_VM_INFO64_COUNT
#define HOST_VM_INFO64_COUNT ((mach_msg_type_number_t)0x68)

#undef HOST_EXTMOD_INFO64_COUNT
#define HOST_EXTMOD_INFO64_COUNT ((mach_msg_type_number_t)0x0c)

#endif /* COMPAT_VM_STATISTICS_H */
