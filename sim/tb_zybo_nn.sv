`timescale 1ns/1ps

module tb_zybo_nn;
    reg clk = 0;
    reg [1:0] sw = 0;
    wire [0:0] led;

    always #4 clk = ~clk;  // 125 MHz clock

    top_zybo_nn dut (.clk(clk), .sw(sw), .led(led));

    task automatic check(input [1:0] switches, input expected);
        @(negedge clk);
        sw = switches;
        repeat (12) @(negedge clk);  // Allow  network to settle.
        if (led[0] !== expected)
            $fatal(1, "SW1:SW0=%b expected LD0=%b, got %b",
                   switches, expected, led[0]);
        $display("PASS SW1:SW0=%b LD0=%b", switches, led[0]);
    endtask

    initial begin
        repeat (8) @(negedge clk);  // allow reset.
        check(2'b01, 1'b1);
        check(2'b11, 1'b0);
        check(2'b10, 1'b1);
        check(2'b00, 1'b0);
        $display("All XOR cases passed.");
        $finish;
    end
endmodule
