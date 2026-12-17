# ref: <file:///etc/profile.d/flatpak-bindir.sh>
fish_add_path --path /var/lib/flatpak/exports/bin

# ref: <file:///etc/profile.d/intel-oneapi-mkl.sh>
set --global --export MKLROOT /opt/intel/oneapi/mkl/latest

# ref: <file:///etc/profile.d/vcpkg.sh>
set --global --export VCPKG_DISABLE_METRICS 1
set --global --export VCPKG_ROOT "$HOME/.local/share/vcpkg"
