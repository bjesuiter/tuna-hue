#!/bin/bash
set -euo pipefail

# Compile the current inner sources with Dev identities. Catch upstream renames
# at build time so a stale substitution cannot bring Store IDs into the Dev build.
rewrite() {
  /usr/bin/perl -e '
    use strict;
    use warnings;
    my ($source, $output) = splice @ARGV, 0, 2;
    open my $input, "<", $source or die "$source: $!\n";
    local $/;
    my $text = <$input>;
    while (@ARGV) {
      my ($from, $to) = splice @ARGV, 0, 2;
      $text =~ s/\Q$from\E/$to/g or die "$source: expected to find $from\n";
    }
    open my $generated, ">", $output or die "$output: $!\n";
    print {$generated} $text;
    close $generated or die "$output: $!\n";
  ' "$@"
}

rewrite "$SCRIPT_INPUT_FILE_1" "$SCRIPT_OUTPUT_FILE_0" \
  'first ? "Connect First Hue Bridge" : "Add Hue Bridge"' \
  'first ? "Connect First Hue Bridge (Dev)" : "Add Hue Bridge (Dev)"' \
  'title: "Verify Hue Bridge"' 'title: "Verify Hue Bridge (Dev)"' \
  'title: "Manage Hue Bridges"' 'title: "Manage Hue Bridges (Dev)"' \
  'Run Verify Hue Bridge to' 'Run Verify Hue Bridge (Dev) to' \
  'detail: "Philips Hue"' 'detail: "Philips Hue (Dev)"'

rewrite "$SCRIPT_INPUT_FILE_2" "$SCRIPT_OUTPUT_FILE_1" \
  '@objc(HueExtension)' '@objc(HueExtensionDev)' \
  '"Hue Control"' '"Hue Control Dev"' \
  'run Verify Hue Bridge in' 'run Verify Hue Bridge (Dev) in' \
  '"hue.groups"' '"hue-dev.groups"' \
  '"hue.actions"' '"hue-dev.actions"' \
  '"Hue Groups"' '"Hue Groups Dev"' \
  '"Hue Actions"' '"Hue Actions Dev"'

rewrite "$SCRIPT_INPUT_FILE_3" "$SCRIPT_OUTPUT_FILE_2" \
  '"com.tuna.type.hue-group"' '"de.bjesuiter.tuna.type.hue-group-dev"' \
  'let location = "\(group.kind.label) · \(bridgeLabel)"' \
  'let location = "\(group.kind.label) · \(bridgeLabel) (Dev)"'
