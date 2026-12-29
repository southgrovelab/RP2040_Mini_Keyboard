# Copyright 2026 Niclas Söderlund
# SPDX-License-Identifier: GPL-2.0-or-later

COMBO_ENABLE = yes

# Tangent för kort tryck på knapp 4, utan KC_ (F1, F2, F5, DEL ...).
# Välj vid kompilering: qmk compile -kb rppk -km default -e KEY4=F5
KEY4 ?= F2
OPT_DEFS += -DKEY4=KC_$(strip $(KEY4))
