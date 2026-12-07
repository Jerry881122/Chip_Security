//time scale
`timescale 1ns/1ps

//testbench
`include "../tb/testbench.sv"

//bfm
`include "../bfm/bfm_xmit.sv"
`include "../bfm/bfm_rcvr.sv"
`include "../bfm/bfm_chkr.sv"

//dut
`include "../rtl/dut_include.v"
