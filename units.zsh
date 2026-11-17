#!/usr/bin/env zsh

set -e
set -u

enabled=()
disabled=()

command -v systemctl >/dev/null 2>&1 || exit 0

enabled+=('lightdm')
enabled+=('numlock')
enabled+=('cups')
enabled+=('sshd')
enabled+=('systemd-resolved')
enabled+=('nftables')
enabled+=('bluetooth')
enabled+=('paccache.timer')
enabled+=('fstrim')
enabled+=('fstrim.timer')
enabled+=('systemd-timesyncd')
enabled+=('systemd-oomd')
enabled+=('tailscaled')

if [[ -e /etc/xdg/reflector/reflector.conf ]]; then
  enabled+=('reflector')
fi

if [[ -e /etc/ddclient/ddclient.conf ]]; then
  enabled+=('ddclient')
fi

if [[ -e /etc/samba/smb.conf ]]; then
  enabled+=('smbd')
fi

if [[ -e /etc/nginx/nginx.conf ]]; then
  enabled+=('nginx')
fi

if (pacman -Q bumblebee &>/dev/null); then
  enabled+=('bumblebeed')
fi

if (pacman -Q open-vm-tools &>/dev/null); then
  enabled+=('vmtoolsd')
fi

if [[ $(hostname) == 'Sleipnir' || $(hostname) == 'Fenrir' || $(hostname) == 'Frigg' ]]; then
  enabled+=('systemd-networkd')
elif [[ $(hostname) == 'Freyja' ]]; then
  enabled+=('systemd-networkd')
elif [[ $(hostname) == 'Gungnir' ]]; then
  enabled+=('iwd')
  enabled+=('systemd-networkd')
fi

for unit in $enabled; do
  echo "[Enable] $unit"
  sudo -S systemctl enable $unit
done

for unit in $disabled; do
  echo "[Disable] $unit"
  sudo -S systemctl disable $unit
done

# Use the local stub so resolved retains split-DNS routing (including Tailscale).
sudo -S ln -s -f -n /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

exit
