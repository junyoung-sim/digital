# Digital IP

This is a repository of fundamental and experimental digital blocks I designed and tested for FPGA/ASIC prototyping. Below is a partial list of blocks completed thus far, as well as short descriptions for those worth discussing:

1. Valid/Ready 2x2 Weight-Stationary MAC Array with Bidirectional Data Flow
2. Synchronous SerDes Buffer
3. Two-Entry Valid/Ready Pipelining Skid Buffer
4. Synchronous FIFO Buffer
5. Clock Divider & Enable Logic

### Valid/Ready 2x2 Weight-Stationary MAC Array with Bidirectional Data Flow

Matrices flow in a staggering pattern across one direction in a systolic array. This leaves many processing elements idle for a while until they are filled, which results in high latency. What if we instead divide a matrix into two parts and simultaneously flow each part from opposite directions? To experiment with this idea, I designed a valid/ready-interfaced 2x2 weight-stationary MAC array that flows each half of an input matrix from opposite horizontal directions. This keeps all four processing elements busy at the same time, which results in a 3-cycle throughput and 3-cycle latency (better than a 2x2 systolic array) with a slightly lower clock frequency because of added multiplexing logic in the processing element's data path (worse than a 2x2 systolic array). While it may not be best to scale this design for larger dimensions, it was interesting to think about a new type of data flow that might be a research topic worth digging into.

[WS_MAC_2x2 : Schematic & FSM](https://github.com/junyoung-sim/digital/blob/main/docs/WS_MAC_2x2.pdf)

[WS_MAC_2x2 : RTL](https://github.com/junyoung-sim/digital/blob/main/hw/WS_MAC_2x2.v)

[WS_MAC_2x2 : Testbench (Top)](https://github.com/junyoung-sim/digital/blob/main/test/sv/WS_MAC_2x2_test.v)

[WS_MAC_2x2 : Testbench (PE)](https://github.com/junyoung-sim/digital/blob/main/test/sv/WS_MAC_2x2_PE_test.v)
