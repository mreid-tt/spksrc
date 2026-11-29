PKG_NAME = libe_sqlite3
PKG_VERS = 3.53.4
PKG_EXT = zip
PKG_DIST_NAME = sqlite-amalgamation-3530400.zip
PKG_DIST_SITE = https://www.sqlite.org/2026
PKG_DIST_FILE = sqlite-amalgamation-3530400.zip
PKG_DIR = sqlite-amalgamation-3530400

# Native SQLite library used by the .NET packages that bundle libe_sqlite3.so.
#
# Upstream Linux builds require GLIBC 2.28+, which is unavailable on DSM 6.2.4
# (GLIBC 2.20) and DSM 7.1 (GLIBC 2.26). This package rebuilds the SQLite 3.53.4
# amalgamation with Synology toolchains, keeping the library at a GLIBC 2.14
# floor.
#
# src/stubs.c supplies the SQLitePCLRaw encryption entry points as unsupported
# no-ops; encryption is not enabled in this build.

# dotnet core supported archs only:
DOTNET_CORE_ARCHS = 1

HOMEPAGE = https://github.com/ericsink/cb/
COMMENT  = Makefile to build libe_sqlite3.so from the SQLite amalgamation and the ericsink/cb stubs.
LICENSE  = Apache 2.0

CONFIGURE_TARGET = nop
COMPILE_TARGET = libe_sqlite3_compile
INSTALL_TARGET = libe_sqlite3_install

# In original build system, the flags (and toolchains) are defined in blb/cb.cs
ADDITIONAL_CFLAGS = -shared -fPIC -O
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_COLUMN_METADATA
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_FTS3_PARENTHESIS
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_FTS4
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_FTS5
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_JSON1
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_MATH_FUNCTIONS
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_RTREE
ADDITIONAL_CFLAGS += -DSQLITE_ENABLE_SNAPSHOT
ADDITIONAL_CFLAGS += -DSQLITE_DEFAULT_FOREIGN_KEYS=1
ADDITIONAL_CFLAGS += -DSQLITE_OS_UNIX
ADDITIONAL_CFLAGS += -DNDEBUG

include ../../mk/spksrc.cross-cc.mk

ifeq ($(findstring $(ARCH),$(x64_ARCHS)),$(ARCH))
ADDITIONAL_CFLAGS += -m64 -msse4.2 -maes
endif

.PHONY: libe_sqlite3_compile
libe_sqlite3_compile:
	@$(MSG) "compile libe_sqlite3"
	@$(RUN) sh -c '$$CC $$CFLAGS $(WORK_DIR)/$(PKG_DIR)/sqlite3.c $(CURDIR)/src/stubs.c -o $(WORK_DIR)/libe_sqlite3.so'

.PHONY: libe_sqlite3_install
libe_sqlite3_install:
	@$(MSG) "install libe_sqlite3"
	@install -d $(STAGING_INSTALL_PREFIX)/lib/
	@install -m 744 $(WORK_DIR)/libe_sqlite3.so $(STAGING_INSTALL_PREFIX)/lib/
