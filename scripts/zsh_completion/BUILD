load("@rules_shell//shell:sh_test.bzl", "sh_test")

exports_files([
    "_bazel",
])

filegroup(
    name = "srcs",
    srcs = glob(["**"]),
    visibility = ["//scripts:__pkg__"],
)

sh_test(
    name = "zsh_completion_test",
    size = "small",
    srcs = ["zsh_completion_test.sh"],
    args = ["$(rootpath _bazel)"],
    data = ["_bazel"],
)
