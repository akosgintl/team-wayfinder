# The GitHub adapter implements "Assign a person" without its <person> input.
# (<ticket> still appears, on the sub-bullet, which belongs to the operation.)
sed -i 's/ --add-assignee <person>//' plugins/team-wayfinder/skills/team-wayfinder/adapters/github.md
sed -i 's/`gh issue edit <ticket>`/`gh issue edit`/' plugins/team-wayfinder/skills/team-wayfinder/adapters/github.md
