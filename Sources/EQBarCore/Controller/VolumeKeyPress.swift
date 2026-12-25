/// Follows one volume key from press to release when EQBar takes only part of it: held down, the key can
/// come out of the boost and go on into the device's own volume, or the other way round.
public struct VolumeKeyPress {
  public enum Delivery: Equatable {
    case take, pass
    /// Pass a repeat on as a fresh press. Nobody else has seen this press begin, and apps that replace
    /// macOS's volume display leave a repeat they don't know to macOS, which then shows its own.
    case passAsNew
  }

  private var taken = false
  private var passed = false

  public init() {}

  public mutating func down(isRepeat: Bool, taking: Bool) -> Delivery {
    if !isRepeat { taken = false; passed = false }
    if taking { taken = true; return .take }
    defer { passed = true }
    return isRepeat && taken && !passed ? .passAsNew : .pass
  }

  /// Whoever saw the key go down also needs to see it come up.
  public func up() -> Delivery { taken && !passed ? .take : .pass }
}
