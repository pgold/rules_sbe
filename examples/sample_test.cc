
#include "examples/demo_cpp/rules_sbe_demo/MessageHeader.h"
#include "examples/demo_cpp/rules_sbe_demo/Sample.h"
#include "examples/demo_cpp/rules_sbe_demo/Side.h"
#include "examples/demo_cpp/rules_sbe_demo/VarStringEncoding.h"

#include <array>
#include <cmath>
#include <cstring>
#include <iostream>
#include <string>

// Buffer size: MessageHeader (8) + Sample block (32)
//              + symbol data + safety margin.
constexpr std::size_t BUFFER_SIZE = 8 + 32 + 256;

int main()
{
  // Round-trip test: encode a Sample message and decode it back.
  std::array<char, BUFFER_SIZE> buffer {};

  // Encode.
  rules_sbe_demo::Sample sample;
  sample.wrapAndApplyHeader(buffer.data(), 0, buffer.size());

  sample
      .flag('A')
      .count(42)
      .price(-1234567890123LL)
      .quantity(9876543210987ULL)
      .ratio(3.14159f)
      .amount(2.718281828459045)
      .side(rules_sbe_demo::Side::Buy)
      // "TestSymbol" is 10 characters.
      .putSymbol("TestSymbol", 10);

  // Decode.
  rules_sbe_demo::Sample decoded;
  decoded.wrapForDecode(
      buffer.data(),
      rules_sbe_demo::MessageHeader::encodedLength(),
      sample.sbeBlockLength(),
      sample.sbeSchemaVersion(),
      buffer.size());

  // Verify all fields match,
  if (decoded.flag() != sample.flag()) {
    std::cerr << "flag mismatch" << std::endl;
    return 1;
  }
  if (decoded.count() != sample.count()) {
    std::cerr << "count mismatch" << std::endl;
    return 1;
  }
  if (decoded.price() != sample.price()) {
    std::cerr << "price mismatch" << std::endl;
    return 1;
  }
  if (decoded.quantity() != sample.quantity()) {
    std::cerr << "quantity mismatch" << std::endl;
    return 1;
  }
  if (decoded.ratio() != sample.ratio()) {
    std::cerr << "ratio mismatch" << std::endl;
    return 1;
  }
  if (decoded.amount() != sample.amount()) {
    std::cerr << "amount mismatch" << std::endl;
    return 1;
  }
  if (decoded.sideRaw() != sample.sideRaw()) {
    std::cerr << "sideRaw mismatch" << std::endl;
    return 1;
  }

  sample.sbeRewind();
  std::string decoded_symbol = decoded.getSymbolAsString();
  std::string sample_symbol = sample.getSymbolAsString();
  if (decoded_symbol != sample_symbol) {
    std::cerr << "symbol mismatch: got '" << decoded_symbol << "' expected '"
              << sample_symbol << "'" << std::endl;
    return 1;
  }

  return 0;
}
