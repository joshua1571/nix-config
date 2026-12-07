{ lib, options, ... }:
let
  # Stable home-manager (server) predates `programs.ssh.settings`.
  hasSettings = options.programs.ssh ? settings;
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  }
  // lib.optionalAttrs hasSettings {
    settings = {
      "*" = {
        # Previous home-manager defaults, kept explicitly.
        ForwardAgent = false;
        AddKeysToAgent = "no";
        Compression = false;
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";

        StrictHostKeyChecking = "accept-new";
      };

      # Local session: use this host's 1Password agent. Inside an SSH session
      # (SSH_CONNECTION set), leave SSH_AUTH_SOCK alone so the agent forwarded
      # from the machine you're sitting at is used, even if 1Password also
      # runs (locked or not) on this host.
      "Match exec '[ -z \"$SSH_CONNECTION\" ] && [ -S ~/.1password/agent.sock ]'".IdentityAgent =
        "~/.1password/agent.sock";

      # Forward the agent between all hosts (chains through nested sessions).
      "Host laptop desktop server admin".ForwardAgent = true;

      # Full hostnames: desktop is on the tailnet; admin and the nodes are
      # only reachable via the homelab DNS. Those three have no `jrh`
      # account, so log in as jrhassistant.
      "Host desktop".HostName = "desktop.tailf337.ts.net";
      "Host admin" = {
        HostName = "admin.homelab.internal";
        User = "jrhassistant";
      };
      "Host node1" = {
        HostName = "node1.homelab.internal";
        User = "jrhassistant";
      };
      "Host node2" = {
        HostName = "node2.homelab.internal";
        User = "jrhassistant";
      };
    };
  }
  // lib.optionalAttrs (!hasSettings) {
    matchBlocks."*" = {
      forwardAgent = false;
      addKeysToAgent = "no";
      compression = false;
      serverAliveInterval = 0;
      serverAliveCountMax = 3;
      hashKnownHosts = false;
      userKnownHostsFile = "~/.ssh/known_hosts";
      controlMaster = "no";
      controlPath = "~/.ssh/master-%r@%n:%p";
      controlPersist = "no";
    };
    extraConfig = ''
      StrictHostKeyChecking accept-new

      # Local session: use this host's 1Password agent. Inside an SSH session
      # (SSH_CONNECTION set), use the forwarded agent via SSH_AUTH_SOCK.
      Match exec '[ -z "$SSH_CONNECTION" ] && [ -S ~/.1password/agent.sock ]'
        IdentityAgent ~/.1password/agent.sock

      # Forward the agent between all hosts (chains through nested sessions).
      Host laptop desktop server admin
        ForwardAgent yes

      # Full hostnames: desktop is on the tailnet; admin and the nodes are
      # only reachable via the homelab DNS. Those three have no `jrh`
      # account, so log in as jrhassistant.
      Host desktop
        HostName desktop.tailf337.ts.net
      Host admin
        HostName admin.homelab.internal
        User jrhassistant
      Host node1
        HostName node1.homelab.internal
        User jrhassistant
      Host node2
        HostName node2.homelab.internal
        User jrhassistant
    '';
  };
}
