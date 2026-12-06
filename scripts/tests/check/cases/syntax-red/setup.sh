# A shell script with a syntax error under scripts/ and another under evals/.
printf 'if true; then\n  echo open\n' > scripts/broken.sh
mkdir -p evals/group/case
printf 'echo "unterminated\n' > evals/group/case/scaffold.sh
