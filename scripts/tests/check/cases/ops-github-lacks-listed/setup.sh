# The GitHub adapter drops a listed operation (its bullet and sub-bullet).
sed -i '/\*\*Assign a person\*\*/,+1d' plugins/team-wayfinder/skills/team-wayfinder/adapters/github.md
