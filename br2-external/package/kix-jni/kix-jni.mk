################################################################################
#
# kix-jni - KIX Alpha OS JNI verification bridge
#
################################################################################

KIX_JNI_VERSION = 0.1
KIX_JNI_SITE = $(BR2_EXTERNAL_KIX_PATH)/package/kix-jni/src
KIX_JNI_SITE_METHOD = local
KIX_JNI_LICENSE = MIT
KIX_JNI_LICENSE_FILES = LICENSE

define KIX_JNI_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CPPFLAGS) $(TARGET_CFLAGS) -fPIC -shared \
		-I$(BR2_EXTERNAL_KIX_PATH)/package/kix-jni/include \
		-o $(@D)/libkixjni.so $(@D)/kixjni.c
endef

define KIX_JNI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/libkixjni.so $(TARGET_DIR)/usr/lib/kix/libkixjni.so
	$(INSTALL) -D -m 0644 $(@D)/org/kix/KixNativeProbe.class \
		$(TARGET_DIR)/usr/share/kix/java/org/kix/KixNativeProbe.class
endef

$(eval $(generic-package))
