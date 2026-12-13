# Releases

## Unreleased

  - Publish gems without RubyGems certificate signing, using Sigstore and GitHub provenance attestations instead. (v0.31.0 was never published, because RubyGems rejected the gem's certificate chain without signatures.)
  - Support Prism 2, which removed `ParseResult#attach_comments!`. Comments are now associated with definitions by decode itself, which works with both Prism 1.x and 2.x.
  - Fix `Language::Ruby::Code#extract` raising `ArgumentError` for method calls on receivers which can't be resolved to a reference (e.g. `@x.bar`, `"x".upcase`, `1.times`); such calls are now skipped.
  - Fix `Languages#freeze`, which previously did nothing; it now freezes the named and extension maps and returns `self`.
  - Remove the unused `Language::Ruby::Block` and `Language::Ruby::Function` definition classes (not created by the parser since the migration to Prism), along with other dead code including `Language::Reference#priority` and the broken `Language::Ruby::Method#convert(:attribute)`.
  - `RBS::Method#parameters` and `RBS::Method#keyword_arguments` now return the required positional parameters and the required/optional keywords of the generated signature, rather than a separate interpretation of the method definition (which made optional parameters nullable, wrapped `*rest` in `Array[T]` and `**options` in `Hash[Symbol, T]`, and ignored the definition when it had no parameters).
  - Fix tags which don't match their pattern (e.g. `@parameter x` without a type) adding a `String` or `nil` child to the documentation; the tag and all of its nested lines are now ignored.
  - Fix `Language::Ruby::Constant#qualified_name` (and `#nested_name`, `#inspect`), which previously ignored the constant's name (e.g. `Widget::::` instead of `Widget::SECONDS_PER_DAY`).
  - Fix methods defined inside `class << self` inheriting the `private`/`protected` visibility of the enclosing class; a singleton class body now starts public, and visibility changes inside it no longer leak out.
  - Fix `Language::Ruby::Definition#text` keeping the leading indentation of nested single-line definitions.
  - `Language::Ruby::Code#extract` now links constant paths such as `Outer::Inner` and `::Outer::Inner`.
  - Fix `Language::Reference#to_s` including the language object rather than its name (e.g. `{ruby Foo::Bar}`).
  - Fix the RBS generator dropping an anonymous keyword rest parameter (`**`), which is now emitted as `**untyped options`.

## v0.28.0

  - Add support for indexing methods inside `Struct.new` and `Data.define` assignment blocks.

## v0.27.0

    - Add `decode:documentation:markdown` bake task for generating LLM-optimized Markdown documentation.

## v0.26.0

  - Add support for `@example` pragmas in Ruby documentation comments.

## v0.25.0

  - Singleton classes are not relevant for coverage, so they are now ignored by the coverage reporter.

## v0.24.4

  - Add support for `@constant [Type] Description.` tags.
  - Add support for instance variable type inference from `@attribute` tags.
  - Add support for method visibility in RBS output.

## v0.24.0

### Introduce support for RBS signature generation

Decode now supports generating RBS type signatures from Ruby source code, making it easier to add type annotations to existing Ruby projects. The RBS generator analyzes your Ruby code and documentation to produce type signatures that can be used with tools like Steep, TypeProf, and other RBS-compatible type checkers.

To generate RBS signatures for your Ruby code, use the provided bake task:

``` bash
-- Generate RBS signatures for the current directory
$ bundle exec bake decode:rbs:generate .

-- Generate RBS signatures for a specific directory
$ bundle exec bake decode:rbs:generate lib/
```

The generator will output RBS declarations to stdout, which you can redirect to a file:

``` bash
-- Save RBS signatures to a file
$ bundle exec bake decode:rbs:generate lib/ > sig/generated.rbs
```

The RBS generator produces type signatures for:

  - **Classes and modules** with their inheritance relationships.
  - **Method signatures** with parameter and return types, or explicitly provide `@rbs` method signatures.
  - **Generic type parameters** from `@rbs generic` documentation tags.
  - **Documentation comments** as RBS comments.

## v0.23.5

  - Fix handling of `&block` arguments in call nodes.

## v0.23.4

  - Fix handling of definitions nested within `if`/`unless`/`elsif`/`else` blocks.
