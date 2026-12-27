#ifndef COMPAT_VM_STATISTICS_H
#define COMPAT_VM_STATISTICS_H

/*
 * iOS 27 expanded vm_statistics64 from 152 bytes (38 ints) to 416 bytes
 * (104 ints). Older macOS SDKs ship the smaller struct. This header
 * provides the iOS 27 layout so Terminus compiles on older Macs via Theos.
 *
 * Force-included before all other headers via -include in the Makefile.
 * Blocks the system vm_statistics.h with its include guard and defines
 * the expanded struct. HOST_VM_INFO64_COUNT in host_info.h is computed
 * from sizeof(vm_statistics64), so it picks up the right value (0x68).
 */

#include <stdint.h>
#include <mach/machine/vm_types.h>

/* Block the system vm_statistics.h from redefining the struct */
#define _MACH_VM_STATISTICS_H_

/*
 * iOS 27 vm_statistics64 — 416 bytes (0x1a0).
 * Fields beyond the original set are opaque to Terminus — it uses
 * host_statistics64 as a read/write oracle, not for actual values.
 */
struct vm_statistics64 {
    natural_t       free_count;
    natural_t       active_count;
    natural_t       inactive_count;
    natural_t       wire_count;
    uint64_t        zero_fill_count;
    uint64_t        reactivations;
    uint64_t        pageins;
    uint64_t        pageouts;
    uint64_t        faults;
    uint64_t        cow_faults;
    uint64_t        lookups;
    uint64_t        hits;
    uint64_t        purges;
    natural_t       purgeable_count;
    natural_t       speculative_count;
    uint64_t        decompressions;
    uint64_t        compressions;
    uint64_t        swapins;
    uint64_t        swapouts;
    natural_t       compressor_page_count;
    natural_t       throttled_count;
    natural_t       external_page_count;
    natural_t       internal_page_count;
    uint64_t        total_uncompressed_pages_in_compressor;
    /* iOS 27 extended counters (66 ints = 264 bytes) */
    integer_t       _extended[66];
};

typedef struct vm_statistics64  vm_statistics64_data_t;
typedef struct vm_statistics64 *vm_statistics64_t;

/*
 * Purgable/purgeable constants normally defined in vm_statistics.h.
 * Provide them here since we blocked that header.
 */
#define VM_PURGABLE_NONVOLATILE 0
#define VM_PURGABLE_VOLATILE    1
#define VM_PURGABLE_EMPTY       2
#define VM_PURGABLE_DENY        3

/* vm_purgable_t */
#ifndef VM_PURGABLE_STATE_MASK
#define VM_PURGABLE_STATE_MASK  3
#endif

/* VM flags that may be needed */
#ifndef VM_FLAGS_FIXED
#define VM_FLAGS_FIXED          0x0000
#define VM_FLAGS_ANYWHERE       0x0001
#define VM_FLAGS_PURGABLE       0x0002
#define VM_FLAGS_NO_PAGER       0x0008
#define VM_FLAGS_OVERWRITE      0x4000
#endif

/* vm_statistics (32-bit version) — may be needed by other headers */
struct vm_statistics {
    natural_t       free_count;
    natural_t       active_count;
    natural_t       inactive_count;
    natural_t       wire_count;
    natural_t       zero_fill_count;
    natural_t       reactivations;
    natural_t       pageins;
    natural_t       pageouts;
    natural_t       faults;
    natural_t       cow_faults;
    natural_t       lookups;
    natural_t       hits;
    natural_t       purgeable_count;
    natural_t       purges;
    natural_t       speculative_count;
};

typedef struct vm_statistics  vm_statistics_data_t;
typedef struct vm_statistics *vm_statistics_t;

#define HOST_VM_INFO_COUNT ((mach_msg_type_number_t)(sizeof(vm_statistics_data_t)/sizeof(integer_t)))

/* vm_extmod_statistics for HOST_EXTMOD_INFO64 */
struct vm_extmod_statistics {
    int64_t task_for_pid_count;
    int64_t task_for_pid_caller_count;
    int64_t thread_creation_count;
    int64_t thread_creation_caller_count;
};

typedef struct vm_extmod_statistics vm_extmod_statistics_data_t;

#endif /* COMPAT_VM_STATISTICS_H */
