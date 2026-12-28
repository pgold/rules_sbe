"""Implementation of the sbe_codegen rule."""

def sbe_codegen_impl(ctx):
    output_dir = ctx.actions.declare_directory(ctx.label.name)

    args = ctx.actions.args()
    args.add("--jvm_flag=--add-opens=java.base/jdk.internal.misc=ALL-UNNAMED")
    args.add("--jvm_flag=-Dsbe.output.dir={}".format(output_dir.path))
    args.add("--jvm_flag=-Dsbe.target.language={}".format(ctx.attr.language))

    if ctx.file.xsd:
        args.add("--jvm_flag=-Dsbe.validation.xsd={}".format(ctx.file.xsd.path))

    for key, value in ctx.attr.sbe_properties.items():
        prop = key if key.startswith("sbe.") else "sbe." + key
        args.add("--jvm_flag=-D{}={}".format(prop, value))

    for flag in ctx.attr.jvm_flags:
        args.add("--jvm_flag={}".format(flag))

    args.add_all([schema.path for schema in ctx.files.schemas])

    inputs = ctx.files.schemas + ctx.files.data
    if ctx.file.xsd:
        inputs = inputs + [ctx.file.xsd]

    ctx.actions.run(
        executable = ctx.executable.sbe_tool,
        arguments = [args],
        inputs = inputs,
        outputs = [output_dir],
        mnemonic = "SbeCodegen",
        progress_message = "Generating SBE code for %{label}",
    )

    return [DefaultInfo(files = depset([output_dir]))]
