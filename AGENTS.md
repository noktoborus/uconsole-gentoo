# AGENTS

LANG   this file uses the notation below. keep writing it in this notation.
FORM   RULE <topic> = <value>        hard rule
       RULE <topic> : <predicate>    hard rule, predicate form
       WHY  <reason>                 why the rule exists
       THEN <action>                 what to do when the rule triggers
       EX+  <good example>
       EX-  <bad example>
       REF  <path>                   where to look
       EXC  <exception>              where a rule is broken, and on whose word
READ   RULE is binding. WHY is context, not negotiable. EX is literal.

## Overlay

RULE ebuild.keywords : new ebuilds use `KEYWORDS="amd64 arm64"`
EXC  the user explicitly asks for different keywords
EXC  do not add a platform's keyword if the package does not apply to
     that platform
EX+  the Raspberry Pi kernel uses `KEYWORDS="arm64"`
RULE kernel.files : each kernel release has its own patches and configs
THEN keep the old release buildable while its ebuild is present
RULE kernel.version : use the Linux release without a date
THEN start each release without a revision; use -r1, -r2 and so on for updates
RULE kernel.virtual : the source kernel and virtual/dist-kernel use the same PVR
RULE profiles.flags : use.local.desc lists the local flags from metadata.xml
RULE checks.portage : run package checks on a Gentoo system with its main tree

## Plans

RULE plans.place : deferred work is on the branch `plans`
