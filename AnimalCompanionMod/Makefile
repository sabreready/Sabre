ARCHS        = arm64 arm64e x86_64
TARGET       = iphone:clang:latest:15.0

# macOS sideload also supported
include $(THEOS)/makefiles/common.mk

TWEAK_NAME   = AnimalCompanionMod

AnimalCompanionMod_FILES    = Tweak.mm
AnimalCompanionMod_CFLAGS   = -fobjc-arc -Wno-deprecated-declarations
AnimalCompanionMod_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore

# Link against Substrate (works with KSign/SideLoadly dylib injection)
AnimalCompanionMod_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk
