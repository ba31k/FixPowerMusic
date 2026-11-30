TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = MediaRemoteUI

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FixPowerMusic
FixPowerMusic_FILES = Tweak.m
FixPowerMusic_CFLAGS = -fobjc-arc -Wall -fno-ptrauth-objc-class-ro
FixPowerMusic_FRAMEWORKS = Foundation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
