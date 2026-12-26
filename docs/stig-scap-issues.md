# STIG and SCAP issues

Track verified scanner mismatches and outstanding findings for the Oracle Linux 9
minimal-lab image. The STIG is the standard: meet its stated requirements, or
log an exemption when a requirement cannot be achieved. An interpretation of
technical equivalence does not establish agreement with the standard. A passing
automated check is not a substitute for verifying the STIG requirement. Record
scanner mismatches and retain findings as open until resolved or an exemption is
approved and logged; do not imply an exemption has been granted.

## Open: AIDE database directive mismatch

- Profile: `xccdf_org.ssgproject.content_profile_stig`
- SCAP rule: `xccdf_org.ssgproject.content_rule_aide_build_database`
- Observed on: syslog-01, 2026-12-26, AIDE 0.19.2.
- The installed SCAP rule looks for `database=` in `/etc/aide.conf`. The image
  uses `database_in=file:@@{DBDIR}/aide.db.gz`; the baseline is created after
  cloud-init and exists at `/var/lib/aide/aide.db.gz`.
- A temporary `database=` line made the targeted SCAP check pass, but AIDE
  rejected that directive when the generated configuration was validated. Do
  not add it merely to clear the scan.
- Manual verification: check `927-aide-init.service`, confirm the baseline
  exists, and run `sudo aide --check`. Interpret its exit status and review
  reported changes; an integrity difference does not mean the baseline could
  not be read. On 2026-12-26, the check read the baseline and reported an
  expected change to `/var/log/audit/audit.log` (exit 4).
- Follow-up: retest after updating SCAP content or AIDE; document the result
  and retain manual evidence until the installed check recognizes the active
  configuration. If the stated requirement cannot be met, log an exemption;
  none has been recorded.

## Open: AIDE audit-tool scanner check

The prior scan failed `aide_check_audit_tools` while the image used an included
grouped rule. On 2026-12-26, individual entries in `/etc/aide.conf` for the
six audit utilities and `rsyslogd` passed a targeted SCAP test. The source
change is staged for a future image; rebuild and rescan to verify deployment.

## Deferred: audit and AIDE report notifications (TBD)

Notification and delivery of audit and AIDE report findings to designated
personnel are TBD. Defer this work and the related notification finding until
a usable notification system is in place. The AIDE daily systemd timer remains
configured; notification delivery is not yet established. This is an open
requirement, not an approved exemption; log an exemption if it cannot be met.

## Open: AIDE selection attributes

The last full scan also flagged FIPS hashes, ACLs and extended attributes.
Review the effective selections, including frequently changing logs, and
re-evaluate the updated image before classifying the remaining scanner results.

## Next-build AIDE validation

- Confirm cloud-init completes and `927-aide-init.service` initializes a
  nonempty `/var/lib/aide/aide.db.gz` on the clone.
- Run `sudo aide --config-check --config /etc/aide.conf` and verify the
  deployed audit-tool selections and the intended hash, ACL and extended
  attribute settings.
- Run `sudo aide --check`, review its exit status and reported changes, and
  distinguish expected changes to frequently written logs from unexpected
  changes. Do not automatically replace the baseline.
- Confirm `927-aide-check.timer` is enabled and has a next scheduled run.
- Run the targeted AIDE SCAP checks and record their results. Compare the
  baseline result with the documented directive mismatch and verify whether
  the individual audit-tool rules clear their finding.
- Review the remaining hash, ACL and extended-attribute findings against
  effective selections; record any scanner mismatches with evidence.
- Keep audit and AIDE report notification validation deferred until a usable
  notification system is available.
