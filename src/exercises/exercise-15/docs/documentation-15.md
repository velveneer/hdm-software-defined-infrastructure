# Partitions And Mounting

## Technical Background

Cloud volumes in cloud environments such as Hetzner are virtual block devices that can be dynamically attached to a virtual machine. They can be automatically mounted, partitioned, and formatted with different file systems. In Linux, storage devices are represented as `/dev/sdX`, and partitions as `/dev/sdXn`. Mounting is the process of attaching a file system (ext4, xfs, etc.) to a directory tree so that files become accessible. Persistent mounts are typically defined in `/etc/fstab`.

In this exercise, you extend a Terraform configuration with an attached volume, manually explore partitions using `fdisk`, create multiple file systems, and configure persistent mounts via `/etc/fstab`. A known bug in Hetzner’s volume automount feature requires triggering `udevadm` to detect the device after creation.

!!! note
    Unlike previous exercises, most of the partitioning and mounting steps are **manual** and not automated in Terraform. This is intentional to give hands-on experience with Linux storage management.

## Solution

### Prerequisits

Create a `main.tf`, `outputs.tf`, `/tpl/*` `variables.tf`, `networks.tf`,`providers.tf` and `secrets.auto.tfvars` like in [14 Solving Known Host Quirk](../../exercise-14/docs/documentation-14.md).

### Add an additional volume using Terraform

1. Create a file `volumes.tf` that contains:
```terraform
resource "hcloud_volume" "volume01" {
  name      = "volume1"
  size      = 10
  location = "hel1"
  server_id = hcloud_server.web.id
  automount = true
  format    = "xfs"
}
```

2. Output the volume device by adding this to `outputs.tf`:

```terraform
output "volume_device" {
    value = hcloud_volume.volume01.linux_device
}
```

3. Apply configuration:

```bash
terraform init
terraform apply
```

4. Reboot the server :

```bash
sudo reboot
```

!!! Info
    Needed due to Hetzner automount bug.

5. Validate the mount after reboot:
   
```bash
df -h
```

!!! Fail
    Your volume probably doesn't show up in the list. This is due the automount Hcloud bug.

!!! Warning 
    Automount doesn't work when a server is recreated with with Hetzner

!!! Info
    If the volume does not show up, add this to `userData.yml`:

    ```
    - udevadm trigger -c add -s block -p ID_VENDOR=HC --verbose -p ID_MODEL=Volume
    ```

### Unmounting the Volume

1. Change into the mount directory:

```bash
cd /mnt/HC_Volume_...
```

2. Try unmounting:

```bash
sudo umount /mnt/HC_Volume_...
```

!!! Fail
    You will see:

    ```
    umount: target is busy.
    ```

3. Change to `/` and unmount again:

```bash
cd /
sudo umount /mnt/HC_Volume_...
```

!!! Success
    Unmounting should be possible.

### Partitioning a Volume

1. Identify the device:

```bash
lsblk
```

!!! Success
    Output: usually `/dev/sdb`

2. Create two partitions:

```bash
sudo fdisk /dev/sdb
```

!!! Info
    In `fdisk`:
    - Press `n` → new partition
    - `p` → primary
    - Partition 1 → `+5G`
    - Partition 2 → default remaining size
    - Press `t` → set type → `83` (Linux)
    - Press `w` → write changes

3. Check results:

```bash
sudo fdisk -l /dev/sdb
```

!!! Success
    Should show `/dev/sdb1` and `/dev/sdb2`.

### Create File System

1. Create ext4 on the first partition:
   
```bash
sudo mkfs -t ext4 /dev/sdb1
```

2. Create xfs on the second partition:

```bash
sudo mkfs -t xfs /dev/sdb2
```

### Mount Manually

1. Create mount points:
   
```bash
sudo mkdir /disk1 /disk2
```

2. Mount partitions:

```bash
sudo mount /dev/sdb1 /disk1
```

3. Use `blkid` to get the UUID of the second partition:

```bash
sudo blkid /dev/sdb2
```

!!! Success
    Output: /dev/sdb2: UUID=""

4. Test with files:

```bash
sudo touch /disk1/testfile
ls /disk1
```

!!! Success
    Output should show `testfile`

5. Unmount both and show content:

```bash
sudo umount /disk1 /disk2
ls -l /disk1
```

!!! Fail
    `testfile` shouldn't show up anymore

### Persistent Mounting for Partition 

1. Get UUID of second partition:

```bash
sudo blkid /dev/sdb2
```

2. Edit `/etc/fstab`:

```text
/dev/sdb1   /disk1  ext4  defaults,nofail  0  2
UUID=<uuid> /disk2  xfs   defaults,nofail  0  2
```

3. Test:

```bash
sudo mount -a
```

4. Reboot:

```bash
sudo reboot
```

5. Validate:

```bash
df -h
```

!!! success
    Both partitions are now mounted automatically on boot and ready for use.

!!! Warning
    - When automount is true you may still require a reboot.
    - `fstab` mistakes can break boot; always use `nofail`.
    - Ensure you are not inside a mount point before unmounting.
    - Make sure you're using the right `server_id`.

## Related Links

[Terraform Hetzner Docs](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs)

[Terraform Outputs](https://developer.hashicorp.com/terraform/language/values/outputs)

[Hcloud Terraform Automount Bug](https://github.com/hetznercloud/terraform-provider-hcloud/issues/473#issuecomment-971535629-permalink)

[Hcloud Volumes](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/volume#linux_device-1)

[Linux CLI](https://man7.org/linux/man-pages/man1/cd.1p.html)

