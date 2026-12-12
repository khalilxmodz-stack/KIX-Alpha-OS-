/*
 * KIX Alpha OS JNI smoke bridge.
 * MIT License; see LICENSE in this directory.
 */

#include <jni.h>

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm, void *reserved)
{
    (void)vm;
    (void)reserved;
    return JNI_VERSION_1_6;
}

JNIEXPORT jstring JNICALL
Java_org_kix_KixNativeProbe_getNativeInfo(JNIEnv *env, jclass type)
{
    (void)type;
    return (*env)->NewStringUTF(
        env,
        "KIX JNI bridge OK: native 32-bit library loaded"
    );
}
