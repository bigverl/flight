// Startup code for the Cortex-M3 test image that runs under QEMU.

#include <cerrno>
#include <cstddef>
#include <cstdint>

// newlib's semihosting startup code. zeroes .bss, runs static constructors and calls main.
extern "C" void _start();

// The top of the stack. The link step defines it.
extern "C" std::uint32_t __stack;

// The chip reads its first two words at reset
// first word is the initial stack pointer
// second word is the address of the code to run
__attribute__((section(".vectors"), used)) const void* const kVectorTable[] = {
    &__stack,
    reinterpret_cast<const void*>(&_start),
};

// GoogleTest pulls in std::random_device, which asks newlib for this system call.
// chip has no entropy source, so it reports that the call is not supported.
extern "C" int _getentropy(void* /*buffer*/, std::size_t /*length*/) {
  errno = ENOSYS;
  return -1;
}
