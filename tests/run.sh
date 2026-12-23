#!/bin/bash
# Plays every scenario in a simulated Tern window and checks its shots.
#
# In a scenario, `# expect SHOT URL...` lists the page of every browser block in
# that shot, hidden ones and other tabs included; URL+URL is one block with two
# browser tabs. `boxes .kit-web-u` after a shot prints those pages; the shot's
# layout says how many blocks and pages there are, blank ones too.
set -u
cd "$(dirname "$0")" || exit 1

# Keep away from the Tern this may run in, and from the user's settings.
unset ${!TERN_@}
TERN_CONFIG_DIR=$(mktemp -d) || exit 1
export TERN_CONFIG_DIR
trap 'rm -rf "$TERN_CONFIG_DIR"' EXIT

out=$PWD/out
rm -rf "$out"
mkdir "$out" || exit 1
failed=0

fail() {
	echo "FAIL $*"
	failed=1
}

# play SCENARIO: runs it, keeping what it prints in out/SCENARIO.log.
play() {
	tern plugin test .. "$1.txt" --out "$out" >"$out/$1.log" 2>&1 && return
	fail "$1: tern plugin test failed"
	cat "$out/$1.log"
	return 1
}

# elements SCENARIO SHOT CLASS: how many elements of the shot's layout have
# CLASS.
elements() {
	grep -oE "\"path\":\"[^\"]*\.$3([.:][^\">]*)?\"" "$out/$1/$2.layout.json" |
		wc -l | tr -d ' '
}

# pages SCENARIO SHOT: each browser block's addresses joined by +, sorted.
pages() {
	awk -v shot="$2" '
		$1 == "shot" { on = $2 == shot }
		on && /kit-web-u .*"$/ {
			gsub(/"/, "", $NF)
			block = $1
			sub(/>div\.tn-body>.*/, "", block)
			urls[block] = block in urls ? urls[block] "+" $NF : $NF
		}
		END { for (block in urls) print urls[block] }
	' "$out/$1.log" | sort
}

# check SCENARIO SHOT URL...
check() {
	local name="$1/$2" scenario=$1 shot=$2 blocks tabs urls want got
	shift 2
	if [ ! -f "$out/$scenario/$shot.layout.json" ]; then
		fail "$name: no such shot"
		return
	fi
	blocks=$(elements "$scenario" "$shot" 'tn-pane\.web')
	tabs=$(elements "$scenario" "$shot" kit-web-page)
	urls=(${*//+/ })
	if [ "$blocks" -ne $# ] || [ "$tabs" -ne ${#urls[@]} ]; then
		fail "$name: expected $# browser block(s) with ${#urls[@]} page(s), found $blocks with $tabs"
		return
	fi
	want=$([ $# -eq 0 ] || printf '%s\n' "$@" | sort)
	got=$(pages "$scenario" "$shot")
	if [ "$got" != "$want" ]; then
		fail "$name: expected" $want "but found" $got
		return
	fi
	echo "ok   $name: $# browser block(s)" "$@"
}

for file in *.txt; do
	scenario=${file%.txt}
	[ "$scenario" = links ] && continue
	play "$scenario" || continue
	while read -r _ _ shot urls; do
		# Each shot is taken in the light and in the dark theme.
		check "$scenario" "$shot" $urls
		check "$scenario" "$shot-dark" $urls
	done < <(grep '^# expect ' "$file")
done

[ "$failed" -eq 0 ] && echo "all passed"
exit "$failed"
