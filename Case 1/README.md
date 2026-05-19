# Clone Helper – David Ferreiro López

## Goal

This helper performs a **shallow clone** of a remote Git repository inside a container **without modifying the container image** and **without installing packages**.

It satisfies the following constraints:

- Works in any container that has git installed
- No package installation
- No container image modification
- Compatible with Git versions newer than **1.8.1.4**
- Uses only POSIX `/bin/sh` (no Bash required)

---

## Files

- `clone.sh`: performs the shallow clone inside the container
- `run.sh`: mounts and runs `clone.sh` inside the container

Both scripts are POSIX compliant.

---

## Why `/bin/sh`

Many minimal container images (especially Alpine) **do not include Bash**.  
Using `/bin/sh` ensures:

- Maximum portability
- No dependency on shell features not available in BusyBox

---

## Clone Strategy

The clone uses `git clone --depth 1`, which:

- Fetches only the latest commit
- Avoids downloading full history
- Has been supported since Git 1.5, well below the 1.8.1.4 requirement

---

## How it works

`run.sh` mounts `clone.sh` into any container at runtime. The only requirement is that the container image has git installed.

---

## Running

Make scripts executable:

```sh
chmod +x clone.sh run.sh
```

Run:

```sh
./run.sh <image> <repo-url> <destination-folder>
```

Example:

```sh
./run.sh alpine/git https://github.com/daviidddd/test.git repo1
```

NOTE: The image is a parameter because is not being controlled, whoever runs this brings their own image with git preinstalled. `alpine/git` is used here for demonstration purposes.