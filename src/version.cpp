#include "version.hpp"

namespace flight {

Version version() { return {FLIGHT_VERSION_MAJOR, FLIGHT_VERSION_MINOR, FLIGHT_VERSION_PATCH}; }

}  // namespace flight
