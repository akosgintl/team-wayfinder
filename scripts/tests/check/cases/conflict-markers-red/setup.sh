# A tracked file with a leftover merge conflict. The markers are built at run
# time so this file holds none itself.
lt=$(printf '<%.0s' 1 2 3 4 5 6 7)
eq=$(printf '=%.0s' 1 2 3 4 5 6 7)
gt=$(printf '>%.0s' 1 2 3 4 5 6 7)
printf '%s\n' "# Notes" "$lt HEAD" "ours" "$eq" "theirs" "$gt topic" > NOTES.md
