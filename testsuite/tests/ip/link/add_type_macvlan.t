#!/bin/sh
# SPDX-License-Identifier: GPL-2.0

. lib/generic.sh

LOWER="$(rand_dev)"
NEW_DEV="$(rand_dev)"

ts_log "[Testing macvlan hostbridge flag]"

ts_ip "$0" "Add $LOWER dummy interface" link add dev $LOWER type dummy

# Kernels without the flag reject it.
if ! $IP link add link $LOWER name $NEW_DEV type macvlan mode bridge \
	hostbridge 2> /dev/null; then
	$IP link del dev $LOWER
	ts_skip
fi
$IP link del dev $NEW_DEV

for type in macvlan macvtap; do
	ts_ip "$0" "Add $NEW_DEV $type with flag hostbridge" \
		link add link $LOWER name $NEW_DEV type $type mode bridge \
		flag hostbridge

	ts_ip "$0" "Show $NEW_DEV $type" -d link show dev $NEW_DEV
	test_on "$type mode bridge hostbridge"

	ts_ip "$0" "Show $NEW_DEV $type as JSON" -d -j link show dev $NEW_DEV
	test_on '"hostbridge":true'

	ts_ip "$0" "Clear the flags of $NEW_DEV" \
		link set dev $NEW_DEV type $type flag null
	ts_ip "$0" "Show $NEW_DEV $type without hostbridge" \
		-d link show dev $NEW_DEV
	test_on "$type mode bridge"
	test_on_not "hostbridge"

	ts_ip "$0" "Set hostbridge on $NEW_DEV" \
		link set dev $NEW_DEV type $type hostbridge
	ts_ip "$0" "Show $NEW_DEV $type with hostbridge again" \
		-d link show dev $NEW_DEV
	test_on "hostbridge"

	ts_ip "$0" "Del $NEW_DEV $type" link del dev $NEW_DEV
done

ts_ip "$0" "Del $LOWER dummy interface" link del dev $LOWER
