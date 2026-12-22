# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.22.1)

project(lanna_archive C)

include(FetchContent)

set(BUILD_SHARED_LIBS ON CACHE BOOL "" FORCE)
foreach(option
    ENABLE_TEST ENABLE_INSTALL ENABLE_WERROR
    ENABLE_TAR ENABLE_CPIO ENABLE_CAT ENABLE_UNZIP
    ENABLE_XATTR ENABLE_ACL ENABLE_ICONV
    ENABLE_OPENSSL ENABLE_MBEDTLS ENABLE_NETTLE ENABLE_MD ENABLE_CNG
    ENABLE_LIBB2 ENABLE_LZ4 ENABLE_LZO ENABLE_LZMA ENABLE_ZSTD ENABLE_ZLIB ENABLE_BZip2
    ENABLE_LIBXML2 ENABLE_BSDXML ENABLE_EXPAT ENABLE_WIN32_XMLLITE
    ENABLE_PCREPOSIX ENABLE_PCRE2POSIX ENABLE_LIBGCC)
  set(${option} OFF CACHE BOOL "" FORCE)
endforeach()

FetchContent_Declare(
  libarchive
  URL https://github.com/libarchive/libarchive/releases/download/v3.8.11/libarchive-3.8.11.tar.gz
  URL_HASH SHA256=900fe9fc7237c2b04f090f3c3648de8fe597525771f5035016537ce2d667d12b
)
FetchContent_MakeAvailable(libarchive)

set_target_properties(archive PROPERTIES OUTPUT_NAME lanna_archive)
