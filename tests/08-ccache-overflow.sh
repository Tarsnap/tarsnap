#!/bin/sh

### Constants
c_valgrind_min=1
cachedir=${s_basename}-cachedir
src=${s_basename}-src
cache=${cachedir}/cache
keyfile=${scriptdir}/fake.keys
stderr_file=${s_basename}-stderr

scenario_cmd() {
	# Prepare a small source tree and a crafted chunkification cache.
	setup_check "prepare input and crafted cache"
	mkdir -p "${cachedir}" "${src}"
	printf 'hello' > "${src}/a"
	# One record whose chunk table is 2^63 - 10 bytes.  Adding that to
	# the current file offset overflows a signed 64-bit off_t.  The cache
	# is intentionally invalid; tarsnap must reject it without UB.
	printf '\001\000\000\000\001\000\000\000\000\000\000\000\005\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\062\063\063\063\063\063\063\003\000\000\000\000\000\000\000\000\000\000\000\000\001\000\000\000\000\000\000\000\141' > "${cache}"
	echo $? > "${c_exitfile}"

	setup_check "run tarsnap against the crafted cache"
	${c_valgrind_cmd} ./tarsnap --no-default-config \
		--keyfile "${keyfile}" --cachedir "${cachedir}" \
		-c --dry-run "${src}" 2> "${stderr_file}"
	echo $? > "${c_exitfile}"

	setup_check "reject the cache with an explicit too-large error"
	grep -q "expected too large" "${stderr_file}"
	echo $? > "${c_exitfile}"

	setup_check "do not report a wrapped negative size"
	if grep -q "expected -" "${stderr_file}"; then
		echo 1 > "${c_exitfile}"
	else
		echo 0 > "${c_exitfile}"
	fi
}