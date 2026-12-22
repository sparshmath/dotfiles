# Read a secret from the OS keyring: secret NAME
secret() {
  if [[ $OSTYPE == darwin* ]]; then
    security find-generic-password -a "$USER" -s "$1" -w 2>/dev/null
  else
    secret-tool lookup service "$1" 2>/dev/null
  fi
}

# Open an empty scratch file
write() {
  rm -f ~/tmp.txt
  nvim ~/tmp.txt
}

# Open the todo folder, or the todo file on machines without one
todo() {
  if [[ -d ~/Todo ]]; then
    nvim ~/Todo
  else
    nvim ~/Documents/todo.txt
  fi
}
