SYSTEM_DEPS := build-essential autoconf libtool pkg-config git ca-certificates curl

GRPC_VERSION := v1.70.0
CMAKE_VERSION := 3.28.3

ARCH := $(shell uname -m)
CMAKE_DIR := $(CURDIR)/tools/cmake-$(CMAKE_VERSION)
CMAKE := $(CMAKE_DIR)/bin/cmake
CMAKE_URL := https://github.com/Kitware/CMake/releases/download/v$(CMAKE_VERSION)/cmake-$(CMAKE_VERSION)-linux-$(ARCH).tar.gz

.PHONY: all install-requirements install-cmake install-grpc build-grpc

all: build-grpc

build-grpc: install-grpc install-cmake
	"$(CMAKE)" -S grpc -B grpc/cmake/build \
		-DgRPC_INSTALL=ON \
		-DgRPC_BUILD_TESTS=OFF \
		-DCMAKE_CXX_STANDARD=17 \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$(CURDIR)/grpc/install"
	"$(CMAKE)" --build grpc/cmake/build -j 4
	"$(CMAKE)" --install grpc/cmake/build

install-grpc: install-requirements
	@if [ ! -d grpc ]; then \
		git clone --recurse-submodules -b $(GRPC_VERSION) --depth 1 --shallow-submodules https://github.com/grpc/grpc; \
	elif [ "$$(git -C grpc describe --tags --exact-match HEAD 2>/dev/null)" = "$(GRPC_VERSION)" ]; then \
		echo "gRPC $(GRPC_VERSION) already downloaded"; \
	else \
		echo "Switching gRPC to $(GRPC_VERSION)"; \
		git -C grpc fetch --depth 1 origin tag $(GRPC_VERSION) && \
		git -C grpc checkout $(GRPC_VERSION) && \
		git -C grpc submodule update --init --recursive; \
	fi

install-cmake: install-requirements
	@if [ ! -x "$(CMAKE)" ]; then \
		mkdir -p "$(CMAKE_DIR)" && \
		curl -fL "$(CMAKE_URL)" -o tools/cmake.tar.gz && \
		tar -xzf tools/cmake.tar.gz -C "$(CMAKE_DIR)" --strip-components=1 && \
		rm tools/cmake.tar.gz; \
	else \
		echo "CMake $(CMAKE_VERSION) already downloaded"; \
	fi

install-requirements:
	sudo apt-get update
	sudo apt-get install -y $(SYSTEM_DEPS)