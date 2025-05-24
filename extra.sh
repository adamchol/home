devlimits() { ulimit -n 65000 -s 25000 && ulimit -a; }

cplocal() { 
	addr=$(ipconfig getifaddr en0)
	echo -n "$addr" | tr -d '\n' | pbcopy 
	echo "Copied $addr to clipboard"
}

compdef kubecolor=kubectl
