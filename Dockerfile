FROM ruby:4.0.1-alpine

WORKDIR /app

COPY . .

RUN apk update \
    && apk --no-cache --update add build-base

# Install Linux packages
RUN apk add --no-cache \
    dpkg \
    dumb-init \
    iptables \
    wireguard-tools \
    curl

# iptables on the nftables backend (Alpine's default). The legacy backend
# needs the host kernel's legacy NAT module (iptable_nat), which newer hosts
# such as Ubuntu 26.04 no longer load, and a container cannot load modules:
# wg-quick's PostUp then fails and it deletes wg0. nf_tables is what the host
# already runs for Docker, so nothing has to change on the host.
# Checked by the link target, not `iptables --version`: that talks to the
# kernel, which fails under emulation when building for another architecture.
RUN readlink -f /usr/sbin/iptables | grep -q xtables-nft-multi \
    && readlink -f /usr/sbin/ip6tables | grep -q xtables-nft-multi

RUN bundle config set without 'development rerun test'

RUN bundle install

CMD ["puma", "-C", "config/puma.rb"]
