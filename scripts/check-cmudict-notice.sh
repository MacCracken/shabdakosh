#!/bin/sh
# The word list comes from the CMU Pronouncing Dictionary, whose licence asks every copy
# of the source to keep its notice. Fails when LICENSE-CMUDICT is not the published text,
# or when the data, the two generated modules or the bundle do not carry it whole.
set -eu
cd "$(dirname "$0")/.."

notice=LICENSE-CMUDICT
published=bd4ce8e44170a5f9f481310ca85c51de3c4f851a65e679b40e603b143bd3542a
[ "$(sha256sum < "$notice" | cut -d' ' -f1)" = "$published" ] || {
    echo "$notice is not the text of github.com/cmusphinx/cmudict/blob/master/LICENSE"
    exit 1
}

want=$(mktemp)
trap 'rm -f "$want"' EXIT
lines=$(wc -l < "$notice")
failed=0

# check <file> <comment marker> <how many copies it must hold>
check() {
    sed "s/^/$2 /; s/ \$//" "$notice" > "$want"
    whole=0
    for start in $(grep -nFx "$(head -n 1 "$want")" "$1" | cut -d: -f1); do
        if sed -n "$start,$((start + lines - 1))p" "$1" | cmp -s - "$want"; then
            whole=$((whole + 1))
        fi
    done
    if [ "$whole" -ne "$3" ]; then
        echo "$1 holds $whole whole copies of the CMU notice, not $3"
        failed=1
    fi
}

check data/cmudict-5k.txt ';;;' 1
check src/dictionary/_cmudict_data.cyr '#' 1
check src/dictionary/_static_phf_data.cyr '#' 1
check dist/shabdakosh.cyr '#' 2

[ "$failed" -eq 0 ] || exit 1
echo "the CMU notice is whole in the data, both generated modules and the bundle"
