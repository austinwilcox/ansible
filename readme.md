<!-- Improved compatibility of back to top link: See: https://github.com/othneildrew/Best-README-Template/pull/73 -->

<a id="readme-top"></a>

<br />
<div align="center">
<h3 align="center">Austins Ansible Playbooks</h3>

  <p align="center">
    Ansible playbooks to automate setup of Ubuntu machines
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

Only **Ubuntu** is supported, specifically **24.04 (noble)** and **26.04
(resolute)**. The playbook refuses to run on any other distro.

Please note that this has been moved to gitea, this is simply a mirror.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Built With [Ansible](https://docs.ansible.com/)

<!-- GETTING STARTED -->

## Getting Started

Run `install-ansible.sh`, which installs ansible from the official PPA.

### Prerequisites

An Ubuntu install with sudo.

### Running

`ansible-playbook local.yml --ask-become-pass`

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Testing

The playbook is exercised against clean Ubuntu 24.04 and 26.04 containers so that
rotted download URLs and renamed packages surface here rather than while setting
up a real machine. Everything runs under **podman**.

Locally:

```sh
./container-build.sh                          # 24.04, everything a container can satisfy
./container-build.sh --tags rust,node         # 24.04, scoped to a few tags
UBUNTU_VERSION=26.04 ./container-build.sh     # 26.04, everything
UBUNTU_VERSION=26.04 ./container-build.sh --tags gh
```

A bare run takes a while, since it includes the cargo builds.

### What a container cannot cover

`CONTAINER_SKIP_TAGS` in `Containerfile` is the single definition of what gets
skipped. These are **not** covered by CI, so
they still need testing on real hardware:

| Tags                                          | Why                                        |
| --------------------------------------------- | ------------------------------------------ |
| `snap`                                         | snapd needs a real init system             |
| `ufw`                                          | no netfilter in an unprivileged container  |
| `dotfiles`, `zettelkasten`, `disconnected`     | private repos; need an SSH key set up on the machine first |
| `i3`, `awesome`, `desktop-apps`, `nextcloud`, `kmonad`, `vial` | need a display, flatpak, or real input hardware |
| `neovim`                                       | the Lazy sync step needs the dotfiles      |

`snap` and `ufw` exist only as opt-out tags; they tag a single task each so a
container can skip it without skipping the rest of its file.

In GitHub Actions (`.github/workflows/ci.yml`):

- **lint** — `ansible-lint` plus `--syntax-check`, on every push
- **build** — one image per Ubuntu release, pushed to ghcr so the run jobs share it
- **smoke** — the container-safe tags, five buckets x two Ubuntu releases
- **idempotence** — runs `packages,git,tmux,opentofu,gh,trunkline,starship`
  twice per release and requires `changed=0` on the second pass
- **slow** — cargo and neovim source builds, weekly on a schedule

<!-- LICENSE -->

## License

Distributed under the GPL-3.0 license. See [LICENSE](./LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
