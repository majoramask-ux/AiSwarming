# PXVIRT Pi 5 Doctor

A small, read-only diagnostic script for a Raspberry Pi 5 running PXVIRT. It
collects the details that are useful when checking a host or asking for help:
hardware and OS identity, kernel and package versions, storage and memory,
network interfaces, temperatures, and common Proxmox/PXVIRT service and guest
status.

PXVIRT is a community port; this project is an independent helper and is not
affiliated with or endorsed by Proxmox Server Solutions GmbH or the PXVIRT
maintainers.

## Run

On the Pi, clone this repository and run:

```sh
git clone https://github.com/majoramask-ux/AiSwarming.git
cd AiSwarming
bash scripts/pxvirt-pi5-doctor.sh
```

The script does not install packages, change settings, start or stop services,
or send collected information anywhere. It can be run without root; some
commands may show less detail unless run with appropriate permissions. Review
the output before posting it publicly, since hostnames, IP addresses, and
storage names may be sensitive.

Use `bash scripts/pxvirt-pi5-doctor.sh --help` to see the usage options.

## What it checks

- Raspberry Pi model, OS release, kernel, and CPU architecture
- PXVIRT/Proxmox version, when `pveversion` is installed
- Memory, filesystem capacity, block devices, and network interfaces
- Temperature and throttling status when supported by the host
- Common Proxmox services, storage pools, and VM/LXC listings

Missing optional utilities are reported and skipped. The script is designed
for Linux hosts; it does not attempt to install or repair PXVIRT.

## Contributing

Bug reports and improvements are welcome. Please include the script output
relevant to the issue, after removing any private host or network details.
