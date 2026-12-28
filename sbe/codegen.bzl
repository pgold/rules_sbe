"""SBE code generation rule."""

load("//sbe/private:sbe_codegen_impl.bzl", "sbe_codegen_impl")

sbe_codegen = rule(
    implementation = sbe_codegen_impl,
    attrs = {
        "schemas": attr.label_list(
            allow_files = [".xml", ".sbeir"],
            mandatory = True,
        ),
        "language": attr.string(mandatory = True),
        "sbe_properties": attr.string_dict(),
        "xsd": attr.label(allow_single_file = [".xsd"]),
        "jvm_flags": attr.string_list(),
        "data": attr.label_list(allow_files = True),
        "sbe_tool": attr.label(
            executable = True,
            cfg = "exec",
            default = "//sbe_tool:sbe_tool",
        ),
    },
)

# Language-specific convenience wrappers.
def sbe_codegen_java(**kwargs):
    sbe_codegen(language = "java", **kwargs)

def sbe_codegen_c(**kwargs):
    sbe_codegen(language = "c", **kwargs)

def sbe_codegen_cpp(**kwargs):
    sbe_codegen(language = "cpp", **kwargs)

def sbe_codegen_golang(**kwargs):
    sbe_codegen(language = "golang", **kwargs)

def sbe_codegen_rust(**kwargs):
    sbe_codegen(language = "rust", **kwargs)

def sbe_codegen_csharp(**kwargs):
    sbe_codegen(language = "uk.co.real_logic.sbe.generation.csharp.CSharp", **kwargs)
