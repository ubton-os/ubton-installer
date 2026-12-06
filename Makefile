PACKAGE := ubton-installer
VERSION ?= 1.0.0

.PHONY: all build check clean install

all: build

build:
	dpkg-buildpackage -b -us -uc

check:
	python3 -c 'import glob, yaml; [yaml.safe_load(open(f)) for f in glob.glob("files/etc/calamares/**/*.conf", recursive=True) + ["files/etc/calamares/settings.conf", "files/etc/calamares/branding/ubton/branding.desc"]]'
	shellcheck files/usr/bin/ubton-installer debian/postinst
	test -s files/etc/calamares/settings.conf
	test -s files/etc/calamares/branding/ubton/branding.desc
	test -s files/etc/calamares/branding/ubton/stylesheet.qss
	@echo "installer config ok"

install: build
	sudo apt-get install -y ../$(PACKAGE)_$(VERSION)-1_all.deb

clean:
	dh_clean || true
	rm -rf debian/.debhelper debian/$(PACKAGE) debian/files \
	       debian/debhelper-build-stamp debian/*.substvars debian/*.debhelper.log
