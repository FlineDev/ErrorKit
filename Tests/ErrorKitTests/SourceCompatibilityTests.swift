import ErrorKit
import Testing

@Suite("Source compatibility")
struct SourceCompatibilityTests {
   enum ProbeError: Error, Catching {
      case caught(Error)
   }

   struct ProbeFailure: Throwable {
      var userFriendlyMessage: String { "Operation failed." }
   }

   @Test
   func asyncCatchFunctionReference() async throws {
      let wrapper: (() async throws -> Int) async throws(ProbeError) -> Int = ProbeError.catch
      let value = try await wrapper { 42 }
      #expect(value == 42)
   }

   @Test
   func errorChainFormatterFunctionReferences() {
      let labeled: (any Error) -> String = ErrorKit.errorChainDescription(for:)
      let unapplied = ErrorKit.errorChainDescription
      let failure = ProbeFailure()
      let expected = """
         ProbeFailure [Struct]
         └─ userFriendlyMessage: "Operation failed."
         """
      #expect(labeled(failure) == expected)
      #expect(unapplied(failure) == expected)
   }
}
