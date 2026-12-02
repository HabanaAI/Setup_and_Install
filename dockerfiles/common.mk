VERBOSE ?= FALSE
DOCKER ?= docker
DOCKER_CACHE ?= FALSE
BUILD_OS ?= ubuntu22.04
BUILD_DIR ?= $(CURDIR)/dockerbuild
CUSTOM_PYTHON_VERSION ?=
PYTHON_SUFFIX=py$(subst .,,$(CUSTOM_PYTHON_VERSION))
TORCH_TYPE ?= fork

REPO_SERVER ?= repositories.intel.com/gaudisw
PT_VERSION ?= 2.10.0
RELEASE_VERSION ?= 1.24.0
RELEASE_BUILD_ID ?= 1007
PYPI_URL ?= https://vault.habana.ai/artifactory/api/pypi/gaudi-python/simple

BASE_IMAGE_URL ?= base-installer-$(BUILD_OS)
ifdef CUSTOM_PYTHON_VERSION
	BASE_IMAGE_URL = base-installer-$(BUILD_OS)-${PYTHON_SUFFIX}
endif

IMAGE_URL = $(IMAGE_NAME):$(RELEASE_VERSION)-$(RELEASE_BUILD_ID)

DOCKER_BUILD_ARGS := --build-arg REPO_SERVER=$(REPO_SERVER) --build-arg VERSION=$(RELEASE_VERSION) --build-arg REVISION=$(RELEASE_BUILD_ID) --build-arg BASE_NAME=$(BASE_IMAGE_URL) --build-arg PYPI_URL=$(PYPI_URL)

ifdef TORCH_TYPE
	DOCKER_BUILD_ARGS := $(DOCKER_BUILD_ARGS) --build-arg TORCH_TYPE=$(TORCH_TYPE)
endif

# Hide or not the calls depending of VERBOSE
ifeq ($(VERBOSE),TRUE)
	HIDE =
else
	HIDE = @
endif

# Use cache for build depending of DOCKER_CACHE
ifeq ($(DOCKER_CACHE),TRUE)
	CACH_FLAG =
else
	CACH_FLAG = --no-cache
endif

.PHONY: help build clean

help: ## Prints this help.
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.DEFAULT_GOAL := help

clean: ## clean the build dir
	$(HIDE)rm -rf $(BUILD_DIR)

build:  ## build docker image
	@echo Building image - $(IMAGE_NAME)
	$(HIDE)$(DOCKER) build --network=host $(CACH_FLAG) --tag $(IMAGE_URL) $(DOCKER_BUILD_ARGS) $(BUILD_DIR)
	@echo -n $(IMAGE_URL) | tee $(BUILD_DIR)/image_name
