# SSH Config.d

Drop per-host configs in `~/.ssh/config.d/` as `*.conf`.

Note: chezmoi deploys `~/.ssh/config` (from `private_config.tmpl`, which
carries `Include ~/.ssh/config.d/*.conf`), but
`defaults/.chezmoiignore.tmpl` ignores this directory. Create
`~/.ssh/config.d/` yourself.

Example:

```
Host bastion
  HostName bastion.example.com
  User your_user
  IdentityFile ~/.ssh/id_ed25519

Host internal-*
  ProxyJump bastion
```

## Hosts in chezmoi.toml

To have chezmoi write a host into `~/.ssh/config` without committing its
address or user, add it to `~/.config/chezmoi/chezmoi.toml`. The table name
is the `Host` pattern and each key is an ssh option:

```toml
[data.ssh_hosts."bastion bastion.example.com"]
HostName = "bastion.example.com"
User = "your_user"
IdentityFile = "~/.ssh/bastion"
IdentitiesOnly = "yes"
```

These hosts come before `config.d` and `Host *`, so their values win.
Run `chezmoi apply ~/.ssh/config` afterwards.

---

Made with ❤️ by [Sebastien Rousseau](https://sebastienrousseau.com)
