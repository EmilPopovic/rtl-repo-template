# Constraints

Every `*.xdc` file in this directory is read by the out-of-context flow, after the
generated clock constraint on `CLK_PORT`. Use it for extra clocks, I/O delays or
false paths. Keep it out-of-context safe: no pin locations or I/O standards.
