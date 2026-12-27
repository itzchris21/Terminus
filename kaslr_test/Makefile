ARCHS = arm64
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = KASLRTest

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = KASLRTest

KASLRTest_FILES = main.m \
	krw_compat.m \
	../sources/krw/krw_api.m \
	../sources/krw/transport.m \
	../sources/krw/target_profile.m \
	../sources/krw/hwx_layout.m \
	../sources/krw/libkrw_conformance.m \
	../sources/kaslr/kaslr_slide.c \
	../sources/kaslr/leak.c \
	../third_party/libgrabkernel2/src/grabkernel.m \
	../third_party/libgrabkernel2/src/appledb.m \
	../third_party/libgrabkernel2/src/utils.m \
	../third_party/partial/src/partial.m

KASLRTest_FRAMEWORKS = UIKit IOKit Foundation Security
KASLRTest_CFLAGS = -fobjc-arc \
	-Wno-nullability-completeness \
	-Wno-deprecated-declarations \
	-I../sources/krw \
	-I../sources/kaslr \
	-I../third_party/libgrabkernel2/include \
	-I../third_party/partial/include
KASLRTest_CODESIGN_FLAGS = -Sentitlements.plist
KASLRTest_LDFLAGS = -lcompression

include $(THEOS_MAKE_PATH)/application.mk

after-KASLRTest-all::
	@find $(THEOS_OBJ_DIR) -name "KASLRTest.app" -type d -exec cp $(CURDIR)/Resources/*.hwx {} \;
