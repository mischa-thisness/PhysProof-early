# Setup and scope

Codex AB phase channel worker; investigation ab-phase-channel-2026-10-17.
Base c53b41d9e0a0df767486af8e42fd31fe3a31be07 is the signed, submitted and
reviewed ab-visibility-2026-10-17 dependency, explicitly assigned by root.
Only AharonovBohmPhaseChannel.lean, its new validation bridge and this META
folder are claimed. No session assigned; session environment remains unset,
worker builds use LAKE_NO_EMIT=1. No lifecycle, publishing or canonical stores.
A private writable .lake was reflink-copied under the submitted donor's
.lake-build.lock. No shared writable cache link was introduced.

Goal: actual finite random-phase CPTP channel; constructive record isometry;
partial-trace equality for every density input and all path-only POVMs;
explicit nonzero-contrast control whose joint readout differs despite equal
path and record marginals. Joint access and the compared environment models
are explicit premises. A channel never determines a unique environment.
