#include "version.hpp"

#include <gtest/gtest.h>

// Test to determine if project version matches
TEST(Version, MatchesProjectVersion) {
  const flight::Version v = flight::version();
  EXPECT_EQ(v.major, 0);
  EXPECT_EQ(v.minor, 3);
  EXPECT_EQ(v.patch, 0);
}