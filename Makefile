TARGET := iphone:clang:latest:14.0
ARCHS := arm64
LIBRARY_NAME = FreeFireMenu
FreeFireMenu_FILES = Tweak.xm ModMenu.m
FreeFireMenu_CFLAGS = -fobjc-arc
FreeFireMenu_FRAMEWORKS = UIKit Foundation
FreeFireMenu_LDFLAGS = -Wl,-adhoc_codesign
include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/library.mk
