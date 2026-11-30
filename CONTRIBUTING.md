# Contributing

## Style Guide

SystemVerilog follows the [lowRISC Verilog Coding Style Guide](https://github.com/lowRISC/style-guides/blob/master/VerilogCodingStyle.md),
with the following exceptions:

- PULP-style module instantiation must be used instead of lowRISC-style:

    ```systemverilog
    example_module #(
      .SomeParam  ( '0         ),
      .OtherParam ( OtherParam )
    ) i_my_example (
      .clk_i,
      .rst_ni,
      .some_very_very_long_signal_name,
      .normal_signal_i ( some_normal_signal ),
      .short_o         ( short_name         )
    );
    ```

- Names of combinational signals may be prefixed with `w_`.
- Names of registered signals may be prefixed with `r_`.
- Interface ports, especially on top-level modules for Xilinx targets, may use prefixes such as
  `m_` and `s_` without suffixes. Example for an AXI manager channel:

    ```systemverilog
    output logic [31:0] m_axi_wdata,
    output logic [3:0]  m_axi_wstrb,
    output logic        m_axi_wlast,
    output logic        m_axi_wvalid,
    input  logic        m_axi_wready,
    ```

Indentation is two spaces for SystemVerilog, four for C++, Python and Tcl, and tabs in Makefiles,
as set in `.editorconfig`. C++ is formatted with `.clang-format`. Lines stay under 100 columns.

Every source file starts with the license header used in `rtl/`.

## Testing

- New behavior comes with a testbench in `target/sim/` (see the README for the naming
  conventions). Prefer C++ testbenches with a reference model; use SystemVerilog testbenches for
  small directed checks.
- `make regression` must pass before merging. CI runs the same lint and tests.

## Releases

Packages that depend on this one resolve it through Bender by semantic version tags.

1. Move the entries under `[Unreleased]` in `CHANGELOG.md` to a new version section.
2. Commit, then tag the commit as `vX.Y.Z` and push the tag.

Changing ports or parameter meaning is a breaking change and needs a major version bump (a minor
bump while the version is `0.y.z`).
