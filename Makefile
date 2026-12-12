TARGET := iphone:clang:latest:14.0
ARCHS := arm64
LIBRARY_NAME = FreeFireMenu
FreeFireMenu_FILES = Tweak.xm ModMenu.m
FreeFireMenu_CFLAGS = -fobjc-arc
FreeFireMenu_FRAMEWORKS = UIKit Foundation
FreeFireMenu_LDFLAGS = -undefined dynamic_lookup
FreeFireMenu_CODESIGN_FLAGS = -S
include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/library.mk
