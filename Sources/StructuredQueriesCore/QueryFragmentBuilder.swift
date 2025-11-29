/// A builder of query fragments.
///
/// This result builder is used by various query building methods, like ``Select/order(by:)`` and
/// ``Select/where(_:)-5pthx``, to conditionally introduce query fragments to a query.
@resultBuilder
public enum QueryFragmentBuilder<Clause> {
  public static func buildBlock(_ component: [QueryFragment]) -> [QueryFragment] {
    component
  }

  public static func buildEither(first component: [QueryFragment]) -> [QueryFragment] {
    component
  }

  public static func buildEither(second component: [QueryFragment]) -> [QueryFragment] {
    component
  }

  public static func buildOptional(_ component: [QueryFragment]?) -> [QueryFragment] {
    component ?? []
  }
}

extension QueryFragmentBuilder<Bool> {
  /// Support plain Bool expressions in result builders (Swift 6 compatibility).
  /// These are emitted as literal TRUE/FALSE fragments.
  public static func buildExpression(_ expression: Bool) -> [QueryFragment] {
    [QueryFragment(expression ? "TRUE" : "FALSE")]
  }

  /// Support optional Bool expressions; nil emits no fragments.
  public static func buildExpression(_ expression: Bool?) -> [QueryFragment] {
    guard let value = expression else { return [] }
    return [QueryFragment(value ? "TRUE" : "FALSE")]
  }

  public static func buildArray(_ components: [[QueryFragment]]) -> [QueryFragment] {
    components.map { $0.joined(separator: " AND ") }
  }

  public static func buildExpression(
    _ expression: some QueryExpression<Bool>
  ) -> [QueryFragment] {
    [expression.queryFragment]
  }

  public static func buildExpression(
    _ expression: some QueryExpression<some _OptionalPromotable<Bool?>>
  ) -> [QueryFragment] {
    [expression.queryFragment]
  }
}

extension QueryFragmentBuilder<()> {
  public static func buildExpression<each C: QueryExpression>(
    _ expression: (repeat each C)
  ) -> [QueryFragment] {
    Array(repeat each expression)
  }
}

extension QueryFragmentBuilder<any Statement> {
  public static func buildExpression(
    _ expression: some Statement
  ) -> [QueryFragment] {
    [expression.query]
  }

  public static func buildBlock(
    _ first: [QueryFragment],
    _ rest: [QueryFragment]...
  ) -> [QueryFragment] {
    first + rest.flatMap(\.self)
  }
}
