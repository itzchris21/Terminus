ARCHS = arm64
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = KASLRTest

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = KASLRTest

KASLRTest_FILES = main.m \
	../sources/krw/krw.m \
	../sources/krw/krw_api.m \
	../sources/krw/transport.m \
	../sources/krw/target_profile.m \
	../sources/krw/hwx_layout.m \
	../sources/krw/libkrw_conformance.m \
	../sources/kaslr/kaslr_slide.c \
	../sources/kaslr/leak.c

KASLRTest_FRAMEWORKS = UIKit IOKit Foundation
KASLRTest_CFLAGS = -fobjc-arc -I../sources/krw -I../sources/kaslr
KASLRTest_CODESIGN_FLAGS = -Sentitlements.plist

include $(THEOS_MAKE_PATH)/application.mk
