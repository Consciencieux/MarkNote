#include <cerrno>
#include <fcntl.h>
#include <limits.h>
#include <string.h>
#include "napi/native_api.h"

// ArkTS OpenMode.CREATE alone also opens existing files.
static napi_value CreateExclusive(napi_env env, napi_callback_info info)
{
    size_t argc = 1;
    napi_value arg;
    char path[PATH_MAX];
    size_t size = 0;
    if (napi_get_cb_info(env, info, &argc, &arg, nullptr, nullptr) != napi_ok || argc != 1 ||
        napi_get_value_string_utf8(env, arg, nullptr, 0, &size) != napi_ok || size >= sizeof(path) ||
        napi_get_value_string_utf8(env, arg, path, sizeof(path), &size) != napi_ok || strlen(path) != size) {
        napi_throw_type_error(env, nullptr, "Invalid document path");
        return nullptr;
    }
    int fd = open(path, O_RDWR | O_CREAT | O_EXCL | O_CLOEXEC, 0660);
    if (fd < 0 && errno != EEXIST) {
        napi_throw_error(env, nullptr, "Cannot create document");
        return nullptr;
    }
    napi_value result;
    napi_create_int32(env, fd, &result);
    return result;
}

static napi_value Init(napi_env env, napi_value exports)
{
    napi_property_descriptor prop = {"createExclusive", nullptr, CreateExclusive, nullptr, nullptr, nullptr, napi_default, nullptr};
    napi_define_properties(env, exports, 1, &prop);
    return exports;
}

static napi_module module = {1, 0, nullptr, Init, "document", nullptr, {nullptr}};
extern "C" __attribute__((constructor)) void RegisterDocument()
{
    napi_module_register(&module);
}
