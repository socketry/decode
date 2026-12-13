# Decode

A Ruby code analysis tool and documentation generator.

[![Development Status](https://github.com/socketry/decode/workflows/Test/badge.svg)](https://github.com/socketry/decode/actions?workflow=Test)

## Motivation

As part of my effort to build [better project documentation](https://github.com/socketry/utopia-project), I needed a better code analysis tool. While less featured than some of the more mature alternatives, this library focuses on the needs of documentation generation, including speed, cross-referencing and (eventually) multi-language support.

## Usage

Please see the [project documentation](https://socketry.github.io/decode/) for more details.

  - [Getting Started](https://socketry.github.io/decode/guides/getting-started/index) - This guide explains how to use `decode` for source code analysis.

  - [Documentation Coverage](https://socketry.github.io/decode/guides/documentation-coverage/index) - This guide explains how to test and monitor documentation coverage in your Ruby projects using the Decode gem's built-in bake tasks.

  - [Extract Symbols](https://socketry.github.io/decode/guides/extract-symbols/index) - This example demonstrates how to extract symbols using the index. An instance of ruby:`Decode::Index` is used for loading symbols from source code files. These symbols are available as a flat list and as a trie structure. You can look up specific symbols using a reference using ruby:`Decode::Index#lookup`.

  - [Ruby Documentation](https://socketry.github.io/decode/guides/ruby-documentation/index) - This guide covers documentation practices and pragmas supported by the Decode gem for documenting Ruby code. These pragmas provide structured documentation that can be parsed and used to generate API documentation and achieve complete documentation coverage.

## Releases

Please see the [project releases](https://socketry.github.io/decode/releases/index) for all releases.

### v0.31.1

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

### v0.28.0

  - Add support for indexing methods inside `Struct.new` and `Data.define` assignment blocks.

### v0.27.0

    - Add `decode:documentation:markdown` bake task for generating LLM-optimized Markdown documentation.

### v0.26.0

  - Add support for `@example` pragmas in Ruby documentation comments.

### v0.25.0

  - Singleton classes are not relevant for coverage, so they are now ignored by the coverage reporter.

### v0.24.4

  - Add support for `@constant [Type] Description.` tags.
  - Add support for instance variable type inference from `@attribute` tags.
  - Add support for method visibility in RBS output.

### v0.24.0

  - [Introduce support for RBS signature generation](https://socketry.github.io/decode/releases/index#introduce-support-for-rbs-signature-generation)

### v0.23.5

  - Fix handling of `&block` arguments in call nodes.

### v0.23.4

  - Fix handling of definitions nested within `if`/`unless`/`elsif`/`else` blocks.

## Contributing

We welcome contributions to this project.

1.  Fork it.
2.  Create your feature branch (`git checkout -b my-new-feature`).
3.  Commit your changes (`git commit -am 'Add some feature'`).
4.  Push to the branch (`git push origin my-new-feature`).
5.  Create new Pull Request.

### Running Tests

To run the test suite:

``` shell
bundle exec sus
```

### Making Releases

To make a new release:

``` shell
bundle exec bake gem:github:release:patch # or minor or major
```

See [bake-gem-github](https://github.com/socketry/bake-gem-github) for setup and release instructions.

### Developer Certificate of Origin

In order to protect users of this project, we require all contributors to comply with the [Developer Certificate of Origin](https://developercertificate.org/). This ensures that all contributions are properly licensed and attributed.

### Community Guidelines

This project is best served by a collaborative and respectful environment. Treat each other professionally, respect differing viewpoints, and engage constructively. Harassment, discrimination, or harmful behavior is not tolerated. Communicate clearly, listen actively, and support one another. If any issues arise, please inform the project maintainers.
