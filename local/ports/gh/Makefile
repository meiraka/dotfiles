.PHONY: install uninstall
all: install

VERSION=v2.108.0
INSTALL_DIR=$(HOME)/.local

USER=cli
REPO=cli
BIN=gh
BIN_VERSION=$(BIN)-$(VERSION)

OS=$(subst darwin,macOS,$(shell uname -s | tr A-Z a-z))
ARCH=$(subst x86_64,amd64,$(shell uname -m))
TARGET=$(INSTALL_DIR)/bin/$(BIN_VERSION)
TARGET_LINK=$(INSTALL_DIR)/bin/$(BIN)
RELEASE_DIR=$(BIN)_$(VERSION:v%=%)_$(OS)_$(ARCH)

_:=$(shell if [ -f "$(TARGET)" ]; then touch "$(TARGET)"; fi)

ifeq ($(OS),macOS)
$(TARGET):
	@mkdir -p $(INSTALL_DIR)/bin
	@rm -f $(RELEASE_DIR).zip $(TARGET) 
	curl -L https://github.com/$(USER)/$(REPO)/releases/download/$(VERSION)/$(RELEASE_DIR).zip -o $(RELEASE_DIR).zip
	unzip -p $(RELEASE_DIR).zip $(RELEASE_DIR)/bin/$(BIN) > $(TARGET)
	@rm -f $(RELEASE_DIR).zip
	touch $(TARGET)
	chmod +x $(TARGET)
else
$(TARGET):
	@mkdir -p $(INSTALL_DIR)/bin
	@rm -f $(TARGET)
	@rm -rf $(RELEASE_DIR)
	curl -L https://github.com/$(USER)/$(REPO)/releases/download/$(VERSION)/$(RELEASE_DIR).tar.gz | tar -xzf -
	mv $(RELEASE_DIR)/bin/$(BIN) $(TARGET)
	@rm -rf $(RELEASE_DIR)
	touch $(TARGET)
	chmod +x $(TARGET)
endif
$(TARGET_LINK): $(TARGET)
	ln -nsf $(TARGET) $(TARGET_LINK)

install: $(TARGET_LINK)

GITHUB_RELEASES=https://api.github.com/repos/$(USER)/$(REPO)/releases

.PHONY: update version versions
update:
	$(eval NEW_VERSION := $(shell curl -s $(GITHUB_RELEASES) | jq -r .[0].tag_name))
	@if [ "$(NEW_VERSION)" = "" ]; then echo failed to fetch tag; exit 1; fi
	@sed -i -e "s/VERSION=$(VERSION)/VERSION=$(NEW_VERSION)/" Makefile
	$(MAKE) install

version:
	@echo $(VERSION)

versions:
	@curl -s $(GITHUB_RELEASES) | jq -r '.[].tag_name'

uninstall:
	rm -f $(TARGET_LINK) $(TARGET)

INSTALLED=$(subst $(BIN)-,,$(notdir $(shell readlink $(TARGET_LINK))))
installed:
	@echo $(INSTALLED)
