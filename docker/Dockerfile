FROM ruby:4.0-trixie AS gems

COPY gem/ /src/gem/
WORKDIR /src/gem
RUN gem build xvcd.gemspec -o /tmp/xvcd.gem \
 && gem install --no-document --bindir /usr/local/bin duder \
 && gem install --no-document --bindir /usr/local/bin /tmp/xvcd.gem

FROM ruby:4.0-slim-trixie

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git gnupg nano procps tmux \
 && install -d -m 0755 /etc/apt/keyrings \
 && curl -fsSL https://downloads.claude.ai/keys/claude-code.asc \
      -o /etc/apt/keyrings/claude-code.asc \
 && test "$(gpg --show-keys --with-colons /etc/apt/keyrings/claude-code.asc \
      | awk -F: '$1 == "fpr" { print $10; exit }')" \
      = 31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE \
 && echo "deb [signed-by=/etc/apt/keyrings/claude-code.asc] https://downloads.claude.ai/claude-code/apt/stable stable main" \
      > /etc/apt/sources.list.d/claude-code.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends claude-code \
 && find /var/lib/apt/lists -mindepth 1 -delete

COPY --from=gems /usr/local/bundle /usr/local/bundle
COPY --from=gems /usr/local/bin/dude /usr/local/bin/eli /usr/local/bin/xvcd /usr/local/bin/

RUN groupadd --gid 1000 reader \
 && useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash reader \
 && install -d -o reader -g reader /home/reader/.claude

RUN git config --system user.name reader \
 && git config --system user.email reader@localhost \
 && git config --system --add safe.directory /work \
 && git config --system --add safe.directory /work/* \
 && git config --system init.defaultBranch main

COPY docker/start.rb /usr/local/lib/start.rb

ENV EDITOR=nano \
    CLAUDE_CONFIG_DIR=/home/reader/.claude
WORKDIR /work
EXPOSE 1999
ENTRYPOINT ["ruby", "/usr/local/lib/start.rb"]
CMD ["xvcd", "--container"]
