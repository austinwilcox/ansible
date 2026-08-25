<!-- Improved compatibility of back to top link: See: https://github.com/othneildrew/Best-README-Template/pull/73 -->

<a id="readme-top"></a>

<br />
<div align="center">
<h3 align="center">Austins Ansible Playbooks</h3>

  <p align="center">
    Ansible playbooks to automate setup of Ubuntu and Arch (Omarchy) machines
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#built-with">Built With</a></li>
      </ul>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#installation">Running</a></li>
      </ul>
    </li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->

## About The Project

This is a simple ansible setup that allows me to grab a new machine, and automate my setup so that I can spend more time writing software than trying to rememember which software packages that I need to effectively work.

Supported targets:

- **Ubuntu** (24.04 / noble), via apt
- **Arch Linux**, via pacman plus `yay` for the handful of packages that only
  exist in the AUR
- **Omarchy**, which is Arch underneath. The playbook detects it and adjusts:
  `i3` and `awesome` are skipped (Omarchy is a Hyprland distro, and layering a
  second X11 window manager on it makes no sense), and `stow` is run in a mode
  that tolerates the `~/.config` files Omarchy already owns instead of aborting
  on the first collision.
- **macOS**, partially, via Homebrew

Please note that this has been moved to gitea, this is simply a mirror.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Built With [Ansible](https://docs.ansible.com/)

<!-- GETTING STARTED -->

## Getting Started

Run `install-ansible.sh`, which detects the package manager and installs
ansible either from the PPA (apt) or from the repos (pacman).

### Prerequisites

Nothing beyond a package manager and sudo. On Arch, `install-ansible.sh` also
pulls in `base-devel`, which the AUR builds need.

### Arch and the AUR

A few things have no Arch repo package -- Brave, screenkey, peek, Jellyfin Media
Player, and the apps that are snaps on Ubuntu. Those come from the AUR through
`yay`, which the playbook bootstraps itself if it is missing (Omarchy already
ships it).

`yay` builds as your user but shells out to `sudo pacman -U` to install what it
built, and under ansible there is no tty for that password prompt. So the
playbook installs a sudoers drop-in granting **NOPASSWD for `/usr/bin/pacman`
only**. If you would rather not widen sudo, run with
`-e aur_pacman_nopasswd=false` and install the AUR packages by hand; everything
else still works.

To skip the AUR entirely: `--skip-tags aur`.

### Running

`ansible-playbook local.yml --ask-become-pass --ask-vault-pass`

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Testing

The playbook is exercised against clean Ubuntu and Arch containers so that
rotted download URLs and renamed packages surface here rather than while setting
up a real machine. Everything runs under **podman**.

Locally:

```sh
./container-build.sh                          # Ubuntu, everything a container can satisfy
./container-build.sh --tags rust,node         # Ubuntu, scoped to a few tags
DISTRO=arch ./container-build.sh              # Arch, everything
DISTRO=arch ./container-build.sh --tags packages
```

A bare run takes a while, since it includes the cargo builds.

### What a container cannot cover

`CONTAINER_SKIP_TAGS` in `Containerfile` / `Containerfile.arch` is the single
definition of what gets skipped, per distro. These are **not** covered by CI, so
they still need testing on real hardware:

| Tags                                          | Why                                        |
| --------------------------------------------- | ------------------------------------------ |
| `snap`                                         | snapd needs a real init system             |
| `ufw`                                          | no netfilter in an unprivileged container  |
| `ssh`, `dotfiles`, `zettelkasten`, `disconnected` | private repos behind the vaulted SSH key |
| `i3`, `awesome`, `desktop-apps`, `nextcloud`, `kmonad` | need a display, flatpak, or real input hardware |
| `neovim`                                       | the Lazy sync step needs the dotfiles      |
| `aur` (Arch only)                              | makepkg builds are slow and hit AUR git every run |

`snap` and `ufw` exist only as opt-out tags; they tag a single task each so a
container can skip it without skipping the rest of its file.

Two more gaps specific to the Arch side:

- The image is **plain Arch, not Omarchy** -- there is no Omarchy base image, and
  its installer wants real hardware. So `is_omarchy` is false in CI and the
  Omarchy-only branches (skipping `i3`/`awesome`, the tolerant `stow`) are
  untested there.
- `systemd` tasks (enabling `docker.service`, the kmonad unit) report success in
  a container because ansible sees systemd is offline and no-ops. They are only
  really exercised on hardware.

In GitHub Actions (`.github/workflows/ci.yml`):

- **lint** — `ansible-lint` plus `--syntax-check`, on every push
- **build** — one image per distro, pushed to ghcr so the run jobs share it
- **smoke** — the container-safe tags, four buckets x two distros
- **idempotence** — runs `packages,git,tmux,opentofu` twice per distro and
  requires `changed=0` on the second pass
- **slow** — cargo and neovim source builds, weekly on a schedule

<!-- LICENSE -->

## License

Distributed under the GPL-3.0 license. See [LICENSE](./LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
