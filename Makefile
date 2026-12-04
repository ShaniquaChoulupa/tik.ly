ARCHS = armv7 arm64
TARGET = iphone:clang:latest:10.0
INSTALL_TARGET_PROCESSES = Musical.ly
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = LegacyRedirect
LegacyRedirect_FILES = Tweak.xm
LegacyRedirect_FRAMEWORKS = Foundation
include $(THEOS_MAKE_PATH)/tweak.mk