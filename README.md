# Yet Another Mercenary Exchange Finder
Small Proof of Concept automation script to find Mercenary Exchanges in Total Battle.

Requires `kvm` support and `virtio` with GPU passthrough enabled.

A small Debian VM is spawned, launches Total Battle in Browser and starts
searching for a specific object in the map (POC searching a Rare Crypt).

### Basic config
Adjust the configuration in the `finder.config` file
```
$ cat > finder.config <<EOF
USERNAME="user@domain"
PASSWORD="dont-remember-my-password"

# image lookup
SAMPLE_SCALE="50" # percent

# similarity threshould
# similarity <= 0.20 - high similarity - hard to find something
# similarity <= 0.30 - similar (object level needs to be the same)
# similarity <= 0.40 - enough similar (levels are ignored)
# similarity <= 0.50 - similar with most object levels
# similarity > 0.50 - extremely unpredictable

THRESHOULD=0.40
```

### Running
Spawning the virtual machine
```
$ vagrant up
```
After it is up, the script can be launched (to be automated):
```
$ vagrant ssh
$ cd /vagrant
$ export DISPLAY=:0
$ ./finder.sh
```
When it finds the required object, it pastes in Clan chat.

### TODO
- Automate several small steps
- Create "map queues"
    - workers can pickup a specific "quadrant" in the map, and scan;
- OCR implementation, to find to specific chats to paste the coords;
- many more that I can't think of now.
