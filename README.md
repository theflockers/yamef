# Yet Another Mercenary Exchange Finder
Small Proof of Concept automation script to find Mercenary Exchanges in Total Battle.

Requires `kvm` support and `virtio` with GPU passthrough enabled.

A small Debian VM is spawned, launches Total Battle in Browser and starts
searching for a specific object in the map (POC searching a Rare Crypt).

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
