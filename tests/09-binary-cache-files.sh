#!/bin/sh

### Constants
srcdir=${scriptdir}/..

scenario_cmd() {
	# These files contain binary data; text-mode fopen corrupts them on
	# CRTs which translate newlines and treat 0x1a as EOF.
	setup_check "binary cache files are opened in binary mode"
	grep -q 'fopen(s, "rb")' "${srcdir}/tar/chunks/chunks_directory.c" &&\
	grep -q 'fopen(s, "wb")' "${srcdir}/tar/chunks/chunks_directory.c" &&\
	grep -q 'fopen(R.s, "rb")' "${srcdir}/tar/ccache/ccache_read.c" &&\
	grep -q 'fopen(W.s, "wb")' "${srcdir}/tar/ccache/ccache_write.c"
	echo $? > "${c_exitfile}"
}
