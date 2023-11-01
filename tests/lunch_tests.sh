#!/usr/bin/env bash
# Copyright (C) 2022 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

source "$(dirname "$0")/../envsetup.sh"
set -e
unset TARGET_PRODUCT TARGET_RELEASE TARGET_BUILD_VARIANT
product=sdk_phone64_x86_64

function check_lunch
(
    local variant=$1
    shift
    echo "lunch $*"
    lunch "$@" >/dev/null
    [[ $TARGET_PRODUCT == "$product" && $TARGET_RELEASE == cur && $TARGET_BUILD_VARIANT == "$variant" ]]
)

function check_invalid_lunch
(
    if lunch "$@" >/dev/null 2>&1; then
        echo "lunch unexpectedly accepted: $*" >&2
        exit 1
    fi
)

check_lunch userdebug "$product"
check_lunch userdebug "$product" cur
check_lunch user "$product" cur user
check_lunch userdebug "$product-cur-userdebug"

check_invalid_lunch
check_invalid_lunch abc
check_invalid_lunch "$product-abc"
check_invalid_lunch "$product" cur invalid_variant
check_invalid_lunch "-cur-userdebug"
check_invalid_lunch "$product--userdebug"
check_invalid_lunch "$product-cur-"
check_invalid_lunch "$product-cur-userdebug-extra"
