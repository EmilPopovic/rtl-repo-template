# name-of-your-package

A short description of your package

<!-- TEMPLATE-START -->
## Using This Template

This repository is a template for a [Bender](https://github.com/pulp-platform/bender) package
holding one SystemVerilog building block. It comes with a Nix development environment, linting
with slang, Yosys and Verilator, Verilator testbenches in C++ and SystemVerilog, an
out-of-context Vivado flow and GitHub CI.

1. Create a repository from this template and clone it.
2. Run `./init.sh` to set the package name, top module, author and copyright holder in every
   file. It deletes itself and this section when done.
3. Run `./setup.sh` once per machine, then `direnv allow`.
4. Replace the example counter in `rtl/` and its testbenches in `target/sim/` with your design.
<!-- TEMPLATE-END -->

## Overview

Describe what the block does, where it sits in a system, and its main features.

<!-- Export light and dark variants from docs/figures/src/ and uncomment:
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/figures/block-diagram-dark.svg">
  <img alt="Block Diagram" src="./docs/figures/block-diagram-light.svg">
</picture>
-->

### Parameters

| Parameter | Type           | Default | Description         |
| --------- | ---------------| ------- | ------------------- |
| `Width`   | `int unsigned` | `8`     | Counter width, bits |

### Ports

| Port         | Direction | Width   | Description                                    |
| ------------ | ----------| ------- | ---------------------------------------------- |
| `clk_i`      | input     | 1       | Clock                                          |
| `rst_ni`     | input     | 1       | Asynchronous reset, active low                 |
| `clr_i`      | input     | 1       | Synchronous clear, takes priority over `en_i`  |
| `en_i`       | input     | 1       | Count enable                                   |
| `count_o`    | output    | `Width` | Current count                                  |
| `overflow_o` | output    | 1       | One-cycle pulse after the counter wraps to 0   |

## Usage

Add the package to your `Bender.yml`:

```yaml
dependencies:
  name-of-your-package: { git: "https://github.com/<owner>/name-of-your-package.git", version: 0.1.0 }
```

Instantiate the top module:

```systemverilog
module_top #(
  .Width ( 8 )
) i_module_top (
  .clk_i,
  .rst_ni,
  .clr_i      ( counter_clear ),
  .en_i       ( counter_en    ),
  .count_o    ( count         ),
  .overflow_o ( wrapped       )
);
```

## Development

Only [Nix](https://nixos.org/) is required: `./setup.sh` installs it if needed and sets up
[direnv](https://direnv.net/), which loads every tool from `flake.nix` when you enter the
directory. Vivado is the exception and must be installed separately for `target/xilinx/`.

In VS Code, install the recommended extensions. The direnv extension loads the Nix environment so
slang and IntelliSense find their tools.

| Command                      | Description                                                   |
| ---------------------------- | ------------------------------------------------------------- |
| `make lint`                  | slang, Yosys and Verilator lint of the RTL                    |
| `make sim`                   | Build all testbenches (`TRACE=1` for FST waveforms)           |
| `make directed-run`          | Build and run all testbenches                                 |
| `make regression`            | Lint, then run all testbenches, as CI does                    |
| `make xilinx`                | Out-of-context Vivado synthesis, utilization estimate         |
| `make -C target/xilinx impl` | Out-of-context place and route, timing and Fmax               |

### Repository Structure

| Directory          | Description                                                       |
| ------------------ | ----------------------------------------------------------------- |
| `rtl/`             | SystemVerilog sources of the block, listed in `Bender.yml`        |
| `rtl/vendored/`    | Third-party sources managed by `bender vendor`, with patches      |
| `target/sim/`      | Verilator testbenches: `cpp/` for C++, `rtl/` for SystemVerilog   |
| `target/xilinx/`   | Out-of-context Vivado flow for utilization and timing             |
| `verif/directed/`  | Regression runner for the testbenches in `target/sim/`            |
| `docs/`            | Documentation and figures (`docs/figures/src/` for sources)       |

### Testbenches

`target/sim/Makefile` picks up testbenches by name:

- `cpp/tb_<top>.cpp` is a C++ testbench built against module `<top>`, either from `rtl/` or a
  simulation wrapper in `target/sim/rtl/`.
- `rtl/tb_<name>.sv` is a self-contained SystemVerilog testbench with `tb_<name>` as its top.

A testbench fails by exiting non-zero. Binaries are built to `target/sim/build/<tb>/<tb>`;
build with `TRACE=1` to dump an FST waveform for GTKWave.

## License

Unless specified otherwise in the respective file headers, all hardware sources and tool scripts
are licensed under the Solderpad Hardware License 2.1 (see [`LICENSE`](LICENSE)).

```text
Copyright [yyyy] [name of copyright owner]

SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1

Licensed under the Solderpad Hardware License v 2.1 (the "License");
you may not use this file except in compliance with the License, or,
at your option, the Apache License version 2.0.
You may obtain a copy of the License at

    https://solderpad.org/licenses/SHL-2.1/

Unless required by applicable law or agreed to in writing, any work
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```
