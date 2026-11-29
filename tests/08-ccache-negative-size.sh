#!/bin/sh

### Constants
c_valgrind_min=1
samplefile=${scriptdir}/test_tarsnap.sh
keyfile=${scriptdir}/fake.keys
cachedir=${s_basename}-cachedir
cachefile=${cachedir}/cache
init_cache_stderr=${s_basename}-initialize-cachedir.stderr
create_stderr=${s_basename}-create.stderr

scenario_cmd() {
	# Create a cache directory.
	setup_check "negative-size cache test: initialize cache"
	${c_valgrind_cmd} ./tarsnap --no-default-config		\
		--keyfile "${keyfile}" --cachedir "${cachedir}"	\
		--initialize-cachedir				\
		2> "${init_cache_stderr}"
	echo $? > "${c_exitfile}"

	# Replace the cache with a single record whose size is negative.
	setup_check "negative-size cache test: write corrupt cache"
	{
		printf '\001\000\000\000'
		printf '\001\000\000\000\000\000\000\000'
		printf '\000\000\000\000\000\000\000\200'
		printf '\000\000\000\000\000\000\000\000'
		printf '\001\000\000\000\000\000\000\000'
		printf '\000\000\000\000\000\000\000\000'
		printf '\000\000\000\000\001\000\000\000'
		printf '\000\000\000\000'
		printf 'a'
		dd if=/dev/zero bs=40 count=1 2>/dev/null
	} > "${cachefile}"
	echo $? > "${c_exitfile}"

	# A dry run should reject the cache rather than accepting a record
	# which would abort ccache_write() during a real backup.
	setup_check "negative-size cache test: reject cache"
	${c_valgrind_cmd} ./tarsnap --no-default-config		\
		--keyfile "${keyfile}" --cachedir "${cachedir}"	\
		-c --dry-run "${samplefile}"			\
		2> "${create_stderr}"
	echo $? > "${c_exitfile}"

	setup_check "negative-size cache test: rejection is reported"
	grep -q "Error reading cache" "${create_stderr}"
	echo $? > "${c_exitfile}"
}
