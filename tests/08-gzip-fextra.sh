#!/bin/sh

### Constants
c_valgrind_min=1
input=${s_basename}-fextra.gz
stderr_file=${s_basename}-stderr

scenario_cmd() {
	# 12-byte gzip header with FEXTRA set and XLEN=0xFFFF, but no extra
	# field body or deflate stream.
	printf '\037\213\010\004\000\000\000\000\000\000\377\377' > "${input}"

	setup_check "check -c --dry-run with truncated gzip FEXTRA"
	${c_valgrind_cmd} ./tarsnap --no-default-config		\
		-c --dry-run "@${input}"			\
		2> "${stderr_file}"
	expected_exitcode 1 $? > "${c_exitfile}"

	setup_check "check truncated gzip FEXTRA error output"
	grep -q "Unrecognized archive format" "${stderr_file}"
	echo $? > "${c_exitfile}"
}
