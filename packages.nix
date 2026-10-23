{
  pkgs,
  vast-cli,
  ...
}: rec {
  cf = pkgs.callPackage ./pkgs/cf {};

  vastai-refresh-hosts = pkgs.writeShellScriptBin "vastai-refresh-hosts" ''
    mkdir -p ~/.vastai/ssh
    ${
      vast-cli.packages.${pkgs.stdenv.hostPlatform.system}.generate-ssh-config
    }/bin/generate-ssh-config > ~/.vastai/ssh/config
  '';
  vastai-up = pkgs.writeShellApplication {
    name = "vastai-up";
    runtimeInputs = [
      pkgs.jq
      pkgs.gawk
      pkgs.openssh
      vast-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
      vastai-refresh-hosts
    ];
    text = ''
      if [ "$#" -ne 1 ]; then
        echo "usage: vastai-up <offer-id>" >&2
        exit 2
      fi
      offer="$1"

      echo "→ creating instance from offer $offer"
      out=$(vastai create instance "$offer" \
        --image ghcr.io/dialohq/devenv:sha-36c8373 \
        --env '-p 22:22 -p 8000:8000 -p 8080:8080' \
        --disk 200 --raw --args)

      contract=$(jq -r '.new_contract // empty' <<<"$out")
      if [ -z "$contract" ]; then
        echo "could not parse contract id from: $out" >&2
        exit 1
      fi
      echo "→ contract $contract — waiting for the instance to boot"

      while :; do
        status=$( (vastai show instances --raw \
          | jq -r --argjson id "$contract" \
              '.[] | select(.id == $id) | .actual_status // "-"') 2>/dev/null || true)
        [ "$status" = "running" ] && break
        echo "  status: $status"
        sleep 5
      done

      vastai-refresh-hosts
      host=$(awk -v c="$contract" \
        '$1 == "Host" && $2 ~ ("-" c "$") {print $2; exit}' \
        ~/.vastai/ssh/config)
      if [ -z "$host" ]; then
        echo "no Host entry for contract $contract in ~/.vastai/ssh/config" >&2
        exit 1
      fi

      # "running" predates sshd inside the container being reachable.
      echo "→ waiting for sshd on $host"
      until ssh -o ConnectTimeout=5 -o BatchMode=yes "$host" true 2>/dev/null; do
        sleep 3
      done

      # No ping here — bootstrap-remote-env notifies once its
      # non-interactive warm-up is done and it needs the keyboard.
      echo "→ $host is up — starting bootstrap"
      exec bootstrap-remote-env "$host"
    '';
  };
}
