#include "version.hpp"

#include <gtest/gtest.h>

// The library reports the version set in the CMake project() call.
TEST(Version, MatchesProjectVersion) {
  const flight::Version v = flight::version();
  EXPECT_EQ(v.major, FLIGHT_VERSION_MAJOR);
  EXPECT_EQ(v.minor, FLIGHT_VERSION_MINOR);
  EXPECT_EQ(v.patch, FLIGHT_VERSION_PATCH);
}