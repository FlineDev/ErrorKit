import ErrorKit
import Testing

/// These tests mostly prove something at compile time: `catch` must accept a closure that touches actor-isolated state
/// or captures non-Sendable values. Without the inherited isolation, Swift 6 rejects both with "sending value of
/// non-Sendable type risks causing data races".
@Suite("Catching isolation")
struct CatchingIsolationTests {
   enum LoadError: Throwable, Catching {
      case caught(Error)

      var userFriendlyMessage: String { "Loading failed." }
   }

   final class Counter {
      var value = 0
   }

   actor Store {
      var count = 1

      func increment() async throws -> Int {
         try await LoadError.catch {
            try await Task.sleep(for: .zero)
            self.assertIsolated()
            self.count += 1
            return self.count
         }
      }
   }

   @Test
   func actorStateIsAccessible() async throws {
      let store = Store()
      #expect(try await store.increment() == 2)
   }

   @Test
   @MainActor
   func nonSendableCapturesStillWork() async throws {
      let counter = Counter()
      try await LoadError.catch {
         try await Task.sleep(for: .zero)
         MainActor.assertIsolated()
         counter.value += 1
      }
      #expect(counter.value == 1)
   }

   @Test(arguments: [false, true])
   func wrapsErrorsOnce(alreadyWrapped: Bool) async {
      struct Underlying: Error {}
      let underlying = Underlying()
      let thrown: any Error = alreadyWrapped ? LoadError.caught(underlying) : underlying
      do {
         try await LoadError.catch { () async throws -> Void in
            throw thrown
         }
         Issue.record("Expected catch to throw a LoadError.")
      } catch {
         switch error {
         case .caught(let wrapped):
            #expect(wrapped is Underlying)
         }
      }
   }
}
