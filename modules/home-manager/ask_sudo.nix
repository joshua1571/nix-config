{ pkgs, ... }:
let
  # Runs one command as root after the user approves it in a graphical prompt
  # that shows the exact command. The password goes straight to sudo's stdin and
  # `sudo -k` neither uses nor updates cached credentials, so each approval
  # covers exactly one command. Guards against mistakes, not against a hostile
  # process running as the same user (which could fake the prompt).
  ask-sudo = pkgs.writeShellApplication {
    name = "ask-sudo";
    runtimeInputs = [ pkgs.kdePackages.ksshaskpass ];
    text = ''
      die() { echo "ask-sudo: $1" >&2; exit "''${2:-1}"; }

      [ $# -ge 2 ] || die "usage: ask-sudo <host|localhost> <command> [args...]" 2
      host=$1
      shift
      [[ $host =~ ^[A-Za-z0-9_][A-Za-z0-9_.@-]*$ ]] || die "invalid host: $host" 2
      [[ $1 != -* ]] || die "sudo options are not supported" 2

      # Quote in the C locale so control and non-ASCII characters show up
      # escaped. This same string is what the remote shell runs.
      cmd=$(LC_ALL=C; printf '%q ' "$@")
      cmd=''${cmd% }
      [ ''${#cmd} -le 1500 ] || die "command too long to review in a prompt; copy a script to the host and run that" 2

      if [ "$host" = localhost ]; then
        groups=$(id -nG)
      else
        groups=$(ssh -T -n -o BatchMode=yes -o ConnectTimeout=10 -- "$host" id -nG) \
          || die "cannot connect to $host"
      fi
      [[ " $groups " == *" wheel "* ]] || die "the login user on $host has no sudo access (not in wheel)"

      # The prompt closes itself before Claude Code's default 2 minute limit.
      password=$(timeout 90 ksshaskpass "Run as root on $host:"$'\n\n'"$cmd"$'\n\n'"Password:") \
        || die "not approved (cancelled, timed out, or no graphical session)" 126
      [ -n "$password" ] || die "not approved (empty password)" 126

      # The command itself gets an empty stdin.
      if [ "$host" = localhost ]; then
        printf '%s\n' "$password" | sudo -k -S -p "" -- "$@"
      else
        printf '%s\n' "$password" \
          | ssh -T -o BatchMode=yes -o ConnectTimeout=10 -- "$host" "sudo -k -S -p ''' -- $cmd"
      fi
    '';
  };
in
{
  home.packages = [ ask-sudo ];

}
