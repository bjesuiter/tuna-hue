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
  'Open Hue Bridges and run Verify Hue Bridge to' 'Open Hue Bridges Dev and run Verify Hue Bridge (Dev) to' \
  'Open Hue Bridges to add another' 'Open Hue Bridges Dev to add another' \
  'detail: "Philips Hue"' 'detail: "Philips Hue (Dev)"'

rewrite "$SCRIPT_INPUT_FILE_2" "$SCRIPT_OUTPUT_FILE_1" \
  '@objc(HueExtension)' '@objc(HueExtensionDev)' \
  '"Hue Control"' '"Hue Control Dev"' \
  'Search for Hue Bridges in' 'Search for Hue Bridges Dev in' \
  'or Verify Hue Bridge after' 'or Verify Hue Bridge (Dev) after' \
  '"hue.groups"' '"hue-dev.groups"' \
  '"Hue Rooms and Zones"' '"Hue Rooms and Zones Dev"' \
  '"hue.bridge-commands"' '"hue-dev.bridge-commands"' \
  '"hue.bridges"' '"hue-dev.bridges"' \
  '"Hue Bridges"' '"Hue Bridges Dev"' \
  '"Hue Bridge Commands"' '"Hue Bridge Commands Dev"' \
  '"hue.actions"' '"hue-dev.actions"' \
  '"Hue Groups"' '"Hue Groups Dev"' \
  '"Hue Actions"' '"Hue Actions Dev"'

rewrite "$SCRIPT_INPUT_FILE_3" "$SCRIPT_OUTPUT_FILE_2" \
  '"com.tuna.type.hue-group"' '"de.bjesuiter.tuna.type.hue-group-dev"' \
  'let location = "\(group.kind.label) · \(bridgeLabel)"' \
  'let location = "\(group.kind.label) · \(bridgeLabel) (Dev)"'
