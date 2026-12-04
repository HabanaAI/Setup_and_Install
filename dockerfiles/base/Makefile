
include ../common.mk

IMAGE_NAME = base-installer-${BUILD_OS}
ifdef CUSTOM_PYTHON_VERSION
	IMAGE_NAME = base-installer-${BUILD_OS}-${PYTHON_SUFFIX}
endif

ifdef REPO_NAME
	DOCKER_BUILD_ARGS := $(DOCKER_BUILD_ARGS) --build-arg REPO_NAME=$(REPO_NAME)
endif

init:
	$(HIDE)mkdir -p $(BUILD_DIR)
	$(HIDE)cp $(CURDIR)/LICENSE $(BUILD_DIR)/
	$(HIDE)cp $(CURDIR)/*.sh $(BUILD_DIR)/
    ifdef CUSTOM_PYTHON_VERSION
		$(HIDE)cp $(CURDIR)/Dockerfile.$(BUILD_OS)-${PYTHON_SUFFIX} $(BUILD_DIR)/Dockerfile
    else
		$(HIDE)cp $(CURDIR)/Dockerfile.$(BUILD_OS) $(BUILD_DIR)/Dockerfile
    endif

build: init
