#include <jni.h>
#include <android/log.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <mpv/client.h>

#define LOG_TAG "KastlMpvJNI"
#define ALOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

static JavaVM *g_vm = NULL;

typedef int (*av_jni_set_java_vm_fn)(void *vm, void *log_ctx);

typedef struct {
    mpv_handle *ctx;
    jobject surface_ref;
    jobject wakeup_cb;
    jmethodID wakeup_mid;
    pthread_mutex_t lock;
} KastlMpvHolder;

static jclass g_event_class = NULL;
static jmethodID g_event_ctor = NULL;
static jclass g_string_class = NULL;
static jmethodID g_string_bytes_ctor = NULL;
static jstring g_utf8_name = NULL;

static JNIEnv *attach_current_thread(int *needs_detach) {
    *needs_detach = 0;
    if (g_vm == NULL) return NULL;
    JNIEnv *env = NULL;
    jint res = (*g_vm)->GetEnv(g_vm, (void **)&env, JNI_VERSION_1_6);
    if (res == JNI_OK) return env;
    if (res == JNI_EDETACHED) {
        if ((*g_vm)->AttachCurrentThread(g_vm, &env, NULL) == JNI_OK) {
            *needs_detach = 1;
            return env;
        }
    }
    return NULL;
}

static jstring safe_new_jstring(JNIEnv *env, const char *utf8) {
    if (utf8 == NULL) return NULL;
    size_t len = strlen(utf8);
    if (len == 0) return (*env)->NewStringUTF(env, "");

    if (g_string_class != NULL && g_string_bytes_ctor != NULL && g_utf8_name != NULL) {
        jbyteArray bytes = (*env)->NewByteArray(env, (jsize)len);
        if (bytes != NULL) {
            (*env)->SetByteArrayRegion(env, bytes, 0, (jsize)len, (const jbyte *)utf8);
            jstring result = (jstring)(*env)->NewObject(env, g_string_class, g_string_bytes_ctor, bytes, g_utf8_name);
            (*env)->DeleteLocalRef(env, bytes);
            if ((*env)->ExceptionCheck(env)) {
                (*env)->ExceptionClear(env);
            } else if (result != NULL) {
                return result;
            }
        }
    }
    return (*env)->NewStringUTF(env, "");
}

static void wakeup_trampoline(void *userdata) {
    KastlMpvHolder *holder = (KastlMpvHolder *)userdata;
    if (holder == NULL) return;

    int needs_detach = 0;
    JNIEnv *env = attach_current_thread(&needs_detach);
    if (env == NULL) return;

    pthread_mutex_lock(&holder->lock);
    jobject cb = holder->wakeup_cb != NULL ? (*env)->NewLocalRef(env, holder->wakeup_cb) : NULL;
    jmethodID mid = holder->wakeup_mid;
    pthread_mutex_unlock(&holder->lock);

    if (cb != NULL && mid != NULL) {
        (*env)->CallVoidMethod(env, cb, mid);
        if ((*env)->ExceptionCheck(env)) {
            (*env)->ExceptionClear(env);
        }
    }
    if (cb != NULL) {
        (*env)->DeleteLocalRef(env, cb);
    }
    if (needs_detach) {
        (*g_vm)->DetachCurrentThread(g_vm);
    }
}

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm, void *reserved) {
    (void)reserved;
    g_vm = vm;

    JNIEnv *env = NULL;
    if ((*vm)->GetEnv(vm, (void **)&env, JNI_VERSION_1_6) != JNI_OK) {
        return JNI_ERR;
    }

    jclass ev_cls = (*env)->FindClass(env, "at/kastl/tv/player/MpvNativeEvent");
    if (ev_cls != NULL) {
        g_event_class = (jclass)(*env)->NewGlobalRef(env, ev_cls);
        g_event_ctor = (*env)->GetMethodID(
            env,
            g_event_class,
            "<init>",
            "(IIJLjava/lang/String;IDJZLjava/lang/String;IILjava/lang/String;ILjava/lang/String;)V"
        );
        (*env)->DeleteLocalRef(env, ev_cls);
    }

    jclass str_cls = (*env)->FindClass(env, "java/lang/String");
    if (str_cls != NULL) {
        g_string_class = (jclass)(*env)->NewGlobalRef(env, str_cls);
        g_string_bytes_ctor = (*env)->GetMethodID(env, g_string_class, "<init>", "([BLjava/lang/String;)V");
        (*env)->DeleteLocalRef(env, str_cls);
    }

    jstring utf8_local = (*env)->NewStringUTF(env, "UTF-8");
    if (utf8_local != NULL) {
        g_utf8_name = (jstring)(*env)->NewGlobalRef(env, utf8_local);
        (*env)->DeleteLocalRef(env, utf8_local);
    }

    // Wire FFmpeg MediaCodec JNI VM pointer explicitly via libavcodec.so (RTLD_LOCAL safe on Android).
    dlerror();
    int used_noload = 0;
    void *avcodec_handle = dlopen("libavcodec.so", RTLD_NOLOAD | RTLD_NOW);
    if (avcodec_handle != NULL) {
        used_noload = 1;
    } else {
        avcodec_handle = dlopen("libavcodec.so", RTLD_NOW);
    }
    void *sym = avcodec_handle != NULL ? dlsym(avcodec_handle, "av_jni_set_java_vm") : NULL;
    if (sym == NULL) {
        sym = dlsym(RTLD_DEFAULT, "av_jni_set_java_vm");
    }
    if (sym != NULL) {
        av_jni_set_java_vm_fn set_vm = (av_jni_set_java_vm_fn)sym;
        int rc = set_vm(vm, NULL);
        if (rc < 0) {
            ALOGE("av_jni_set_java_vm returned error %d", rc);
        }
    } else {
        const char *err = dlerror();
        ALOGE("Failed to resolve av_jni_set_java_vm from libavcodec.so (%s); MediaCodec hwdec may fail.",
              err != NULL ? err : "unknown error");
    }
    if (avcodec_handle != NULL && used_noload) {
        dlclose(avcodec_handle);
    }

    return JNI_VERSION_1_6;
}

static KastlMpvHolder *from_handle(jlong handle) {
    return (KastlMpvHolder *)(intptr_t)handle;
}

JNIEXPORT jlong JNICALL
Java_at_kastl_tv_player_MpvNative_nativeCreate(JNIEnv *env, jobject thiz) {
    (void)env;
    (void)thiz;
    mpv_handle *ctx = mpv_create();
    if (ctx == NULL) return 0L;

    KastlMpvHolder *holder = (KastlMpvHolder *)calloc(1, sizeof(KastlMpvHolder));
    if (holder == NULL) {
        mpv_terminate_destroy(ctx);
        return 0L;
    }
    holder->ctx = ctx;
    pthread_mutex_init(&holder->lock, NULL);
    return (jlong)(intptr_t)holder;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeInitialize(JNIEnv *env, jobject thiz, jlong handle) {
    (void)env;
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL) return MPV_ERROR_INVALID_PARAMETER;
    return mpv_initialize(holder->ctx);
}

JNIEXPORT void JNICALL
Java_at_kastl_tv_player_MpvNative_nativeDestroy(JNIEnv *env, jobject thiz, jlong handle) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL) return;

    if (holder->ctx != NULL) {
        mpv_set_property_string(holder->ctx, "vo", "null");
        mpv_set_wakeup_callback(holder->ctx, NULL, NULL);
        mpv_terminate_destroy(holder->ctx);
        holder->ctx = NULL;
    }

    pthread_mutex_lock(&holder->lock);
    jobject old_surface = holder->surface_ref;
    jobject old_cb = holder->wakeup_cb;
    holder->surface_ref = NULL;
    holder->wakeup_cb = NULL;
    holder->wakeup_mid = NULL;
    pthread_mutex_unlock(&holder->lock);

    if (old_surface != NULL) (*env)->DeleteGlobalRef(env, old_surface);
    if (old_cb != NULL) (*env)->DeleteGlobalRef(env, old_cb);

    pthread_mutex_destroy(&holder->lock);
    free(holder);
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeAttachSurface(JNIEnv *env, jobject thiz, jlong handle, jobject surface) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL) return MPV_ERROR_INVALID_PARAMETER;

    if (surface == NULL) {
        mpv_set_property_string(holder->ctx, "vo", "null");
        int64_t wid = 0;
        int status = mpv_set_property(holder->ctx, "wid", MPV_FORMAT_INT64, &wid);

        pthread_mutex_lock(&holder->lock);
        jobject old_ref = holder->surface_ref;
        holder->surface_ref = NULL;
        pthread_mutex_unlock(&holder->lock);

        if (old_ref != NULL) {
            (*env)->DeleteGlobalRef(env, old_ref);
        }
        return status;
    }

    pthread_mutex_lock(&holder->lock);
    jobject existing_ref = holder->surface_ref;
    if (existing_ref != NULL && (*env)->IsSameObject(env, existing_ref, surface)) {
        pthread_mutex_unlock(&holder->lock);
        return MPV_ERROR_SUCCESS;
    }
    pthread_mutex_unlock(&holder->lock);

    if (existing_ref != NULL) {
        mpv_set_property_string(holder->ctx, "vo", "null");
    }

    jobject new_ref = (*env)->NewGlobalRef(env, surface);
    if (new_ref == NULL) {
        return MPV_ERROR_NOMEM;
    }
    int64_t wid = (int64_t)(intptr_t)new_ref;
    int status = mpv_set_property(holder->ctx, "wid", MPV_FORMAT_INT64, &wid);

    pthread_mutex_lock(&holder->lock);
    jobject old_ref = holder->surface_ref;
    if (status >= 0) {
        holder->surface_ref = new_ref;
    }
    pthread_mutex_unlock(&holder->lock);

    if (status < 0) {
        (*env)->DeleteGlobalRef(env, new_ref);
    } else if (old_ref != NULL) {
        (*env)->DeleteGlobalRef(env, old_ref);
    }
    return status;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetSurfaceSize(JNIEnv *env, jobject thiz, jlong handle, jint width, jint height) {
    (void)env;
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL) return MPV_ERROR_INVALID_PARAMETER;
    if (width <= 0 || height <= 0) return MPV_ERROR_INVALID_PARAMETER;

    char buf[64];
    snprintf(buf, sizeof(buf), "%dx%d", (int)width, (int)height);
    return mpv_set_property_string(holder->ctx, "android-surface-size", buf);
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetOptionString(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jstring value
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL || value == NULL) return MPV_ERROR_INVALID_PARAMETER;

    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    const char *c_val = (*env)->GetStringUTFChars(env, value, NULL);
    int res = (c_name && c_val) ? mpv_set_option_string(holder->ctx, c_name, c_val) : MPV_ERROR_NOMEM;
    if (c_name) (*env)->ReleaseStringUTFChars(env, name, c_name);
    if (c_val) (*env)->ReleaseStringUTFChars(env, value, c_val);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetPropertyString(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jstring value
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL || value == NULL) return MPV_ERROR_INVALID_PARAMETER;

    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    const char *c_val = (*env)->GetStringUTFChars(env, value, NULL);
    int res = (c_name && c_val) ? mpv_set_property_string(holder->ctx, c_name, c_val) : MPV_ERROR_NOMEM;
    if (c_name) (*env)->ReleaseStringUTFChars(env, name, c_name);
    if (c_val) (*env)->ReleaseStringUTFChars(env, value, c_val);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetPropertyStringAsync(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jstring value
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL || value == NULL) return MPV_ERROR_INVALID_PARAMETER;

    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    const char *c_val = (*env)->GetStringUTFChars(env, value, NULL);
    int res = MPV_ERROR_NOMEM;
    if (c_name && c_val) {
        char *tmp = (char *)c_val;
        res = mpv_set_property_async(holder->ctx, 0, c_name, MPV_FORMAT_STRING, &tmp);
    }
    if (c_name) (*env)->ReleaseStringUTFChars(env, name, c_name);
    if (c_val) (*env)->ReleaseStringUTFChars(env, value, c_val);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetPropertyStringArray(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jobjectArray items
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return MPV_ERROR_INVALID_PARAMETER;

    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return MPV_ERROR_NOMEM;

    jsize count = items != NULL ? (*env)->GetArrayLength(env, items) : 0;
    mpv_node *nodes = count > 0 ? (mpv_node *)calloc((size_t)count, sizeof(mpv_node)) : NULL;
    char **c_strs = count > 0 ? (char **)calloc((size_t)count, sizeof(char *)) : NULL;

    if (count > 0 && (nodes == NULL || c_strs == NULL)) {
        free(nodes);
        free(c_strs);
        (*env)->ReleaseStringUTFChars(env, name, c_name);
        return MPV_ERROR_NOMEM;
    }

    for (jsize i = 0; i < count; i++) {
        jstring item = (jstring)(*env)->GetObjectArrayElement(env, items, i);
        if (item != NULL) {
            const char *utf = (*env)->GetStringUTFChars(env, item, NULL);
            c_strs[i] = utf != NULL ? strdup(utf) : strdup("");
            if (utf != NULL) (*env)->ReleaseStringUTFChars(env, item, utf);
            (*env)->DeleteLocalRef(env, item);
        } else {
            c_strs[i] = strdup("");
        }
        nodes[i].format = MPV_FORMAT_STRING;
        nodes[i].u.string = c_strs[i];
    }

    mpv_node_list list = {
        .num = (int)count,
        .values = nodes,
        .keys = NULL,
    };
    mpv_node root = {
        .format = MPV_FORMAT_NODE_ARRAY,
        .u.list = &list,
    };
    int res = mpv_set_property(holder->ctx, c_name, MPV_FORMAT_NODE, &root);

    for (jsize i = 0; i < count; i++) {
        free(c_strs[i]);
    }
    free(c_strs);
    free(nodes);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetPropertyLong(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jlong value
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return MPV_ERROR_INVALID_PARAMETER;
    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return MPV_ERROR_NOMEM;
    int64_t v = (int64_t)value;
    int res = mpv_set_property(holder->ctx, c_name, MPV_FORMAT_INT64, &v);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetPropertyDouble(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jdouble value
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return MPV_ERROR_INVALID_PARAMETER;
    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return MPV_ERROR_NOMEM;
    double v = (double)value;
    int res = mpv_set_property(holder->ctx, c_name, MPV_FORMAT_DOUBLE, &v);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetPropertyBoolean(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name,
    jboolean value
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return MPV_ERROR_INVALID_PARAMETER;
    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return MPV_ERROR_NOMEM;
    int v = value ? 1 : 0;
    int res = mpv_set_property(holder->ctx, c_name, MPV_FORMAT_FLAG, &v);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    return res;
}

JNIEXPORT jstring JNICALL
Java_at_kastl_tv_player_MpvNative_nativeGetPropertyString(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring name
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return NULL;
    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return NULL;
    char *val = mpv_get_property_string(holder->ctx, c_name);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    if (val == NULL) return NULL;
    jstring jval = safe_new_jstring(env, val);
    mpv_free(val);
    return jval;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeGetPropertyAsync(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jlong userdata,
    jstring name,
    jint format
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return MPV_ERROR_INVALID_PARAMETER;
    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return MPV_ERROR_NOMEM;
    int res = mpv_get_property_async(holder->ctx, (uint64_t)userdata, c_name, (mpv_format)format);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeObserveProperty(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jlong userdata,
    jstring name,
    jint format
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || name == NULL) return MPV_ERROR_INVALID_PARAMETER;
    const char *c_name = (*env)->GetStringUTFChars(env, name, NULL);
    if (c_name == NULL) return MPV_ERROR_NOMEM;
    int res = mpv_observe_property(holder->ctx, (uint64_t)userdata, c_name, (mpv_format)format);
    (*env)->ReleaseStringUTFChars(env, name, c_name);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeRequestLogMessages(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jstring minLevel
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || minLevel == NULL) return MPV_ERROR_INVALID_PARAMETER;
    const char *c_level = (*env)->GetStringUTFChars(env, minLevel, NULL);
    if (c_level == NULL) return MPV_ERROR_NOMEM;
    int res = mpv_request_log_messages(holder->ctx, c_level);
    (*env)->ReleaseStringUTFChars(env, minLevel, c_level);
    return res;
}

static int run_command_impl(JNIEnv *env, KastlMpvHolder *holder, jobjectArray args, int async) {
    jsize count = args != NULL ? (*env)->GetArrayLength(env, args) : 0;
    const char **c_args = (const char **)calloc((size_t)count + 1, sizeof(char *));
    jstring *j_strs = count > 0 ? (jstring *)calloc((size_t)count, sizeof(jstring)) : NULL;
    if (c_args == NULL || (count > 0 && j_strs == NULL)) {
        free(c_args);
        free(j_strs);
        return MPV_ERROR_NOMEM;
    }

    for (jsize i = 0; i < count; i++) {
        jstring s = (jstring)(*env)->GetObjectArrayElement(env, args, i);
        j_strs[i] = s;
        c_args[i] = s != NULL ? (*env)->GetStringUTFChars(env, s, NULL) : "";
    }
    c_args[count] = NULL;

    int res = async
        ? mpv_command_async(holder->ctx, 0, c_args)
        : mpv_command(holder->ctx, c_args);

    for (jsize i = 0; i < count; i++) {
        if (j_strs[i] != NULL) {
            if (c_args[i] != NULL) (*env)->ReleaseStringUTFChars(env, j_strs[i], c_args[i]);
            (*env)->DeleteLocalRef(env, j_strs[i]);
        }
    }
    free(j_strs);
    free(c_args);
    return res;
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeCommand(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jobjectArray args
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL) return MPV_ERROR_INVALID_PARAMETER;
    return run_command_impl(env, holder, args, 0);
}

JNIEXPORT jint JNICALL
Java_at_kastl_tv_player_MpvNative_nativeCommandAsync(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jobjectArray args
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL) return MPV_ERROR_INVALID_PARAMETER;
    return run_command_impl(env, holder, args, 1);
}

JNIEXPORT jobject JNICALL
Java_at_kastl_tv_player_MpvNative_nativeWaitEvent(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jdouble timeoutSec
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL || g_event_class == NULL || g_event_ctor == NULL) return NULL;

    mpv_event *ev = mpv_wait_event(holder->ctx, (double)timeoutSec);
    if (ev == NULL || ev->event_id == MPV_EVENT_NONE) return NULL;

    jstring prop_name = NULL;
    jint prop_format = 0;
    jdouble double_val = 0.0;
    jlong long_val = 0L;
    jboolean bool_val = JNI_FALSE;
    jstring str_val = NULL;
    jint end_reason = 0;
    jint end_err = 0;
    jstring log_prefix = NULL;
    jint log_level = 0;
    jstring log_text = NULL;

    if ((ev->event_id == MPV_EVENT_PROPERTY_CHANGE || ev->event_id == MPV_EVENT_GET_PROPERTY_REPLY) && ev->data != NULL) {
        mpv_event_property *p = (mpv_event_property *)ev->data;
        prop_name = safe_new_jstring(env, p->name);
        prop_format = (jint)p->format;
        if (p->data != NULL) {
            switch (p->format) {
                case MPV_FORMAT_DOUBLE:
                    double_val = (jdouble)(*(double *)p->data);
                    break;
                case MPV_FORMAT_INT64:
                    long_val = (jlong)(*(int64_t *)p->data);
                    break;
                case MPV_FORMAT_FLAG:
                    bool_val = (*(int *)p->data) != 0 ? JNI_TRUE : JNI_FALSE;
                    break;
                case MPV_FORMAT_STRING: {
                    char *s = *(char **)p->data;
                    str_val = safe_new_jstring(env, s);
                    break;
                }
                default:
                    break;
            }
        }
    } else if (ev->event_id == MPV_EVENT_END_FILE && ev->data != NULL) {
        mpv_event_end_file *ef = (mpv_event_end_file *)ev->data;
        end_reason = (jint)ef->reason;
        end_err = (jint)ef->error;
    } else if (ev->event_id == MPV_EVENT_LOG_MESSAGE && ev->data != NULL) {
        mpv_event_log_message *lm = (mpv_event_log_message *)ev->data;
        log_prefix = safe_new_jstring(env, lm->prefix);
        log_level = (jint)lm->log_level;
        log_text = safe_new_jstring(env, lm->text);
    }

    jobject result = (*env)->NewObject(
        env,
        g_event_class,
        g_event_ctor,
        (jint)ev->event_id,
        (jint)ev->error,
        (jlong)ev->reply_userdata,
        prop_name,
        prop_format,
        double_val,
        long_val,
        bool_val,
        str_val,
        end_reason,
        end_err,
        log_prefix,
        log_level,
        log_text
    );

    if (prop_name != NULL) (*env)->DeleteLocalRef(env, prop_name);
    if (str_val != NULL) (*env)->DeleteLocalRef(env, str_val);
    if (log_prefix != NULL) (*env)->DeleteLocalRef(env, log_prefix);
    if (log_text != NULL) (*env)->DeleteLocalRef(env, log_text);
    return result;
}

JNIEXPORT jstring JNICALL
Java_at_kastl_tv_player_MpvNative_nativeErrorString(JNIEnv *env, jobject thiz, jint error) {
    (void)thiz;
    const char *msg = mpv_error_string((int)error);
    return safe_new_jstring(env, msg != NULL ? msg : "unknown mpv error");
}

JNIEXPORT void JNICALL
Java_at_kastl_tv_player_MpvNative_nativeSetWakeupCallback(
    JNIEnv *env,
    jobject thiz,
    jlong handle,
    jobject callback
) {
    (void)thiz;
    KastlMpvHolder *holder = from_handle(handle);
    if (holder == NULL || holder->ctx == NULL) return;

    jobject new_cb = NULL;
    jmethodID new_mid = NULL;
    if (callback != NULL) {
        jclass cls = (*env)->GetObjectClass(env, callback);
        if (cls != NULL) {
            new_mid = (*env)->GetMethodID(env, cls, "run", "()V");
            (*env)->DeleteLocalRef(env, cls);
        }
        if (new_mid != NULL) {
            new_cb = (*env)->NewGlobalRef(env, callback);
        }
    }

    pthread_mutex_lock(&holder->lock);
    jobject old_cb = holder->wakeup_cb;
    holder->wakeup_cb = new_cb;
    holder->wakeup_mid = new_mid;
    pthread_mutex_unlock(&holder->lock);

    if (new_cb != NULL) {
        mpv_set_wakeup_callback(holder->ctx, wakeup_trampoline, holder);
    } else {
        mpv_set_wakeup_callback(holder->ctx, NULL, NULL);
    }

    if (old_cb != NULL) {
        (*env)->DeleteGlobalRef(env, old_cb);
    }
}
