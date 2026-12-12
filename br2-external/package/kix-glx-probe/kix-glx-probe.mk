################################################################################
#
# kix-glx-probe - KIX software OpenGL verification tool
#
################################################################################

KIX_GLX_PROBE_VERSION = 0.1
KIX_GLX_PROBE_SITE = $(BR2_EXTERNAL_KIX_PATH)/package/kix-glx-probe/src
KIX_GLX_PROBE_SITE_METHOD = local
KIX_GLX_PROBE_LICENSE = MIT
KIX_GLX_PROBE_LICENSE_FILES = LICENSE
KIX_GLX_PROBE_DEPENDENCIES = mesa3d xserver_xorg-server

define KIX_GLX_PROBE_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CPPFLAGS) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-o $(@D)/kix-glx-probe $(@D)/main.c -lGL -lX11
endef

define KIX_GLX_PROBE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/kix-glx-probe $(TARGET_DIR)/usr/bin/kix-glx-probe
endef

$(eval $(generic-package))
