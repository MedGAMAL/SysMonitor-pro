Vagrant.configure("2") do |config|
  config.vm.box = "generic/centos9s"
  config.vm.hostname = "sysmonitor-pro"
  config.vm.network "private_network", ip: "192.168.58.10"
  config.vm.synced_folder ".", "/opt/SysMonitor-Pro", create: true

  config.vm.provider "virtualbox" do |vb|
    vb.memory = 1024
    vb.cpus = 1
  end

  # Provision initial (packages + permissions)
  config.vm.provision "shell", inline: <<-SHELL
    set -euo pipefail
    dnf -y update
    dnf -y install sysstat net-tools iproute nmap lsof jq curl wget tar gzip which procps-ng ncurses nc
    # Activer collecte sysstat (si désactivée)
    if grep -q '^ENABLED="false"' /etc/sysconfig/sysstat 2>/dev/null; then
      sed -i 's/^ENABLED="false"/ENABLED="true"/' /etc/sysconfig/sysstat
      systemctl enable --now sysstat || true
    fi
    mkdir -p /opt/SysMonitor-Pro/logs /opt/SysMonitor-Pro/reports
    chown vagrant:vagrant /opt/SysMonitor-Pro/logs /opt/SysMonitor-Pro/reports
    echo "[Provision] Base environment ready."
  SHELL
end