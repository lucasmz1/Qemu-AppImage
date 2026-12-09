#!/bin/bash
sudo apt install desktop-file-utils debootstrap schroot perl git wget xz-utils bubblewrap autoconf coreutils fakeroot curl git build-essential
wget -q "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage" -O appimagetool && chmod a+x appimagetool
wget -c -q "https://archive.archlinux.org/iso/"
cat index.html | tail -n 3 | awk '{print $2}' | cut -d "/" -f 1 | cut -d "\"" -f 2 | xargs -I {} -t  wget -r --no-parent -np -l 1 -A "*.zst" -erobots=off -P . "https://archive.archlinux.org/iso/{}/archlinux-bootstrap-x86_64.tar.zst"
find ${GITHUB_WORKSPACE} -name '*.zst' | xargs -I {} -t  mv {} ${GITHUB_WORKSPACE}
mkdir arch
tar xf archlinux-bootstrap-x86_64.tar.zst -C ./arch/
# criar no github uma nova pasta parao AppRun e demais arquivos.
cp /etc/resolv.conf -t ${GITHUB_WORKSPACE}/arch/root.x86_64/etc/ 
cp ${GITHUB_WORKSPACE}/files/mirrorlist -t ${GITHUB_WORKSPACE}/arch/root.x86_64/etc/pacman.d/
cp ${GITHUB_WORKSPACE}/files/pacman.conf -t ${GITHUB_WORKSPACE}/arch/root.x86_64/etc/
cd ${GITHUB_WORKSPACE}
sudo chroot ./arch/root.x86_64/ /usr/bin/bash -c "pacman -Syyu --noconfirm && pacman -S qemu-full jack2 gdk-pixbuf2 glycin --noconfirm && rm -rf /var/cache/pacman/pkg/* && exit"
cp ${GITHUB_WORKSPACE}/files/AppRun ${GITHUB_WORKSPACE}/arch/
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
git clone https://github.com/QaidVoid/glycin-ng.git
cd glycin-ng/src/
cargo build --release -p glycin-ng-c
cargo build --release -p glycin-ng-libglycin-shim
cd ..
sudo install -D -m 755 ./target/release/libglycin_ng.so ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/libglycin_ng.so
sudo install -D -m 755 ./target/release/libglycin_2.so ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/libglycin-2.so.0
sudo install -D -m 644 ./include/glycin_ng.h ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/include/glycin-ng/glycin_ng.h
sudo install -D -m 644 ./glycin-2-header ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/include/glycin-2/glycin.h
cd ${GITHUB_WORKSPACE}
# cp ${GITHUB_WORKSPACE}/files/libglycin_2.so ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/
# cp ${GITHUB_WORKSPACE}/files/libglycin_ng.so ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/
# mv ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/libglycin_2.so ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/libglycin-2.so
# ln -frs ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/libglycin-2.so ${GITHUB_WORKSPACE}/arch/root.x86_64/usr/lib/libglycin-2.so.0
chmod a+x ${GITHUB_WORKSPACE}/arch/AppRun
cp ${GITHUB_WORKSPACE}/files/qemu.png -t ${GITHUB_WORKSPACE}/arch/
ln ${GITHUB_WORKSPACE}/arch/qemu.png ${GITHUB_WORKSPACE}/arch/.DirIcon
cp ${GITHUB_WORKSPACE}/files/qemu.desktop -t ${GITHUB_WORKSPACE}/arch/
mv ${GITHUB_WORKSPACE}/arch/root.x86_64/ ${GITHUB_WORKSPACE}/arch/root/
find ${GITHUB_WORKSPACE}/arch/root/usr/bin/ -type f  strip {} +
find ${GITHUB_WORKSPACE}/arch/root/usr/lib/ -type f  strip {} \;
REPO="Qemu-AppImage"
TAG="continuous-universal"
UPINFO="gh-releases-zsync|$GITHUB_REPOSITORY_OWNER|$REPO|$TAG|*x86_64.AppImage.zsync"
export ARCH=x86_64 
./appimagetool --appimage-extract-and-run -u "$UPINFO" ./arch/
