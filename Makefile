.PHONY: all clean install icon

APP_NAME := SystemMonitor
BUILD_DIR := .build
APP_DIR := $(BUILD_DIR)/$(APP_NAME).app
SOURCES := $(shell find Sources -name '*.swift' ! -name 'generate_icon.swift' | sort)
SWIFT_FLAGS := -O -whole-module-optimization \
               -framework AppKit -framework SwiftUI -framework IOKit \
               -sdk /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk \
               -target arm64-apple-macosx14.0

all: $(APP_DIR)

$(APP_DIR): $(SOURCES) Resources/Info.plist
	@echo "🔨 Building $(APP_NAME)..."
	@mkdir -p $(APP_DIR)/Contents/MacOS
	@mkdir -p $(APP_DIR)/Contents/Resources
	swiftc $(SWIFT_FLAGS) -o $(APP_DIR)/Contents/MacOS/$(APP_NAME) $(SOURCES)
	@cp Resources/Info.plist $(APP_DIR)/Contents/Info.plist
	@$(MAKE) icon
	@echo "✅ Build complete: $(APP_DIR)"

icon:
	@echo "🎨 Generating app icon..."
	@swiftc -framework Cocoa Sources/generate_icon.swift -o /tmp/generate_icon 2>/dev/null
	@/tmp/generate_icon 2>/dev/null
	@iconutil -c icns /tmp/AppIcon.iconset -o $(APP_DIR)/Contents/Resources/AppIcon.icns 2>/dev/null
	@echo "✅ Icon installed"

clean:
	rm -rf $(BUILD_DIR)

install: $(APP_DIR)
	@echo "📦 Installing to /Applications..."
	@if [ -d "/Applications/$(APP_NAME).app" ]; then \
		rm -rf "/Applications/$(APP_NAME).app"; \
	fi
	cp -R $(APP_DIR) /Applications/
	@echo "✅ Installed. Find 'System Monitor' in Launchpad."
