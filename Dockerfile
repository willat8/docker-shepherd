FROM debian:trixie-slim

COPY shepherd /

RUN --mount=src=shepherd.expect,dst=/shepherd.expect \
    groupadd -g 999 shepherd \
 && useradd -u 999 -g shepherd -m -s /bin/sh shepherd \
 && ln -sfv /usr/share/zoneinfo/Australia/Sydney /etc/localtime \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates \
    tzdata \
    libxml-simple-perl \
    libalgorithm-diff-perl \
    liblocale-codes-perl \
    libdata-dumper-simple-perl \
    libdate-manip-perl \
    libobject-tiny-perl \
    liblist-compare-perl \
    libdatetime-format-strptime-perl \
    libhtml-parser-perl \
    libxml-dom-perl \
    libarchive-zip-perl \
    libio-string-perl \
    libxmltv-perl \
    xmltv-util \
    libsort-versions-perl \
    libjson-perl \
    libjson-xs-perl \
    expect \
 && su shepherd -c "/shepherd.expect \
 && /home/shepherd/.shepherd/applications/shepherd/shepherd --component-set augment_timezone:timeoffset=Auto \
 && /home/shepherd/.shepherd/applications/shepherd/shepherd --component-set shepherd:output=output.xmltv:nolog:noautorefresh" \
 && rm -f /shepherd \
 && apt-get purge -y --auto-remove expect \
 && dpkg-query -Wf '${Package}\n' \
      'e2fsprogs*' 'libx11*' 'libxcb*' 'libtk*' 'tcl*' 'tk*' \
    2>/dev/null | xargs -r dpkg -P --force-depends --force-remove-protected \
 && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* /tmp/* /var/tmp/* \
           /usr/share/doc/* /usr/share/man/* \
 && find /usr/share/locale -mindepth 1 -maxdepth 1 ! -name 'en*' ! -name 'locale.alias' -exec rm -rf {} +

ENV TZ=Australia/Sydney \
    LANG=C.UTF-8

USER shepherd

# Note 9Gem HD still broken so using just 9Gem for now

ENTRYPOINT ["/home/shepherd/.shepherd/applications/shepherd/shepherd"]

