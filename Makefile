TARGET := iphone:clang:latest:14.0
ARCHS := arm64 arm64e
LIBRARY_NAME = FreeFireMenu
FreeFireMenu_FILES = Tweak.xm ModMenu.m
FreeFireMenu_CFLAGS = -fobjc-arc
FreeFireMenu_FRAMEWORKS = UIKit Foundation
include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/library.mk
