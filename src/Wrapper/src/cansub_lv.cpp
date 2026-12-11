#include "cansub_lv.h"

/* CCS CANsub device calls belong in this library. LabVIEW loads the unversioned
   name (cansub_lv_wrapper.dll / libcansub_lv_wrapper.so). The installer points
   that name at the versioned file this build produces. */

extern "C" int32_t cansub_lv_version(void) {
    return CANSUB_LV_VERSION_PACKED;
}
