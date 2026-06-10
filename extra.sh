devlimits() { ulimit -n 65000 -s 25000 && ulimit -a; }

cplocal() { 
	addr=$(ipconfig getifaddr en0)
	echo -n "$addr" | tr -d '\n' | pbcopy 
	echo "Copied $addr to clipboard"
}

glast() {
	hash=$(git show --pretty=%H | head -n 1 | tr -d '\n')
	printf "%s" ${hash} | pbcopy
	printf "%s copied to clipboard\n" $hash
}

compdef kubecolor=kubectl

set -a
source /etc/nix-darwin/.env
set +a
