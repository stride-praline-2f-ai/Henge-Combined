#!/usr/bin/env bash
set -euo pipefail

assets=$(mktemp -d)
tag=henge-combined-2026.12.11-preview.1
candidate_commit=

while IFS=$'\t' read -r variant run commit tree; do
    [[ "$variant" =~ ^(baseline|upstream-candidate|experimental)$ ]]
    [[ "$run" =~ ^[0-9]+$ && "$commit" =~ ^[0-9a-f]{40}$ && "$tree" =~ ^[0-9a-f]{40}$ ]]
    actual_commit=$(gh run view "$run" --json headSha --jq .headSha)
    [[ "$actual_commit" == "$commit" ]]
    job=$(gh run view "$run" --json jobs | jq -er --arg variant "$variant" '
        .jobs[] | select(.name == $variant and .conclusion == "success") | .databaseId')
    dest="$assets/$variant"
    mkdir -p "$dest"
    gh run download "$run" --name "Henge-$variant-ipa" --dir "$dest"
    gh run download "$run" --name "Henge-$variant-reports" --dir "$dest/reports"
    gh run view "$run" --job "$job" --log > "$dest/workflow.log"
    reports="$dest/reports/reports"
    grep -Fx "integration_commit=$commit" "$reports/source.txt"
    grep -Fx "engine_tree=$tree" "$reports/source.txt"
    test -s "$reports/tests.log"
    if [[ "$variant" == experimental ]]; then test -s "$reports/profiles.log"; fi
    test -s "$reports/henge-source.tar.gz"
    test -s "$reports/husk-source.tar.gz"
    test -s "$reports/integration-source.tar.gz"
    expected=$(awk 'NR == 1 {print $1}' "$reports/package.txt")
    [[ "$expected" =~ ^[0-9a-f]{64}$ ]]
    (cd "$dest" && printf '%s  Henge.ipa\n' "$expected" | sha256sum -c -)
    mv "$dest/Henge.ipa" "$assets/Henge-$variant.ipa"
    tar -C "$dest" -czf "$assets/Henge-$variant-reports-and-source.tar.gz" workflow.log reports
    if [[ "$variant" == upstream-candidate ]]; then
        candidate_commit=$commit
    fi
done < release/assets.tsv

test -s "$assets/Henge-baseline.ipa"
test -s "$assets/Henge-upstream-candidate.ipa"
test -n "$candidate_commit"
cp release/assets.tsv "$assets/SOURCE-REVISIONS.tsv"
(cd "$assets" && sha256sum -- *.ipa *.tar.gz SOURCE-REVISIONS.tsv > SHA256SUMS.txt)
gh release create "$tag" "$assets"/*.ipa "$assets"/*.tar.gz "$assets/SOURCE-REVISIONS.tsv" \
    "$assets/SHA256SUMS.txt" --target "$candidate_commit" --prerelease --latest=false \
    --title 'Henge Combined build preview 1' --notes-file release/NOTES.md
