Vagrant.configure("2") do |config|
  config.vm.box = "debian/bookworm64"

  # Disable synced folder
  config.vm.synced_folder ".", "/vagrant", disabled: false, type: "rsync"

  # For libvirt provider
  config.vm.provider :libvirt do |libvirt|
    libvirt.driver = "kvm"
    libvirt.uri = 'qemu:///system'
    libvirt.cpus = 4
    libvirt.memory = 4096
    libvirt.graphics_type = "spice"
    libvirt.graphics_ip = 0
    libvirt.graphics_port = 0
    libvirt.video_type = "virtio"
    libvirt.video_accel3d = true
  end

  config.vm.provision "shell", inline: <<-SHELL
    apt-get update
    apt-get install -y xfce4 xorg chromium
    apt-get install -y \
        xdotool \
        bc \
        scrot \
        xdg-utils \
        imagemagick \
        python3-numpy \
        python3-opencv
  SHELL
  config.vm.provision "shell", reboot: true, inline: <<-SHELL
    sudo systemctl set-default graphical.target
    sed -i "s/^#.*autologin-user=.*/autologin-user=vagrant" /etc/lightdm/lightdm.conf
  SHELL
end
