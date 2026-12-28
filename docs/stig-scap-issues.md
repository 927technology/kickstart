# STIG and SCAP issues

Track verified scanner mismatches and outstanding findings for the Oracle Linux 9
minimal-lab image. The STIG is the standard: meet its stated requirements, or
log an exemption when a requirement cannot be achieved. An interpretation of
technical equivalence does not establish agreement with the standard. A passing
automated check is not a substitute for verifying the STIG requirement. Record
scanner mismatches and retain findings as open until resolved or an exemption is
approved and logged; do not imply an exemption has been granted.

## Exception: V-271455 government login notice

- Requirement: `V-271455` / `OL09-00-000090` requires the exact Standard
  Mandatory DoD Notice and Consent Banner at command-line login.
- Exception approved by Chris on 2026-12-26: the 927 environment is not a DoD
  system. The government-specific notice would misrepresent ownership and
  authority, so the image uses a 927 Technology authorized-use and monitoring
  notice instead. This is an exception, not STIG compliance or a scanner false
  positive.
- Scope: 927 Oracle Linux 9 minimal-lab systems. The 927 notice is installed
  for local and SSH logins. SSH banner requirement `V-271487` also calls for
  the government notice; its separate compliance status requires review.
- Verification: rebuild the image and confirm the notice appears before local
  and SSH authentication. Record the scan result and retain this exception.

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
## Open: remaining findings from the 2026-12-26 syslog scan

The full scan of syslog-01 reported 143 failures before the subsequent source
changes. The scan report is `927-stig-report-20261226-rebuild.html`; source
changes are not proof of deployment or compliance. Rebuild and rescan before
closing findings. The separately approved V-271455 exception and deferred
notification decisions above remain in effect.

The staged baseline now includes the uncommon-protocol module blocks,
Bluetooth, cramfs and USB storage blocks, persistent network/kernel settings,
debug-shell and Ctrl-Alt-Del masks, a corrected PAM `su` path and SSH defaults.
Verify each corresponding result after deployment, including loaded module
state, effective per-interface sysctls and effective SSH settings for each
relevant user and group.

The remaining findings require further work. They include sudo
reauthentication and passwordless automation, GRUB password and boot arguments,
account and home-directory policies, smart cards and SSSD, USBGuard policy,
chrony, DNS, package signature checks, additional kernel controls, audit rules
and audit failure actions, remote log transport, and mail routing. Do not mark
these compliant or exempt without verification or an explicit exception.
Remote log receiving is intentional on syslog-01; assess that role separately.
The deferred audit and AIDE notification work remains open. Reconcile SSH
banner finding V-271487 with the approved V-271455 exception separately.

## User-designated not applicable: V-271610 CAC smart card driver

- Finding: `V-271610` / `OL09-00-000940`; the STIG requires the CAC smart card
  driver in the OpenSC configuration.
- Decision: Chris designated this finding not applicable on 2026-12-26 because
  smart cards are not in use in the 927 Oracle Linux 9 minimal-lab environment.
- The published check does not explicitly state a smart-card non-use
  exception; this is a documented local applicability decision, not an
  automated pass or a claim that the STIG itself grants an exception.
- Scope: 927 minimal-lab systems while smart card authentication is not used.
  Reassess this decision if smart cards are introduced or the applicable STIG
  guidance changes. The SCAP result remains unchanged in the original report.

## Open: V-271854 remote audit-log server authentication

- Finding: `V-271854` / `OL09-00-005015` requires authentication of the remote
  logging server when audit logs are offloaded via rsyslog.
- Owner: instance cloud-init configuration, as directed by Chris. The base
  image does not supply an instance-specific remote logging destination or
  its trust material.
- Status: open. The current syslog cloud-init configures log reception; it does
  not configure authenticated outbound audit-log transport. Do not treat this
  assignment as an implemented or verified control.
- Follow-up: configure the intended destination and certificate-based server
  authentication and encrypted transport in the applicable instance profile;
  verify the effective rsyslog configuration, certificate identity validation,
  and delivery of audit events before closing the finding.

## Open: V-271855 encrypted audit-log offloading

- Finding: `V-271855` / `OL09-00-005020` requires encryption when rsyslog
  transfers audit records to another system or medium.
- Owner: instance cloud-init configuration, as directed by Chris, alongside
  V-271854. The base image does not supply the instance-specific remote
  logging destination or trust material.
- Status: open. The current syslog cloud-init configures log reception; it does
  not configure encrypted outbound audit-log transport. This assignment is not
  evidence of an implemented or verified control.
- Follow-up: configure encrypted rsyslog transport and the required trust
  material in the applicable instance profile; verify the effective settings,
  encrypted connection and delivery of audit events before closing the finding.

## Open: SSSD configuration through cloud-init

The 2026-12-27 syslog-01 STIG scan reported these four SSSD checks as failed:

- `V-271494`: enable the SSSD service (`service_sssd_enabled`).
- `V-271608`: certificate status checking (`sssd_certificate_verification`).
- `V-271606`: certificate mapping (`sssd_enable_certmap`).
- `V-271607`: smart card support (`sssd_enable_smartcards`).

Chris assigned these findings to future instance cloud-init configuration.
They remain open; no SSSD configuration has been implemented or validated by
this assignment. Assess applicability and the identity-provider, certificate,
and smart-card requirements for each instance before implementation. The
V-271610 local applicability decision does not automatically change these
four findings or their SCAP results. Verify configuration and rescan before
closing them.
