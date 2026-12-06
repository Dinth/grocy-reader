"""Grocy Reader helpers: plain C++ (dates, search, offline queue) for grocy-reader.yaml.

Packaged as an external component so it can be fetched from GitHub together with the
firmware: ESPHome looks for `includes:` files next to the local config, not in a remote
package. Loading the component (`grocy_helpers:` in the config) is enough; ESPHome adds
grocy_helpers.h to the generated code by itself.
"""

import esphome.config_validation as cv

CODEOWNERS = []
CONFIG_SCHEMA = cv.Schema({})


async def to_code(config):
    pass
