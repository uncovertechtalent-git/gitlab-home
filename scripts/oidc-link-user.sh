#!/bin/sh
# Link an existing GitLab account to its identity at the OIDC provider, so the
# person's first single sign-on lands in that account instead of creating a
# new one (GitLab links by email only when told to, and this setup does not).
#   scripts/oidc-link-user.sh <gitlab username> <provider subject>
# The subject is the "sub" claim the provider sends for that person (Authentik
# with hashed user ids: the user's uid, see the authentik-home README).
set -eu
cd "$(dirname "$0")/.."
[ $# -eq 2 ] || { echo "usage: $0 <gitlab username> <subject>" >&2; exit 64; }
docker compose exec -T -e U="$1" -e S="$2" gitlab gitlab-rails runner '
u = User.find_by_username!(ENV["U"])
i = Identity.find_or_initialize_by(provider: "openid_connect", user: u)
i.extern_uid = ENV["S"]
i.save!
puts "linked #{u.username} to openid_connect"
'
