#!/bin/sh

### Constants
srcdir=${scriptdir}/..

scenario_cmd() {
	# --snaptime is documented as taking the stamp file's modification
	# time; using ctime lets touch -t/cp -p/rsync -t move it forward.
	setup_check "--snaptime uses the documented modification time"
	grep -q 'bsdtar->snaptime = st.st_mtime;' \
	    "${srcdir}/tar/bsdtar.c"
	echo $? > "${c_exitfile}"
}
