#pragma once

#include <cstdint>

// create flight namespace
namespace flight {
struct Version {
  std::uint8_t major;
  std::uint8_t minor;
  std::uint8_t patch;
};

Version version();
}  // namespace flight