#include <os/proc.h>
static inline size_t VitalsAvailableMemory(void) {
    return os_proc_available_memory();
}
