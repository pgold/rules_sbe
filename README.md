# rules_sbe

Bazel rules for generating codecs from
[Simple Binary Encoding (SBE)](https://github.com/real-logic/simple-binary-encoding)
XML schemas using `sbe_tool`.

## Requirements

- Bazel >= 7.2.1 (Bzlmod)
- Java 17 (configured in `.bazelrc`)

## Setup

Add `rules_sbe` to your `MODULE.bazel`:

```starlark
bazel_dep(name = "rules_sbe", version = "0.1.0")
```

The rules automatically use the `sbe-tool` JAR from Maven Central via
`rules_jvm_external`.

## Usage

Load the language-specific macros from `@rules_sbe//sbe:codegen.bzl`:

```starlark
load("@rules_sbe//sbe:codegen.bzl", "sbe_codegen_cpp")

sbe_codegen_cpp(
    name = "demo_cpp",
    schemas = ["demo.xml"],
)

cc_library(
    name = "demo_cpp_lib",
    hdrs = [":demo_cpp"],
)
```

Please not that while rules for Go, Rust, Java and C# are provided, it may not
be trivial to wrap the output in their respective `{lang}_library` rules.

### Rule Attributes

- `schemas` — Required `label_list` of `.xml` or `.sbeir` schema files to
  compile.
- `language` — Required string for `sbe_codegen` (set automatically by the
  language macros).
- `sbe_properties` — String dictionary of SBE system properties. Keys without a
  `sbe.` prefix are prefixed automatically (e.g. `{"target.namespace": "demo"}`
  becomes `-Dsbe.target.namespace=demo`).
- `jvm_flags` — Extra `--jvm_flag` arguments forwarded to the `java_binary`
  launcher.
- `data` — Additional runtime inputs made available to the generator action.

The code generation rules produce a single directory (tree artifact) named after
the target containing the generated sources, which can be consumed by downstream
actions.

## Examples

`examples/` contains a `demo.xml` schema and code generation targets C++.

```sh
bazel test //...
```

## Licence

Apache 2.0 — see [LICENCE](LICENCE).
